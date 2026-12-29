# Round 35: the per part fallback, and a frame that does not move

Round 34 measured the cost of the per scene fallback on its own new scenes: one rotated ring on a
119,828 triangle scene sent the whole scene to the reference path, 566 ms a frame against 26 ms, 21x,
for a refusal that was about one part. This round answers the refusal part by part.

## 1. What shipped

`MK3DMixedRasterizer`, a third path in `MK3DSceneTemplate>>pathClasses`, between the native path and the
reference. It refuses only a refusal that names no part. When the native path refuses a part, the parts
it accepts are drawn by it and the refused ones by the reference path, in scene order, into the
reference path's own buffers: its `WordArray` of ARGB words and its `Float64Array` of 1/z doubles.

The library grew one entry point, `mkr2_frame_into`: the part loop of `mkr2_frame` into caller owned
memory, drawing a run of parts, clearing nothing. `MKR2_VERSION` is 6, so a library built before this
round is refused at load instead of being called. `MK3DRasterizer>>render:explode:on:` is now
`beginFrame` / `raster:explode:` / `blitOn:` / `endFrame`, so a frame can be filled by two paths and
blitted once.

## 2. Is one depth buffer between the two paths sound?

Yes, and the reasons are checkable in the tree rather than asserted:

- **Precision.** Both keep 1/z in a C double, both start at 0.0, both test `depth < zinv` (strict, so a
  tie goes to the part drawn first), both sample pixel centres at +0.5, both take the bounding box with
  floor/ceil and clamp it, and both use the inclusive edge test `e0 >= 0 && e1 >= 0 && e2 >= 0`.
- **Fill rules.** They are the same code: round 25 moved the per-vertex pipeline - world vertices,
  projection, Gouraud words, the scanline fill - into C++ in double, in the image's association order,
  built with `-ffp-contract=off`. Round 34 measured the two paths drawing whole scenes byte for byte
  identically at aa 1 (48 frames, 0 differing pixels).
- **Composition.** With the same arithmetic on both sides and the parts drawn in scene order, a mixed
  frame is the frame the reference path alone draws. The measurement below is the check, not the
  argument.

## 3. Measured on the round 34 scenes only

Six frames per run, median of frames 2..6 (the first frame carries the mesh upload and the AO bake),
`MK_NATIVE_DIR` set on every run, 1 vCPU.

| scene | 1920x1080 pure | 1920x1080 mixed | 960x540 pure | 960x540 mixed |
|---|---|---|---|---|
| 4, three rotated parts | 821 ms | **390 ms** (2.1x) | 773 ms | **382 ms** (2.0x) |
| 5, textured part | 752 ms | **232 ms** (3.2x) | 722 ms | **235 ms** (3.1x) |

Per frame series, scene 4 at 1920x1080: pure 1455, 845, 821, 571, 746, 1256; mixed 610, 387, 443, 393,
390, 294. Scene 5 at 1920x1080: pure 1314, 789, 794, 560, 652, 752; mixed 636, 173, 259, 229, 233, 232.

## 4. Differing pixels against pure

**24 of 24 frame pairs are byte identical: 0 differing pixels, max channel step 0, MAD 0.** Scenes 4
and 5, six frames each, at both canvas sizes. The mixed frame's drawn pixel count equals the pure
frame's exactly (361,786 for scene 4, 362,414 for scene 5), which is the check that the same work was
done rather than less.

## 5. What each path drew

| scene | native parts | native triangles | native px | reference parts | reference triangles | reference px |
|---|---|---|---|---|---|---|
| 4 | 12 | 36,160 | 360,166 | ringB, ringC, gauge | 20,732 | 1,620 |
| 5 | 14 | 56,932 | 362,414 | gauge | 128 (u <= 0.5), 0 after | 0 |

Scene 4's refused parts cover 1,620 pixels of 2,073,600 - 0.08% of the frame - and they were costing
the whole scene 431 ms a frame. In scene 5 the textured part draws no pixels at all: it sits inside the
housing, occluded from every camera angle swept (yaw 0 to 5.6 in 0.8 rad steps), 128 triangles losing
the depth test at u <= 0.5 and backfacing after. Round 34's scene 5 refused the whole scene on a part
that never appears in it. The suite's textured test therefore uses a part that is in front, so the
textured fill's pixels are compared there rather than in this table.

## 6. What this route cannot fix

- A translucent part is dropped by both depth paths, not blended by either, so a split cannot help it.
  Out of scope, and unchanged.
- A refusal that names no part - `aa: 2`, a `quality` key, a library that is not built - is a property
  of the whole scene; the mixed route refuses it too and the scene stays on the reference path.
- A supersampled frame is refused for the same reason.
- The painter path has no path selection and is not involved.
- No direct write: the mixed frame lives in the reference path's buffers and is blitted the way pure
  blits it, so it pays the blit pure pays. The native path's direct write is untouched for the scenes
  it draws whole.

## 7. Tests

`MK3DMixedTest` (8 tests): the route is chosen when one part is refused and not when the whole scene is
accepted; a scene refused for its sample count and a scene where every part is refused stay on the
reference path; the mixed frame is the reference frame at 1920x1080 and 960x540 with a rotated part and
with a textured part that is in front; the refused part goes to the reference path and the rest to the
native path; the frame's pixel count is the two paths' sum; and the depth order of the scene survives
the split, in both part orders. `MK3DPathTest` now expects `#mixed` for the procedural camera model,
which used to fall back to `#pure`. Suite: 297 tests, 0 failures, 0 errors.

## 8. What this round does not claim

- The numbers are one 1 vCPU box, six frames a run; the per frame series above shows the noise.
- The mixed route's gain is bounded by how much of the frame the refused parts cover: it removes the
  reference path's cost for the *accepted* parts, and it cannot make a refused part cheap. A scene
  whose rotated part fills the frame still pays the reference path for those pixels.
- Scene 5's textured part is invisible in that asset, so this round's measurement of it proves the
  route's identity and the scene's speed, not the textured fill's pixels; the suite covers those.
