# Round 13: smooth shading, a faster fill, and parts the asset does not have

Round 12 put a real 27k-triangle mesh in the engine. This round fixes what the frames showed was
weakest: the faceted look, the callouts landing in the wrong place with AA on, and the fact that a
closed shell has nothing inside to show.

## 1. Gouraud shading on smooth vertex normals

`MK3DMesh>>normals` computes area-weighted vertex normals once per mesh: every face adds its
un-normalised normal to its vertices, then each vertex is normalised and cached. The rasteriser
evaluates the light at each vertex with that normal (`MK3DRenderer>>shadeWord:normal:center:`, which
answers a packed ARGB word instead of a Color so 21k vertices per frame stay affordable) and
interpolates the three colours across the triangle. The painter path is unchanged and still flat, so
the comparison in the video compares like with like.

## 2. A faster inner loop

The scanline filler used to recompute the three edge functions, the interpolated depth and the colour
from scratch for every pixel. It now computes each of them once per row and steps them by a constant
per pixel: the inner loop is adds, a depth compare and a word write. That paid for Gouraud and then
some.

Measured, one CPU, 1920x1080, same pose, 13,234 faces after culling:

| renderer | round 12 | round 13 |
| --- | --- | --- |
| painter (unchanged code path) | 459-494 ms | 139 ms |
| z-buffer, `aa: 1` | 490 ms | 338 ms |
| z-buffer, `aa: 2` | 1,059 ms | 626 ms |

The painter number moves because the first measurement included warm-up; the rasteriser numbers are
the same probe before and after the loop rewrite, and the round 13 numbers are the ones to trust.

Full video: 8 scenes, 440 frames, 22.0 s at 20 fps, 450,362 B, 139.0 s wall on one CPU.

## 3. Parts the asset does not have: the `extras` key

A new `scene3D` key builds parts from the engine's own primitives and adds them to the imported
model, so a teardown has something real inside the shell:

```json
"extras": [
  { "name": "sensor", "shape": "box", "size": [57.5, 42.5, 5], "at": [12, 0, -62],
    "color": [0.20, 0.46, 0.42] },
  { "name": "element_front", "shape": "disc", "size": [15, -46], "at": [18, 0, -46],
    "color": [0.36, 0.46, 0.62] }
]
```

`shape` is `box`, `cylinder` or `disc`; each entry takes `at`, `color`, `explode`, `alpha`,
`rotation` and `sides`, exactly like a part override. The internals in the example are a sensor, a
board, a battery and two lens elements. They are procedural - the glTF has no interior at all - and
the spec, the docs and the video caption say so.

## 4. The callout bug from round 12

With `aa: 2` the rasteriser prepares the camera for the supersampled buffer (3840x2160), and
`drawLabels:` then projected the anchors with that camera, so every leader ran off to twice its
coordinates. `MK3DRasterizer>>render:explode:on:` now puts the camera back on the logical size after
the blit. Labels are correct at any `aa`.

## What is still not good enough

The user's read is right: the asset's own elements are the weak part now.

- **No textures.** The file's 2K set is still unused, so every surface is one flat colour per
  material group. A real camera is black leather, chrome and glass; ours is one white body.
- **The mesh is a shell.** The body is a closed box with no interior; the internals we show are
  boxes and discs we place, not the geometry of a camera.
- **Coarse silhouette where it matters.** The strap is a flat ribbon, the lens barrel is smooth
  where a real one has stepped rings and knurling, the body has no fillets, no screws, no dials.
- **No transparency in the depth path**, so glass elements cannot be glass.

Round 14 addresses this from the other side: a parametric part library (lathe/revolve profiles,
bevelled boxes, extrusions with holes, knurling, screws, dials, spherical lens caps) and a camera
assembled from it, using this mesh only as a reference for proportions.
