# Round 24: a render manifest, and a native library the image can trust

Round 23 was content work. This round is about being able to say what produced a video, and about
the first piece of the C++ path: a shared library whose layout the image checks before it calls it.
The rasteriser itself is **not** wired into `MK3DRasterizer` in this round; section 6 says why and
what is already measured.

## 1. The manifest: one file per rendered video

`MKManifest` (MK-Pipeline) records what a render was made of, and `MKSpecRenderJob` writes one next
to every output as `<output>.build.json`:

```json
{
  "format" : "mk-manifest",
  "version" : 1,
  "generated" : "2026-12-28T08:47:10.634659+02:00",
  "engine" : "/path/to/pharo-engine",
  "spec" : { "path" : ".../spec.json", "sha256" : "3c197666..." },
  "sources" : [
    { "path" : "src/BaselineOfMK/BaselineOfMK.class.st", "sha256" : "ac09037f..." },
    ... one entry per .st file under src/ ...
  ],
  "output" : { "path" : ".../scene-0.mp4", "bytes" : 3046, "sha256" : "cb233c15..." },
  "frames" : {
    "count" : 6,
    "algorithm" : "sha256",
    "chain" : "9f2c...",
    "hashes" : [ "0f8f83a4...", "..." ]
  }
}
```

- **Sources**: every `.st` under `src/`, relative path and digest, sorted. 274 files today, about
  0.2 s to hash once per job.
- **Frames**: one digest per buffer actually pushed into the encoder, in order. The chain is a digest
  over the list, so editing an entry is detectable without re-rendering.
- **Output**: size and digest of the finished video.
- **Algorithm**: `sha256` through libcrypto (about 5 ms for a 1080p frame). When libcrypto is not
  installed the manifest records `none` and the frame list is empty rather than falling back to the
  `SHA256` class in the image, which needs about 4 s per frame and would dominate a render.

`MK_MANIFEST=0` turns the manifest off for a job.

## 2. Checking a manifest

```
MK_MANIFEST=out/scene-0.mp4.build.json scripts/fresh.sh scripts/load_repo.st scripts/manifest_check.st
```

```
MANIFEST OK out/scene-0.mp4.build.json frames=6 sources=274 output=/tmp/mk24/scene-0.mp4
```

or, after a source, the spec or the video changed:

```
MANIFEST FAIL 2 problem(s) in /tmp/mk24/strict-case.mp4.build.json
  spec changed: /tmp/mk24/tiny_spec.json
  output changed: /tmp/mk24/strict-case.mp4
```

The check re-hashes the spec, every source and the output, recomputes the frame chain and compares
it with the stored one, and checks the frame count against the number of digests. It does not decode
the video: H.264 is lossy, so the frame digests are evidence of what was encoded, not something that
can be recovered from the mp4. Tying the frames to the file is what the output digest does.

## 3. Strict re-render: the frame that is not in the manifest

`MK_STRICT=1` renders as usual but compares every frame against the manifest already at the output
path, and stops at the first frame that differs:

```
STRICT FAIL (expected): 'MK_STRICT frame 1 differs: manifest ''0f8f83a4...'' rendered ''1b2990da...'''
```

That is the honest version of "re-verify the render": it re-runs the real pipeline and compares the
real buffers. It also means a changed spec, a changed source or a changed engine is caught at the
first frame that shows it, by frame number.

## 4. Library resolution

`MKNativeLibrary` answers where a native library lives, in this order: `MK_NATIVE_DIR`, the image
directory, `<engine root>/native`, the legacy `/downloads/pharo`, then the bare file name so the
system loader searches its own paths. `MKAvLib` uses it for `libmkav` (`libmkav.so` /
`libmkav.dylib` / `mkav.dll`), so the hardcoded `/downloads/pharo/libmkav.so` is gone, and
`MKCryptoLib` and `MKRasterLib` use it too.

## 5. The native library and the ABI check

`native/mkraster.cpp` is the first C++ the engine ships. `scripts/build_native.sh` builds it for
Linux, macOS and Windows (with `-ffp-contract=off`, so float expressions are not fused and stay
reproducible). `MKRasterLib` calls `mkr_abi` once and compares eight numbers against what its own
byte writers assume:

```
report: a Dictionary('actual'->#(1296781873 1 144 56 16 112 16 32)
                     'expected'->#(1296781873 1 144 56 16 112 16 32)
                     'ok'->true 'problems'->#())
```

A library built from a changed struct is refused with the fields named:

```
report: ... 'ok'->false 'problems'->#('sizeof camera: expected 144 got 152'
                                     'offset camera.focal: expected 112 got 120'
                                     'offset camera.eye: expected 16 got 24')
checkAbi: REFUSED -> 'libmkraster ABI mismatch: sizeof camera: ...'
```

The test above used a deliberately wrong build (`MKCamera` with one extra `int32`); without the check
the first render would have been a frame of noise with no error anywhere.

`MKManifestTest>>testNativeRendersOneTriangle` renders one triangle through the real library at 8x8
and asserts the centre pixel, so the bridge is covered by the suite whenever the library is built
(the test skips when it is not).

## 6. What is not in this round: the rasteriser behind MK3DRasterizer

`mkr_render` exists and works (it is what the ABI test exercises), but nothing calls it from
`MK3DRasterizer`. Wiring it in needs two decisions this round did not settle:

- **Where the projection lives.** If the image keeps projecting vertices and the library only fills,
  the image must hand over 30k projected points, 30k depths and 30k colour words every frame. Built
  in Pharo, that marshalling costs on the order of 50-100 ms per frame, which eats a large part of
  the win. Moving the projection into the library removes that, but then byte parity has to hold for
  `MK3DPart>>worldVertices:explode:`, `MK3DCamera>>project:` and `MK3DRenderer>>shadeWord:...` too,
  not only for the fill.
- **What parity covers.** Byte-identical output is achievable for the untextured Gouraud path with
  doubles and `-ffp-contract=off`. Textures (bilinear, mip, trilinear, metal/roughness), grain, phong
  and the environment term each add arithmetic that has to be reproduced exactly; the honest scope for
  a first switch is "no texture, no grain, quality keys off, `aa: 1`", with the pure path as fallback
  for everything else.

The measured headroom is unchanged and still worth the work: on one CPU at 1080p, a 60k-triangle
sphere takes 547 ms in `MK3DRasterizer` (`aa: 1`) and 23.8 ms through the same geometry in C++. That
is round 25, with the parity harness as its acceptance test.

## 7. Measurements, one CPU

| what | value |
| --- | --- |
| suite | 224 tests, 0 failures, 0 errors (Pharo 12) |
| manifest sources hashed per job | 274 files, 0.2 s |
| frame digest, 320x180 | under 1 ms per frame |
| frame digest, 1920x1080 | 401-421 ms for 40 frames, about 10 ms per frame in the job (5 ms for the raw hash alone) |
| 40-frame 1080p render, manifest on | 999-1020 ms wall |
| 40-frame 1080p render, manifest off | 704-813 ms wall (encode time varies 218-404 ms between runs, so the wall difference is smaller than the hash time) |
| output with and without the manifest | byte-identical (same sha256, `big.mp4` vs `big-nomanifest.mp4`) |
| ABI check | 8 numbers, no measurable cost |

## 8. Known limits

- The manifest covers `MKSpecRenderJob` (the spec pipeline). `MKNRenderTool>>render:` and
  `renderStill:` do not write one.
- A failed strict run leaves a partial video at its own path; that is what the output digest catches.
  Point a strict run at a copy if the good video must survive.
- The frame digests are of the pre-encode buffers. Recovering them from the mp4 is not possible.
- `libcrypto` is a new optional dependency of the manifest, not of the engine: without it, frames are
  not hashed and the manifest says so.
- The native library is Linux-verified here. The macOS and Windows branches of `build_native.sh` are
  written but not run on this box.
