# Round 30: the round 24 record under the one definition, and the composite that is not a rule

Round 29 put the mkr2 record under one definition and left two hand written copies of the round 24
record standing: the C structs and the eight numbers `mkr_abi` answers in `native/mkraster.cpp`, and
`MKRasterLib class>>expectedAbi` with its `abiNames` in the image. This round brings those under
`native/mkr2_layout.json` too, so no layout in the tree is written twice. The scaled composite was
investigated and deliberately not shipped; section 3 is what that measurement found and section 4 is
why it is a look decision, not a refactor.

## 1. The round 24 record, generated

`native/mkr2_layout.json` grew a `legacy` section: the magic, the version, the two flag bits, the
fields of `MkrCamera`, `MkrMesh` and `MkrStats`, and the order of the eight numbers `mkr_abi` answers.
`scripts/gen_abi.py` reads it with the same `layout` and `resolveAbi` code it uses for the mkr2 record
and emits, into the files it already owns:

- `native/mkr2_layout.h`: the three structs, `MKR_MAGIC`, `MKR_VERSION`, `MKR_TWO_SIDED`,
  `MKR_CAIRO_OUT`, `MKR_ABI_FIELDS` and a `static_assert` per field and per struct size;
- `src/MK-Native/MKRasterLayout.class.st`: `magic1`, `version1`, `cameraSize`, `meshSize`,
  `statsSize`, every field offset, `abi1` and `abiNames1`.

`native/mkraster.cpp` includes the generated header and declares no record of its own: `mkr_abi` fills
its list from `MKR_ABI_FIELDS`, so the order the image reads and the order the library answers cannot
disagree. `MKRasterLib class>>magic`, `version`, `expectedAbi` and `abiNames` answer the generated
values instead of literals. `scripts/build_native.sh` already refused a stale header, and now refuses a
stale round 24 record with it.

The wire format did not change: magic `0x4D4B5231`, version 1, and the same eight numbers
(`144. 56. 16. 112. 16. 32`) in the same order, which `MK3DAbiTest>>testTheRound24RecordIsGeneratedFromTheSameDefinition`
pins. The definition's signature moved (the json changed) and the pin in `MK3DAbiTest` was updated on
purpose, which is the discipline that test exists for.

Why it could be done at all: the round 24 record has no pointer-free alignment puzzle the generator
cannot express, and its eight numbers are three `sizeof`s and three `offsetof`s of structs the same
generator lays out. The one thing that had to be got right is that `offset camera.focal` is written
with the `offset ` prefix in the list the image prints, so the generator strips it before resolving.

Proof that no frame changed: `MKSpecRenderJob` on `look/ao_pair` s1 at 960x540 (50 frames, the
composite route) and `camera/camera_trellis` s4 at 1920x1080 (100 frames, the direct route), before and
after: **900 frames, 0 differing frame digests, manifest chain equal** - the six scenes of section 5
at both canvas sizes, before and after (corrected in round 31: this line said 150, which was the two
scenes item 2 touched, not the full proof). Suite: **286 tests, 0 failures,
0 errors** (284 plus the two new ABI tests).

One trap, recorded because it cost time: a generated method emitted as `MKRasterLayout class >> foo [ ]`
with the bracket and body on the selector line makes Tonel drop that method **silently**. The suite fell
from 286 to 250 with no error and no failure; only the count gave it away. Anything that generates
`.class.st` must emit the body on its own lines, and a test count that moves is a defect, not noise.

## 2. Where the 960x540 frame actually goes

At 960x540 `MK3DNativeRasterizer>>prepareTarget:` composites, because the canvas transform is 0.5 and
the frame does not fit the surface. `blitOn:` then does four things per frame: `bitmap copyFromByteArray:`
of an 8 MB frame, a depth-32 `Form`, `asAthensPaintOn:`, and `drawShape: (0@0 corner: 1920@1080)`
through that 0.5 transform. The last one is cairo scaling the image down, and it is the step a native
implementation would have to reproduce byte for byte.

## 3. What the 0.5 composite actually computes

Measured on one real frame (`MK_MODE=sheet`, u 0.75, `look/ao_pair` s1) at both sizes, comparing the
960x540 canvas bytes with candidate rules over the 1920x1080 surface bytes: 2,073,600 channel bytes per
comparison, both images fully opaque (alpha 255 everywhere, so premultiplication is exact and cannot
explain a difference).

| rule | wrong channel bytes |
| --- | --- |
| floor of the 2x2 block | 17,057 (0.82%), every one off by +/-1 |
| round half up, `(a+b+c+d+2)>>2` | 208,770 |
| 16.16 weights `0x3FFF` / `0x4000` with `0x8000` rounding | 89,763 / 208,770 |
| separable two pass, rounding per axis (4 variants) | 34,397 to 300,471 |
| 4 tap triangle kernel `0.125/0.375/0.375/0.125` (pixman's scaled bilinear support) | 192,444 |
| subpixel phase offsets, 9 variants | none better than 17,057 |
| cairo translate offsets, 25 variants through `libcairo.so.2` | none better than 17,057 |

Two results matter:

- **plain cairo at 0.5 through `libcairo.so.2`, painting the same surface bytes, is exactly the floor
  rule** (identical to it, and 17,057 bytes off the engine's own canvas). So the engine's composite is
  not a plain cairo paint of that image; Athens' pattern and path setup shift something.
- **an impulse response through the engine's own `blitOn:` is a 2x2 box.** One white pixel at source
  (100,100) lands in exactly one output pixel, at (50,50), as 63 - that is 255/4 floored, with no
  neighbouring output pixel lit and no wider support.

Those two together rule out "the filter is a different kernel": the support is the 2x2 block and the
rounding on an isolated pixel is floor. The 0.82% residual on real frames therefore points at the
*source bytes* not being identical between the two routes, not at the sampler, and that is where the
next investigation starts. The earlier reading - that the engine rounds inconsistently on ties - is
contradicted by the impulse and should not be carried forward.

## 4. Why this was not shipped, and what to do instead

Reproducing the composite bit-exactly in C++ means reproducing a filter whose whole purpose is a 2x
downscale that the pipeline should not be doing. Two routes are honest:

1. **Render at the canvas size.** Draw the frame at 960x540 natively and delete the downscale entirely.
   It is faster than any port and it removes the copy, but it is a **look change**: the antialiasing and
   the sampling of every edge change, so it is the owner's decision, not a refactor.
2. **Keep the composite and make it cheaper without touching its pixels**: hand cairo a surface that
   wraps the native buffer, so the 8 MB `Bitmap` copy and the `Form`/paint construction go away and only
   the scaled draw remains. Identity by construction, and it leaves the scaled draw - the expensive part
   - in place.

Neither is in this round. What is in this round is the measurement above, so the next person does not
pay for it twice.

## 5. Numbers, and the trap that makes them wrong

`MKSpecRenderJob`, `memo 0`, fps 20, this machine (1 vCPU), native path where the scene accepts it,
`draw_ms / frames`:

| scene | frames | 960x540 ms/frame | 1920x1080 ms/frame |
| --- | --- | --- | --- |
| `look/ao_pair` s1 | 50 | 112.1 | 16.9 |
| `look/ao_pair_noao` s1 | 50 | 113.0 | 16.0 |
| `camera/camera_param` s4 | 100 | 116.9 | 14.1 |
| `camera/camera_trellis` s4 | 100 | 144.9 | 34.3 |
| `camera/camera_light` s4 | 100 | 116.8 | 10.9 |
| `look/studio_still` s1 | 50 | 631.5 | 667.9 |
| total, 450 frames | | 80.7 s | 40.5 s |

**The trap.** `MKNativeLibrary class>>resolve:` looks for `libmkraster.so` in `MK_NATIVE_DIR`, the image
directory, the engine root (`MK_REPO` or a walk up from the image) and `/downloads/pharo`, and falls
back to the bare name. A job run with the library somewhere else silently draws the **reference path**
and still prints a plausible profile line: the first baseline taken this round read 336-478 ms/frame at
*both* sizes, which is the pure path, not the native one. Anything measured on this box needs
`MK_NATIVE_DIR` (or the library beside the image) set, and a number that does not move between 960x540
and 1920x1080 is the signature of that mistake.
