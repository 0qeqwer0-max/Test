# Round 34: new scenes, authored from scratch, and the whole measurement set re-run on them

Every number in rounds 25-32 was measured on scenes the engine already shipped and had been built
around. That measures consistency, not capability. This round adds a scene asset the engine was not
built around - `examples/round34/`, a new kit (`MK3DKit class>>rig`, a sensor pod on a back plate from
rounded boxes, lathes, tori, spheres, a cap, discs and a cylinder) and eight scenes on it - and then
re-runs the whole measurement set on those scenes alone. The old numbers are not restated here and were
not re-measured; this table is its own record.

Machine: 1 vCPU, 1 GB, Pharo 12, `native/libmkraster.so` built, `MK_NATIVE_DIR` set on every run.
All times are one draw per frame through `MK3DSceneTemplate` at the canvas size named, median of frames
2..N of a 6-frame run, so the first frame's mesh upload and AO bake (277-380 ms) is excluded.

## 1. The scenes

| # | scene | geometry | aa | camera | path keys |
|---|---|---|---|---|---|
| 1 | orbit, heavy | 119,828 tris, 15 parts | 1 | yaw 0.35 to 2.45 rad over 4 s, distance 1000 | auto |
| 2 | orbit, heavy | the same | 2 | the same | auto |
| 3 | dolly in | the same | 1 | yaw fixed 0.95, distance 1250 to 470 | auto, `band: pixel` |
| 4 | rotated parts | ringB, ringC and the gauge rotated | 1 | yaw 0.35 to 2.45 | auto |
| 5 | textured gauge | the gauge carries `tex/gauge` | 1 | the same | auto |
| 6 | translucent parts | lens alpha 0.32, baffle alpha 0.5 | 1 | the same | auto |
| 7 | culled parts | 120,032 tris, 18 parts, three extras | 1 | the same | auto |
| 8 | translucency on the painter path | as scene 6 | 1 | the same | `renderer: painter` |

## 2. Native against pure at one sample

Six frames per scene per path per canvas size, the same fractions of the move (u 0.1 to 0.9). Compared
as raw BGRA canvas bytes.

| scene | canvas | frames | differing pixels | max channel step | byte identical |
|---|---|---|---|---|---|
| 1 orbit | 1920x1080 | 6 | 0 | 0 | yes |
| 1 orbit | 960x540 | 6 | 0 | 0 | yes |
| 3 dolly | 1920x1080 | 6 | 0 | 0 | yes |
| 3 dolly | 960x540 | 6 | 0 | 0 | yes |
| 6 translucent | 1920x1080 | 6 | 0 | 0 | yes |
| 6 translucent | 960x540 | 6 | 0 | 0 | yes |
| 7 culled | 1920x1080 | 6 | 0 | 0 | yes |
| 7 culled | 960x540 | 6 | 0 | 0 | yes |

**48 frames, 0 differing pixels, every frame byte identical.** On these scenes the two paths do not
merely agree within a tolerance; they produce the same bytes, including the per-pixel band scene (3)
and the scene with parts culled by the viewport (7).

## 3. The path each scene took, and why

Read from `MK3DSceneTemplate>>pathReport` after the last frame.

| # | scene | path | report |
|---|---|---|---|
| 1 | orbit, heavy | native | `native` |
| 2 | orbit, heavy, aa 2 | **pure** | native refused: `samples 2 is not in the native path; nativeSupersample is how a scene asks for it` |
| 3 | dolly in | native | `native` |
| 4 | rotated parts | **pure** | native refused part ringB: `part ringB is rotated: the flat path shades through MK3DRenderer>>shade:, which caches a colour per 1/48 of brightness, so the colour of a face depends on which face filled that bucket first` |
| 5 | textured gauge | **pure** | native refused part gauge: `part gauge is textured` |
| 6 | translucent parts | native | `native`, with 960 faces skipped |
| 7 | culled parts | native | `native` |
| 8 | painter | painter | `painter`, no path selection |

## 4. Milliseconds per frame, both routes, both canvas sizes

Median of frames 2..6. A dash means the native route does not exist for that scene: it refuses, and
what runs is the reference path, measured in the pure column.

| # | scene | 1920x1080 native | 1920x1080 pure | 960x540 native | 960x540 pure |
|---|---|---|---|---|---|
| 1 | orbit, heavy | **26 ms** | 580 ms | **29 ms** | 541 ms |
| 2 | orbit, heavy, aa 2 | - (refused: samples) | 1233 ms | - (refused) | 1250 ms |
| 3 | dolly in | **54 ms** | 1111 ms | **82 ms** | 1071 ms |
| 4 | rotated parts | - (refused: ringB rotated) | 566 ms | - (refused) | 551 ms |
| 5 | textured gauge | - (refused: gauge textured) | 573 ms | - (refused) | 556 ms |
| 6 | translucent parts | **23 ms** | 556 ms | **22 ms** | 556 ms |
| 7 | culled parts | **23 ms** | 625 ms | **27 ms** | 584 ms |
| 8 | painter | - | 1926 ms (painter) | - | - |

Scene 3 is not a fixed cost: the camera dollies in, so the pure path goes 670, 842, 1111, 1436, 1752 ms
over the move and the native path 29, 40, 54, 77, 102 ms. Both are pixel-bound once the object fills
the frame; the ratio holds at 14-22x.

## 5. The two filters at two samples, on the heavy scene

Scene 2 as shipped (reference path, `aa: 2`) against the same scene with `nativeSupersample: 2` added
and the native path asked for by name. Twelve frames of the same move at 1920x1080, per frame.

| frame | differing px | % of frame | MAD (channel units of 255) | max step |
|---|---|---|---|---|
| 1 | 135,900 | 6.55 | 0.0528 | 57 |
| 2 | 139,466 | 6.73 | 0.0543 | 60 |
| 3 | 147,258 | 7.10 | 0.0550 | 64 |
| 4 | 158,632 | 7.65 | 0.0602 | 64 |
| 5 | 146,449 | 7.06 | 0.0577 | 65 |
| 6 | 158,244 | 7.63 | 0.0653 | 64 |
| 7 | 127,105 | 6.13 | 0.0613 | 65 |
| 8 | 127,324 | 6.14 | 0.0603 | 65 |
| 9 | 98,135 | 4.73 | 0.0483 | 64 |
| 10 | 73,959 | 3.57 | 0.0389 | 64 |
| 11 | 61,890 | 2.99 | 0.0327 | 65 |
| 12 | 59,981 | 2.89 | 0.0295 | 63 |

Differing pixels 2.89-7.65% (mean 5.77%), MAD 0.0295-0.0653, max channel step 65.

Temporal behaviour, the same three measures round 32 used:

| measure | value |
|---|---|
| lag-1 autocorrelation of the differing-pixel count | 0.767 |
| largest frame-to-frame jump | 31,139 pixels, 26.1% of the mean |
| sign-flip rate among channel differences that differ in consecutive frames | **0.000** (631,920 channel pairs) |

Cost on the same scene, median of frames 2..12: **74 ms** supersampled native against **1204 ms**
reference `aa: 2`, 16.3x.

## 6. Two more measurements the scenes forced

**A translucent part is dropped, not blended, by both depth paths.** Scene 6 with the front element and
baffle at alpha 1.0 against the same scene at alpha 0.32 and 0.5, native, 1920x1080, one frame:
7,903 pixels differ (0.38%), max channel step 197, and the path's own counter says 960 faces skipped
with 670 fewer triangles drawn. What changes is that the lens area shows whatever is behind it. The
painter path draws the same part and blends it - scene 8 takes 1926 ms per frame against the depth
path's 556 ms to do so.

**Culled geometry costs nothing and shows nothing.** Scene 7 carries 120,032 triangles in 18 parts; the
native path draws 57,000 of them. The part placed at x 1500 never appears, the disc facing away adds 64
triangles and no pixels, and the part crossing the right edge contributes only the part inside the
viewport. The frame's drawn-pixel count and its bytes match a scene without them.

## 7. What the new scenes show that the old ones did not

1. **Refusal is scene-shaped, and the old scenes understated what that costs.** Three of these eight
   scenes never reach the native path: two by refusal (one rotated ring, one textured gauge) and one
   because it is a painter scene. On a shipped 68k-triangle scene a rotated dial costs one scene its
   acceleration; here one rotated ring on a 120k-triangle scene costs 566 ms against 26 ms, 21x. A
   single rotated bolt anywhere in a product throws the whole frame onto the reference path, and the
   fallback is per scene, not per part.
2. **Translucency is a depth-path hole, not a native-path hole.** Neither depth path blends a
   translucent part; both skip it. The shipped depth scenes always carry `shell` at alpha 1, so seven
   rounds of measurement never touched this. It is 7,903 pixels of the frame drawn as if the part were
   not there.
3. **960x540 is not cheaper than 1920x1080 on either path.** Pure: 541 against 580 ms on scene 1. Native:
   29 against 26 ms, slightly worse because it composites through the canvas at the smaller size and
   writes the surface directly at 1080p. The cost of both paths is the 1920x1080 rasterisation, so the
   canvas size buys nothing but the blit. The old tables reported the two sizes side by side without
   that conclusion being visible, because the scenes were light enough for the difference to hide in
   noise.
4. **The filter difference is bigger and less smooth on detailed geometry.** Round 32 measured 5.6-7.1%
   of pixels, largest frame jump 13.7% of the mean, on three camera scenes. On the rig: 2.9-7.7%, largest
   jump 26.1%. The sign-flip rate is still 0.000, so the difference still never alternates, but its
   magnitude swings twice as hard between frames. A scene with fine concentric rings and 120k triangles
   is a harder test of a box filter than a camera body, and it moved the stability number against the
   engine.
5. **The native path scales with triangles, the reference path with pixels.** 120k triangles in 26 ms is
   4.6M triangles/s; the reference path at 580 ms is 0.2M. The old numbers could not separate the two
   because no shipped scene was heavy enough for the triangle term to dominate.

## 8. What this round does not claim

- It does not claim these scenes are representative of what users will render. They are eight scenes
  authored in the same round that measured them, by the same hand. The geometry, cameras and keys are
  in `examples/round34/rig_gauntlet_spec.json` so anyone can re-run them, and the triangle counts and
  part counts are printed by the harness rather than counted by eye.
- It does not re-measure the old scenes or restate their numbers. Those stand as their rounds recorded
  them, on the scenes they used.
- It does not fix the refusals, the translucent-part hole, or the canvas-size cost. It records them.
- The 26.1% frame jump is one scene on one machine with one vCPU; the run-to-run noise on this box is
  visible in the per-frame millisecond series (a 19 ms frame next to an 88 ms one at the same size).
  The jump is well outside that noise, but it is one measurement, not a distribution.

## 9. How it was measured

`MKSpecRenderJob` was not used for the per-frame numbers, because it encodes to H.264 and the comparison
is on canvas bytes. Each run built one scene through `MKVideoSpec>>templateFor:` and drew it with the
same call the job uses (`nc draw:` with the canvas transform, `scene paint value: c value: nc value: u`),
timed the draw alone, copied the canvas surface into a `ByteArray` and wrote it raw. Scene overrides
(`path`, `aa`, `nativeSupersample`, `renderer`, `parts`) were merged into the scene dictionary before it
was built, so every comparison is the same tree with one key different. `MK_NATIVE_DIR` was set on
every run; without it the template draws the reference path and the comparison would be the reference
path against itself.

Suite: 287 tests, 0 failures, 0 errors.
