# Round 36: the render path, measured and cut

The criterion this round was different from rounds 25-35: not faster frames, but a strong result with
the fewest lines, Pharo orchestrating and execution pushed into C++ over FFI, with templates and
customisation instead of hand-repeated code. This note is the accounting: what the path was, what each
candidate paid, what it did not pay and why, and the three limits the work established that the next
person should not have to re-derive.

Everything here was measured on this box: Pharo 12 (get.pharo.org/120) with the Pharo 12 VM,
`native/libmkraster.so` built with `g++ -std=c++17 -O2 -ffp-contract=off`, `MK_NATIVE_DIR` set on every
run. Base commit `31c07b0`.

## What is counted

Code lines: blank lines and comment-only lines excluded on both sides (Smalltalk `"..."`, C++ `//` and
`/* */`, Python and shell `#`). Deleting prose therefore cannot lower the number. Physical lines are
reported alongside. The path is the frame pipeline: MK3DSceneTemplate, MK3DPathSelection,
MK3DRasterPath, the three raster paths, MK3DRenderer, MK3DCamera, MK3DPart, MK3DFace, MK3DTexture,
MKVec3, MKRasterLib, MKRasterLayout, MKNativeLibrary, all of `native/`, and `scripts/gen_abi.py` plus
`scripts/build_native.sh`. Excluded: MK-Tests, docs, gallery, examples, the video encoder, the canvas,
the 2D pipeline, and the asset-side classes (MK3DMesh, MK3DModel, MK3DKit, MKObjLoader) that run once
at scene build rather than per frame.

## Before and after, by what the code does

| what the code does | before | after | delta |
|---|---|---|---|
| per-pixel arithmetic | 677 | 558 | -119 |
| per-vertex work | 425 | 410 | -15 |
| orchestration | 913 | 912 | -1 |
| marshalling | 1,785 | 1,258 | -527 |
| drawing and blitting | 184 | 184 | 0 |
| **total, code lines** | **3,984** | **3,322** | **-662 (-16.6%)** |
| total, physical lines | 5,679 | 4,837 | -842 |

The first finding was in the before column: marshalling was 45% of the path, and most of it was one
record written out three times - a definition, a C header generated from it, a Pharo accessor class
generated from it, and the generator. One ABI cost 1,294 of 3,984 lines.

## What paid

| candidate | delta | what it was |
|---|---|---|
| the record as a table | -527 | MKRasterLayout 92 accessors written out five lines and a category tag each (326 -> 142); the definition pretty-printed five lines per field (138 -> 138 lines of a compact table, 414 -> 138 physical); gen_abi.py emitting the compact form (355 -> 288); every accessor name and value compared one by one against the parent commit, 0 differences, the ABI signature unchanged |
| the C++ fill kernel | -63 | `fillTriangle` (87) and `fillTriangleBand` (122) were one scanline fill twice; now one kernel with the band behind a pointer that is NULL for the flat fill, and `fillTriangleBand` as a named wrapper. The flat call runs the arithmetic it ran, expression for expression; the band block is guarded, so the flat fill executes no new arithmetic |
| the Pharo scanline kernel | -43 | `fillRows:` (54) and `fillRowsBand:` (87) were the same fill twice; now one kernel that asks `bandTermR:g:b:e0:e1:e2:inv:` for the pixel's three channels with the band added - the shape `fillRowsTex:` already uses for its texel. The term answers the channels packed into one integer, so there is no allocation per pixel |
| the triangle routine | -7 | `triangleA:` (25) and `triangleBand:` (21) were one triangle twice: the winding rule, the bounding box clamp and the dispatch, the second carrying nine extra attribute pairs through the swap |
| the dead fan method | -7 | `fanSmooth:part:normals:verts:` had no sender anywhere; the smooth route goes through `vertexWords:` and `fanWords:` |
| the shading overloads | -20 | five one-line wrappers in MK3DRenderer that fill in a default (`ao` 1.0, or the part's own colour) for callers that do not exist: `SystemNavigation allCallsOn:` finds no sender for any of the five, in src, in MK-Tests, in the gallery or in examples |

## What did not pay, and why

**Candidate 3, the byte writers driven from the definition.** Rejected after pricing it field by
field. The writers already carry no offsets: every write reads `MKRasterLayout partVerts`,
`frameEye`, `frameStride` and so on, generated from `native/mkr2_layout.json`. What is left per field
is the value expression, which has to be written once however the field is addressed. A dictionary of
name/value pairs plus one generic writer that dispatches on the declared type comes to 28 lines against
39 in `writePart:at:explode:`, 35 against 49 in `marshal:explode:`, plus 14 for the writer: single
digits, for one more level of indirection between the record and the bytes. The 161 lines are 55 field
assignments, not slack.

**The constant ABI fields.** `nearZ` is written as the literal 2.0 and nothing can set it: no camera
accessor, no scene key, no test. It is dead weight - and it is worth about six lines across five
files, plus a version bump and an ABI pin update. `samples` is written as 1 but is not unused: the
library refuses a frame that is not 1 (`mkrnative.cpp`, twice), a guard that never fires today because
the Pharo path refuses supersampled scenes first; removing the field removes the guard, which is a
capability trade. `shininess` comes from `MK3DRenderer>>lightingConstants`, which the reference path
reads too, so it is renderer state and not a record constant. Recommendation: leave the ABI alone. The
version number and the pin are themselves a safety mechanism, and spending a bump on six lines
devalues them.

**The flat double array instead of the struct.** Priced at about 300-350 lines (definition 138 -> 40-60,
header 199 -> 50-70, accessors 142 -> 45, generator 288 -> 120-150, writers -20 to -30), roughly 9% of
the path. The static_asserts that check the compiler's struct layout would not need replacing so much
as becoming unnecessary - a flat double array cannot have a padding surprise - and the count and
version checks the ABI already does would remain. But every field read in `mkrnative.cpp` becomes an
index read, throughout `renderParts` (147 lines) and the entry points, which is the code whose
byte-identity matters most: a wide, mechanical, risky edit for 9%. Recommendation: treat it as a
decision about how the boundary should look, not as a line-count job, and not while cheaper wins are
available.

**native/mkraster.cpp stays.** It carries the third copy of the fill (the round-24 float renderer,
130 code lines). Nothing in the product calls it - MK3DNativeRasterizer uses only the `mkr2_*` entry
points - but `MKManifestTest` exercises `mkr_render`, so removing it would cost the round-24 ABI-1
entry point and that test's subject. That is a trade, not a result.

## The three limits this round established

1. **The image's frame limit is 64 slots and it counts inlined blocks.** Merging the flat and band
   kernels in Pharo by giving one method both bodies' temporaries is impossible: 65 declared temps is
   refused outright (`genStoreTemp: index 65 is out of range 0 to 63`), and 63 is refused too
   (`Cannot compile -- stack including temps is too deep`), because the `ifTrue:` and `and:` blocks
   inside the two loops are inlined into the same frame. The merge only became possible when the
   triangle's nine values moved out of the argument list into instance variables - which is exactly
   why `fillRowsBand:` had them there in the first place. Any future merge of two hot methods in this
   image should assume the argument list is the first thing that has to go.

2. **The byte writers are already data-driven.** The offsets live in the generated layout, not in the
   writers. Further "make it a table" work there buys single digits.

3. **The ABI cannot shrink without paying somewhere.** One field is dead (worth six lines), one is a
   guard, one is shared with the reference path. The record is not fat; it is a record.

## What the round also established about verification

- **45 tests skip silently when the native library is missing.** A run reports `TESTS 252 failures 0
  errors 0` and looks green; the 45 that skip are the native parity tests, which are the ones that
  matter for this work. `TESTS 297` is part of the gate, not decoration.
- **The suite's own parity tests are the frame gate for the native path**: `MK3DNativeTest` compares
  native against pure on 2,073,600 words per scene, `MK3DMixedTest` compares whole canvases at
  1920x1080 and 960x540, and `MK3DBandTest` does both for the per-pixel band, including the shipping
  26,987-triangle scene.
- **For anything that touches the reference path, the oracle dump is the gate**: 13 scenes (the eight
  round-34 rig scenes and the five `camera_param` scenes), both canvas sizes, 26 frames, a SHA-256 of
  the canvas bytes and the drawn pixel count per frame. Both the scanline merge and the shading
  wrapper removal were checked against it and neither moved a byte.
- **A method with no textual sender is not proof that nothing sends it** - but `SystemNavigation
  allCallsOn:` is: it walks the image's literal symbols, so it sees `perform:` with a symbol too. It
  found no sender for the five shading wrappers, and with a clean removal the suite stayed green. The
  earlier red run was my edit merging methods, not a hidden caller.

## Numbers on the record

Suite: 297 tests, 0 failures, 0 errors, at every commit of this round with the library built.
Frames: 26 reference frames byte-identical before and after every change; the native and mixed parity
tests inside the suite cover the rest.
Path: 3,984 -> 3,322 code lines, 5,679 -> 4,837 physical.
