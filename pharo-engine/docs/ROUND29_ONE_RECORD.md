# Round 29: one definition of the mkr2 record, the direct write where it is safe, and the pipeline measured

## 1. One definition, three readers

The record was written three times by hand: the C structs in `native/mkrnative.cpp`, the byte writers in
`MK3DNativeRasterizer` (offsets as literals), and `MKRasterLib class>>expectedAbi2` with its fourteen
numbers. Three copies of one layout is three chances to drift, and the drift that matters is silent: a
field that moved in the C file and not in the image writes a frame of noise, not an error.

Now there is one definition: `native/mkr2_layout.json`. It lists the fields of `Mkr2Frame` and
`Mkr2Part` in order with their C types, the magic, the ABI version, the flag bits, and the order of the
numbers `mkr2_abi` answers. `scripts/gen_abi.py` turns it into two files:

- `native/mkr2_layout.h` — the two structs, the flag bits, `MKR2_ABI_FIELDS` (the ABI list as a macro),
  and a `static_assert` per field and per struct size;
- `src/MK-Native/MKRasterLayout.class.st` — the same offsets as Pharo methods, the ABI list, the
  signature of the definition.

`mkrnative.cpp` includes the header and no longer declares the record; `MK3DNativeRasterizer` writes
`base + MKRasterLayout partColor + 1` where it used to write `base + 161`; `MKRasterLib class>>expectedAbi2`
answers `MKRasterLayout abi2`. `scripts/build_native.sh` runs `gen_abi.py --check` before it compiles, so
a hand edit of either generated file fails the build.

Why this shape: the offsets are the one thing that must be identical on both sides and the one thing a
person cannot check by eye. Generating the C header from the definition means the compiler is told the
layout rather than asked about it, and the `static_assert`s mean that if a compiler disagrees it is a
build error. The Pharo class is generated from the same definition, so the byte writers cannot be off by
four bytes, and the ABI list cannot disagree with the fields it names. The alternative — hand-written
structs plus a build check — was rejected because it leaves two copies that have to be kept in step by
hand; a test that fails after the fact is weaker than a header that cannot be wrong.

Three independent checks remain, and they are the point:

- `MK3DAbiTest` pins the fourteen numbers, the field offsets and the definition's signature. A field that
  moves fails the suite until someone bumps the version and edits the pin on purpose — that is the ABI
  version discipline, in a test that cannot be satisfied by accident.
- `build_native.sh` fails when either generated file is stale.
- `mkr2_abi` is compared field by field against `MKRasterLayout abi2` at load, so a library built from
  another header is refused instead of drawing.

The wire format did not change: the fourteen numbers are the round 27 ones (magic `0x4D4B5232`, version
5, 280/232, 240/248/256, 56/160/184/224, 268/272/276), and every frame digest below is identical to the
round 28 one.

## 2. The direct write, where it is safe

Round 28 turned the direct write off inside the template, because the native path writes at the surface
origin and ignores the canvas transform while `MKSpecRenderJob` draws through a 0.5 scale at 960x540.
Turning it off everywhere also turned it off where it was correct, and it was the composite that was
costing the frame.

Round 29 asks for it (`p directWrite: true`) and puts the decision where the canvas is:
`MK3DNativeRasterizer>>canWriteDirectOn:surface:` is true only when the canvas transform is the identity
and the frame's box fits the surface at the origin. `prepareTarget:` then either writes the surface (with
its stride, in cairo's BGRA order) or falls back to its own buffer and the blit. At 1920x1080 the
transform is `1.0` and the surface is the frame's own size, so the frame goes straight in; at 960x540 the
transform is `0.5` and it composites, exactly as before.

Both routes are held to the same pixels:

- `MK3DDirectTest>>testDirectAndCompositeAreTheSameFrameAtOneToOne` draws the real look scene
  (`examples/look/ao_pair_spec.json`) at 1920x1080 twice, once direct and once through the buffer, and
  asserts 0 differing bytes of 8,294,400 and the same drawn count;
- the frame digests below are the pipeline's own answer: the 1920x1080 frames were composite in round 28
  and are direct here, and every one of them hashes to the same sha256.

## 3. The pipeline, measured

`MKSpecRenderJob` end to end, six real scenes, both canvas sizes, `memo: 0` so every frame is drawn, the
same spec files, the same fps (20), frame hashes on. Numbers are `draw_ms / frames` from the job's own
profile line; the totals are the job's `draw_ms` summed over the six scenes.

| scene | frames | 1920x1080 before | 1920x1080 after | route | 960x540 before | 960x540 after | route |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `look/ao_pair` s1 | 50 | 152.5 ms | **25.2 ms** | native, direct | 121.5 ms | 156.9 ms | native, composite |
| `look/ao_pair_noao` s1 | 50 | 126.8 ms | **21.5 ms** | native, direct | 146.9 ms | 124.3 ms | native, composite |
| `camera/camera_param` s4 | 100 | 163.5 ms | **22.9 ms** | native, direct | 123.9 ms | 124.4 ms | native, composite |
| `camera/camera_trellis` s4 | 100 | 154.8 ms | **42.5 ms** | native, direct | 146.0 ms | 151.2 ms | native, composite |
| `camera/camera_light` s4 | 100 | 162.6 ms | **17.0 ms** | native, direct | 124.5 ms | 118.8 ms | native, composite |
| `look/studio_still` s1 | 50 | 639.8 ms | 665.8 ms | pure (aa 2), composite | 637.7 ms | 637.4 ms | pure (aa 2), composite |
| **total, 450 frames** | | **94.0 s** | **43.9 s** | | 84.7 s | 85.4 s | |
| **total without the pure scene, 400 frames** | | **62.1 s** | **10.6 s** | | 52.9 s | 53.5 s | |

Per frame on the native path at 1080p: 155.1 ms before, 26.4 ms after, 5.9x. The 960x540 column is
unchanged within run-to-run noise (its composite is the same code), and it is now the slow case: it
rasterises at 1920x1080 and then scales the 8 MB image down, which is the next thing worth fixing. The
`aa: 2` scene is on the reference path both times and is untouched.

The pipe, the encode tail and the hashing are unchanged (1-4 ms per job), so the draw column is the
pipeline cost.

Pixel proof, from the manifests the job wrote (`.build.json`, sha256 per frame): **900 frames per phase,
0 differing digests**, chain equal on all twelve jobs. That covers the six scenes at both sizes, so the
1:1 case that now goes direct and the 960x540 case that still composites both produce the frames round 28
produced.

Suite: 284 tests, 0 failures, 0 errors (274 before, plus `MK3DAbiTest`'s 7 and `MK3DDirectTest`'s 3).
