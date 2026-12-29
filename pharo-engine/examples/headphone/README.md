# examples/headphone - the clip's own headphone, and the engine at 16 samples

The headphone the round-27 clips showed, as the product itself: ten parts built from the engine's own
parametric primitives, exported as a mesh, drawn by a single self-contained WebGL2 page you can drag and
zoom, and rendered by the engine at the highest quality its paths allow.

The model is not a rebuild. It is the geometry the round-27 clips were rendered from, recovered from the
source that wrote it, and it reproduces the clip's still `r27_still_pixel.png` byte for byte: 0 differing
pixels of 2,073,600, max channel step 0, at the clip's camera.

| file | what it is |
| --- | --- |
| `headphone_model.st` | class `MKHP` and its `build`: the clip's model. 10 parts, 4,990 vertices, 9,756 triangles |
| `headphone_export.st` | writes `mesh.json` from that model and renders the same scene through the engine at two yaws into `out/` |
| `headphone_render.st` | renders the model at the clip's camera at any quality the engine allows (path, supersamples, band, AO) into a raw BGRA frame, one frame or a sequence |
| `mesh.json` | the export: per-part colour, roughness and vertex range, then positions (thousandths of a millimetre), normals (ten-thousandths), baked per-vertex AO (thousandths) and 1-based indices |
| `headphone_scene.json` | the scene: camera, render settings, every part with the primitive that built it, the measurements below, and the reproduce commands |
| `viewer_template.html` | the page, with one `__MESH__` placeholder; no network calls, no CDN, no libraries |
| `build_viewer.py` | puts `mesh.json` into the template and writes `viewer.html` |

`viewer.html` is generated, not committed: it is 354,395 bytes of template plus mesh, and one command
rebuilds it byte for byte.

## The model

Ten parts, all from `MK3DMesh` primitives: a rounded-rect section swept along a 190 degree arc for the
headband, a 10 point lathe lens per cup (64 sides), a torus cushion per cup (R 34, r 10, 48 by 16), a
rounded box arm and a cylinder pivot per side, and a Bezier tube cable (radius 2.6, 10 sides) running out
of the bottom of the frame. Units are millimetres; the cups face along x and the head would sit between
them at the origin. Every turn is baked into the vertices rather than carried as a part rotation, because
the export needs smooth per-vertex normals and per-vertex baked AO and a rotated part renders through the
flat path.

## Reproduce the clip's still

```sh
cd pharo-engine
bash scripts/build_native.sh
PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st \
    examples/headphone/headphone_model.st examples/headphone/headphone_render.st
```

with `HP_RAW=/tmp/still.raw HP_YAW=-0.75 HP_DIST=534.25 HP_PATH=native HP_AA=1`. Expected output:
`PARTS 10 VERTS 4990 TRIS 9756`, then `FRAMES 1..1 1920x1080 path native aa 1 ...`.
`ffmpeg -f rawvideo -pix_fmt bgra -s 1920x1080 -i /tmp/still.raw -frames:v 1 still.png` gives the clip's
still back, byte for byte.

## How hard the engine goes, and what each step buys

The clip was rendered on the native path at one sample per pixel, 1920x1080, studio shading, AO on, the
reflection band evaluated per pixel. Everything below is the same camera and the same model, so every
number is a rendering change and nothing else. Times are one core, this machine.

| path | samples per axis | ms per frame | pixels differing from the clip still | mean abs difference | pixels off by more than 8/255 | mean abs difference from 4x |
| --- | --- | --- | --- | --- | --- | --- |
| native | 1 | 28 | 0 | 0.000 | 0 | 0.0674 |
| pure | 1 | 287 | 0 | 0.000 | 0 | 0.0674 |
| pure | 2 | 877 | 73,916 (3.565%) | 0.062 | 2,465 (0.119%) | 0.0342 |
| pure | 3 | 1,397 | 56,632 (2.731%) | 0.056 | 1,987 (0.096%) | 0.0250 |
| pure | 4 | 2,210 | 70,621 (3.406%) | 0.067 | 2,565 (0.124%) | 0 |

Read it as two separate facts. The two 1-sample paths are the clip exactly: the native path and the pure
path agree to the byte, which is the parity claim the engine makes, now held on this model. Supersampling
changes 0.1-0.12% of the frame, all of it on the silhouette edge: the shape does not move, the staircase
goes. Measured against the 4x render as ground truth, 1 sample is off by 0.0674 mean absolute (2,565
pixels by more than 8/255), 2x by 0.0342 (1,431), 3x by 0.0250 (1,020). Past 4x the change is below the
8-bit quantisation of the frame.

The native path refuses samples other than 1 (`canRender:` says so), so 16 samples per pixel is the pure
path's 4x4 grid, and that is the ceiling: `MK3DRasterizer` at 1920x1080 with `samples: 4` draws into a
7680x4320 buffer and filters it down. Higher than that needs more memory than this box has.

## The fit, measured

The clip still's silhouette: bounding box x 550..1289, y 192..1079 (the cable runs off the bottom), widest
row 737 px at y 570, body 588 px tall from y 193 to y 781, so the body is 588 by 737, ratio 0.80. This
model renders that bounding box to the pixel and the same frame to the byte; the silhouette IoU against
the clip still is 1.000000 at one sample and 0.990-0.992 at 2x to 4x, where the soft edge falls below the
3/255 threshold used to cut the mask.

The rebuild this file used to carry measured 459 by 558 (ratio 0.82) against the same still. It is gone.

## Regenerate the page

```sh
python3 examples/headphone/build_viewer.py     # -> examples/headphone/viewer.html
```

Open that file from disk in any browser with WebGL2. It fetches nothing and has no dependencies. The page
carries the same ten parts, 4,990 vertices and 9,756 triangles as the engine.

## What the viewer does

- drag left/right to turn, up/down to tilt (pitch stops at about +/-66 degrees), with light inertia
- wheel or pinch to zoom, clamped to 249-1667 mm from the model centre: it cannot get inside the mesh
  (the body radius is 161 mm) and cannot shrink to a dot
- `Reset` returns to the opening pose; one line of text says what the controls are; arrow keys work too
- opens at yaw -0.75, pitch 0.10, distance 695, vertical field of view 30 degrees, on the engine's
  orbit camera (`MK3DCamera`, same projection maths)

## What it does not do

- **No surface grain, no contact shadow, no textures.** None of them are used by this model, and none of
  them are implemented in the page. The engine has all three: `MK3DPart>>grain:`, the contact shadow in
  the scene template, and `MK3DTexture` with its `_bc_`/`_mr_` maps. Adding grain or a texture would
  change the look away from the clip, so this example does not.
- **The shading is close to the engine, not the engine.** The page evaluates the studio formula per pixel
  in GLSL: `ambient*AO + 0.85*Lambert + 0.20*fill + 0.40*rim^3`, specular 0.35 at shininess 22 with blue
  times 1.1, plus the reflection band `0.6*(1-t^2)^2*(1-0.6*roughness)` with
  `t = (rd.y-0.10)/(0.015+0.20*roughness)` added scaled by the base colour, which is what
  `fillRowsBand:` does. At the engine's own camera against the engine's per-pixel render of the same mesh:
  silhouette bounding box identical to the pixel, silhouette IoU 0.901, mean absolute difference 1.48 of
  255 per channel over the object, 2.2% of object pixels off by more than 8/255, 1.0% by more than 24/255.
  Where it differs:
  - the engine's per-pixel path interpolates the already-normalised per-vertex view direction; the page
    interpolates the world position and normalises per pixel
  - the engine rounds to 8-bit words at each step; the page stays in float and rounds once
  - the engine culls and sorts faces on the flat path and uses a depth buffer on the smooth path; the
    page always uses a depth buffer
  - the engine stills are 2x supersampled; the page uses the browser's MSAA
  - the background gradient (28,30,38 to 4,5,8) is drawn by a full-screen shader
- **It is not a renderer.** One model, one light, one background, no scene graph, no explode, no timeline.

## The rotated-part bug this ran into

A part whose `rotation` was not zero drew **nothing at all**: `MK3DRasterizer>>raster:explode:` gave
`fan:` a single colour word for the whole flat face, and `fan:` loops `2 to: words size - 1`, so it
emitted no triangles. Fixed on round-23 by `e5ae9de`, which adds `fanFlat:depth:word:` and repeats the
face colour per corner, so the flat route keeps `fan:`'s contract and the face fills. That commit also
adds `MK3DRotatedTest`, which holds a rotated part to exactly the pixels of the same box with the
rotation baked into the mesh.

What the fix does not cover:

- a rotated part still cannot go through the native rasteriser (`canRender:` rejects it)
- a rotated part still takes the flat route in the pure path: one colour per face, from
  `MK3DRenderer>>shade:`, with the mean AO of its corners rather than per-vertex AO
- a rotated part that carries a texture is filled with that flat colour instead of the texture, because
  the textured route needs the model-space normals a rotated part does not have

This model bakes every turn into the mesh vertices (`MKHP>>rotMesh:by:`), so it stays inside the smooth
path the numbers above were measured on.

## Provenance, plainly

The round-27 clips were rendered from a model script that lived in an agent's workspace, and that
workspace is gone. This file is that script's content, recovered from the run record that wrote it and
checked against its output: 4,990 vertices and 9,756 triangles, and a render of the clip's camera that
matches `r27_still_pixel.png` to the byte. Nothing here was re-modelled or re-proportioned.

This addition touches no engine source and no test: everything it needs is under `examples/headphone/`.
