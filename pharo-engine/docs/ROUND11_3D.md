# Round 11: software 3D in the Pharo engine

A 3D scene type for the existing spec pipeline: a product built from procedural parts, an orbiting
camera, an exploded view, a see-through shell and 2D callouts, drawn by Smalltalk code into the same
Athens canvas every other scene uses. No GPU, no OpenGL, no external renderer, no new dependency.

Example: `examples/camera/camera_spec.json` (six scenes, 23 s). Render:

```sh
python3 scripts/spec_render.py examples/camera/camera_spec.json --mode full --out out/camera_3d.mp4
scripts/validate_spec.sh examples/camera/camera_spec.json
```

## The classes (MK-Pipeline)

| class | what it is |
| --- | --- |
| `MKVec3` | 3D vector: add, subtract, scale, dot, cross, length, normalized, `rotatedBy:` Euler XYZ |
| `MK3DMesh` | vertices + polygon faces (any vertex count); `boxW:h:d:`, `cylinderR:from:to:sides:`, `ringOuter:inner:from:to:sides:`, `discR:at:sides:`, plus `bounds`, `scaledBy:`, `centeredScaledTo:` |
| `MK3DPart` | one solid: mesh, position, rotation, explode direction, colour, alpha; `worldVertices:`, `anchor:` |
| `MK3DCamera` | orbit camera: target, yaw, pitch, distance, fov; `prepareFor:height:` builds eye + basis, `project:` maps a point to 1920x1080 and leaves its depth in `lastDepth` |
| `MK3DFace` | one painted polygon: screen points, sort depth, shaded colour, part name |
| `MK3DRenderer` | projects, culls, shades, sorts, paints; keeps `painted`, `culled`, `behind` counts and a colour cache |
| `MK3DModel` | `named: 'camera'` builds the demo product: 26 parts, 1288 faces, 1050 vertices |
| `MK3DSceneTemplate` | spec kind `scene3D`: camera keys, explode keys, shell alpha keys, labels, background, shadow |
| `MKObjLoader` | Wavefront OBJ reader: `v` and `f` lines, n-gons kept, negative indices resolved, `vt`/`vn`/`usemtl` ignored |

## How a frame is drawn

1. `MK3DSceneTemplate >> paint:nc:t:tl:` paints the background gradient and a soft floor shadow.
2. It reads the camera, the explode amount and the shell alpha at time `t` from the scene keys
   (linear between keys, smoothed with a smoothstep).
3. `MK3DRenderer >> render:explode:on:` transforms every part's vertices (rotation, position, explode
   offset), projects them, drops faces whose outward normal points away from the camera, shades the
   rest (ambient + Lambert from a key light + a second fill light + rim term + a small Blinn specular),
   sorts by mean view depth farthest first and fills the polygons.
4. Callouts project a part anchor, draw a leader quad and a text plate.
5. The scene's timeline layer is painted last, so headings, texts and captions behave exactly as in
   every other scene kind.

## Spec keys

```json
{"kind":"scene3D","seconds":5,"model":"camera",
 "camera":[[0,1.30,0.30,980],[5,1.60,0.38,1150]],
 "explode":[[0,0],[3.2,1]],
 "shell":[[0,1],[2.5,0.20]],
 "shellParts":["shell","frontPlate"],
 "target":[0,20,30],
 "fov":38,
 "labels":[{"text":"Glass elements","part":"glass3","at":[220,230],"from":2.6},
           {"text":"Sensor","part":"sensor","at":[1500,560],"from":3.3}],
 "bgTop":[0.07,0.08,0.12],"bgBottom":[0.01,0.01,0.025],"shadow":true}
```

`camera` keys are `[t, yaw, pitch, distance]`; `explode` and `shell` are `[t, value]`; a label anchors
to a part name or a world `point` and fades in at `from`. All keys except the common ones are optional.

## Measured cost, one CPU, 1920x1080

| what | number |
| --- | --- |
| model | 26 parts, 1288 faces, 1050 vertices |
| 3D pass alone, 737 faces painted (551 culled), no background/labels | 14 ms per frame |
| full `scene3D` frame (background gradient, 14 glow discs, shadow, 3D, callouts, timeline) | 28.7 - 35.6 ms per frame over 360 rendered frames |
| encoder pipe + tail per scene | 115 - 167 ms per 80-100 frames |
| whole video: 460 frames, 23.0 s, 20 fps, 1920x1080 | 14.3 s wall, 1.17 MB |

The 3D geometry is not the bottleneck: about a third of a frame is Athens polygon fill, the rest is
background and compositing. A second light and the colour cache cost nothing measurable.

## What looks convincing, and what does not

Convincing: the silhouette and proportions of the camera, the lens stack (mount ring, barrel, focus and
zoom rings, front ring, three glass elements, aperture), the exploded read of the parts travelling
along their own directions, the callouts, and the see-through shell in the interior scene.

Not convincing: flat shading gives hard facets on every cylinder; there is no texture, no ambient
occlusion, no shadow cast by the product onto itself, no anti-aliasing on the polygon edges, and the
glass is a translucent solid rather than a refractive element. The body is a box, so it reads as a
generic camera, not a specific product. The interior is a fade of the shell, not a real cutaway.

## Honest limits of the renderer

- **Painter's algorithm, not a z-buffer.** Faces are sorted by their mean depth. Two faces that cut
  through each other can come out in the wrong order. Nothing here writes a depth buffer.
- **No clipping.** A face with any vertex behind the near plane is dropped, so geometry that comes
  within about 2 units of the camera disappears instead of being clipped.
- **Alpha is approximate.** Translucent parts are blended in the same sorted pass, so a translucent
  face in front of another translucent face can be composited in the wrong order.
- **No textures, no per-pixel shading.** Colour is constant per face; the colour cache is keyed by
  part, brightness bucket and alpha bucket, so two faces of one part at the same brightness share a
  `Color` object.
- **No anti-aliasing.** Cairo fills polygons with its own rasteriser; edges are hard.

## What a real product would need

A per-pixel depth buffer (or a real rasteriser), perspective-correct texturing or at least per-vertex
normals with Gouraud shading, ambient occlusion or a shadow map, anti-aliased edges (supersampling),
refraction for the glass, and real CAD geometry. The last one is the important one: `MKObjLoader` is
the door, but a real camera comes from a CAD export, not from 26 procedural boxes and cylinders.

## OBJ import: status

`MKObjLoader fromString:` / `fromFile:` are tested on OBJ text with `v`/`f`, quads, `vt`/`vn` lines and
negative indices, and `MK3DMesh >> centeredScaledTo:` normalises an imported mesh so it lands at the
same size as the procedural parts. **Untested on a real CAD or DCC export**: there is no OBJ file in
this repository, and material libraries, groups, smoothing groups and per-face materials are ignored.
