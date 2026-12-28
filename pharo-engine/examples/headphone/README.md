# examples/headphone - the round-27 headphone as something you can turn yourself

A ten-part headphone built from the engine's own parametric primitives, exported as a mesh, and drawn by a
single self-contained WebGL2 page you can drag left and right and zoom in and out. It is the object the
round-27 clips showed (the per-pixel band on the cup rim, the blit removed), rebuilt as a scene that lives
in the repo instead of in somebody's workspace.

| file | what it is |
| --- | --- |
| `headphone_model.st` | class `MKHP` and its `build`: headband swept along an arc, two lathe cups, two torus cushions, a rounded-box arm and a cylinder pivot per side, a Bezier tube cable. 10 parts, 4,782 vertices, 9,352 triangles |
| `headphone_export.st` | writes `mesh.json` from that model and renders the same scene through the engine at two yaws into `out/` |
| `mesh.json` | the export: per-part colour, roughness and vertex range, then positions (thousandths of a millimetre), normals (ten-thousandths), baked per-vertex AO (thousandths) and 1-based indices |
| `headphone_scene.json` | the scene: camera, render modes, every part with the primitive that built it, the measurements below, and the reproduce commands |
| `viewer_template.html` | the page, with one `__MESH__` placeholder; no network calls, no CDN, no libraries |
| `build_viewer.py` | puts `mesh.json` into the template and writes `viewer.html` |

`viewer.html` is generated, not committed: it is 341,263 bytes of template plus mesh, and one command
rebuilds it byte for byte.

## Rebuild the mesh from the engine

```sh
cd pharo-engine
bash scripts/build_native.sh
PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st \
    examples/headphone/headphone_model.st examples/headphone/headphone_export.st
```

Both scripts go in one run: the first defines the class, the second builds it and writes the files.
Expected output: `PARTS 10 VERTS 4782 TRIS 9352`, `JSON 317 KB`, two `STILL` lines, `DONE`.
It writes `examples/headphone/mesh.json` and, through the engine, `out/headphone_yaw-075.png` and
`out/headphone_yaw000.png` at 1920x1080 (studio shading, AO on, band evaluated per pixel, 2x supersampled).

## Regenerate the page

```sh
python3 examples/headphone/build_viewer.py     # -> examples/headphone/viewer.html
```

Open that file from disk in any browser with WebGL2. It fetches nothing and has no dependencies.

## What the viewer does

- drag left/right to turn, up/down to tilt (pitch stops at about +/-66 degrees), with light inertia
- wheel or pinch to zoom, clamped to 249-1667 mm from the model centre: it cannot get inside the mesh
  (the body radius is 161 mm) and cannot shrink to a dot
- `Reset` returns to the opening pose; one line of text says what the controls are; arrow keys work too
- opens at yaw -0.75, pitch 0.10, distance 695, vertical field of view 30 degrees, on the engine's
  orbit camera (`MK3DCamera`, same projection maths)

## What it does not do

- **No surface grain, no contact shadow, no per-part AO off, no textures.** None of them are used by this
  model, and none of them are implemented in the page.
- **The shading is close to the engine, not the engine.** The page evaluates the studio formula per pixel
  in GLSL: `ambient*AO + 0.85*Lambert + 0.20*fill + 0.40*rim^3`, specular 0.35 at shininess 22 with blue
  times 1.1, plus the reflection band `0.6*(1-t^2)^2*(1-0.6*roughness)` with
  `t = (rd.y-0.10)/(0.015+0.20*roughness)` added scaled by the base colour, which is what
  `fillRowsBand:` does. At the engine's own camera (yaw -0.75, pitch 0.10, distance 876, target 0,-26,0,
  1920x1080) against the engine's per-pixel render of the same mesh:
  silhouette bounding box identical to the pixel (x 661..1224, y 262..1079), silhouette IoU 0.901,
  mean absolute difference 1.48 of 255 per channel over the object, 2.2% of object pixels off by more
  than 8/255, 1.0% by more than 24/255. Where it differs:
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

This model still bakes every turn into the mesh vertices (`MKHP>>rotated:by:`), and that is deliberate
rather than a leftover: the export needs smooth per-vertex normals and per-vertex baked AO, and a rotated
part renders through the flat path, which has one normal per face and the mean AO of its four corners.
Baking the turn keeps the geometry inside the smooth path that the numbers above were measured on.

## Provenance, plainly

This is a **rebuild**, not the geometry of the round-27 clips: that model existed only in an agent's
workspace and is gone. Proportions were matched by measuring the clip still (`r27_still_pixel.png`): the
clip body is 588 px tall by 737 wide (ratio 0.80); this rebuild renders 459 by 558 (0.82) at the same
camera. Band width, cup diameter, cushion section, arm and pivot placement and the cable path were tuned
against it. It reads as the same object; it is not vertex-identical to the clips.

Frame rate, measured not guessed: headless Chrome 159 with software rasterisation (SwiftShader, no GPU)
at 1280x720, 25 fps, 40 ms per frame; a blank page in the same browser paces at 16.4 ms, so that is render
cost and not a vsync cap. No GPU was available on that box to measure.

This addition touches no engine source and no test: everything it needs is under `examples/headphone/`.
