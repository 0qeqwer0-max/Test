# Round 12: a real mesh, a z-buffer and anti-aliasing

Round 11 drew a procedural camera (26 parts, 1,288 faces). This round drops a real asset into the
same pipeline, adds a per-pixel z-buffer renderer next to the painter's sort, and measures what each
one costs and what it looks like.

## The asset

| | |
| --- | --- |
| Model | `Camera_01` |
| Page | https://polyhaven.com/a/Camera_01 |
| Authors | Rajil Jose Macatangay (model, textures) |
| Published | 2020-03-30 |
| Licence | CC0 1.0 (public domain dedication) |
| Licence statement | https://polyhaven.com/license - "Our assets are all licensed as CC0"; "You do not need to give credit or attribution when using them (although it is appreciated)." |
| Downloaded | `Camera_01_2k.gltf` (9,886 B) + `Camera_01.bin` (845,028 B), glTF 2.0, 2K texture set not used |

Attribution is not required by CC0. The credit above is kept in this file and in `NOTICE` because it
costs nothing and the authors ask for it.

Nothing else was downloaded and no third-party code was run: the glTF is parsed by our own
`scripts/gltf2obj.py` (Python standard library only, reads the `POSITION` accessor and the triangle
indices, applies each node's matrix/TRS, writes `o` + `usemtl` per mesh and material). The OBJ it
writes is `examples/camera/camera01.obj`: 21,347 vertices, 26,987 triangles, 1,129,158 B, in four
material groups:

| group | triangles |
| --- | --- |
| `Camera_01_body` | 8,217 |
| `Camera_01_lens_body` | 7,924 |
| `Camera_01_strap` | 6,020 |
| `Camera_01_lens` | 4,826 |

### Budget

26,987 triangles is about 21x round 11's model, and it fits: no decimation was needed, so none was
done. The renderer draws 13,238 of those faces after back-face culling (13,749 culled), so the
per-frame cost is a culled-and-sorted 13k faces, not 27k. On this one-CPU machine that is the ceiling
of what still renders a 20 s video in a few minutes; a 10x larger mesh would need the culling pass
itself optimised before it was usable.

## What was added to the engine

- `MKObjLoader class>>groupsFromString:` / `groupsFromFile:` - one mesh per `usemtl` / `o` / `g`
  name, each with its own vertex array, so an imported part can be moved on its own.
- `MK3DModel class>>fromObj:scale:` - imports a file, centres it on its own bounds and scales the
  longest axis to `scale` units; `MK3DModel class>>boundsOf:` computes those bounds over groups.
- `MK3DRasterizer` - a second renderer: the same parts, camera and shading as `MK3DRenderer`, but
  every triangle is filled into a 32-bit ARGB buffer with a per-pixel depth buffer (1/z), so faces
  interpenetrate correctly instead of being ordered by a painter's sort. `samples: n` draws the
  buffer at n times the size and filters it down with `Form>>scaledToSize:`, which anti-aliases the
  edges; the finished buffer is blitted onto the Athens canvas in one image draw.
- `MK3DSceneTemplate` grew `renderer` (`painter` or `depth`), `aa`, per-part overrides (`parts`:
  name, explode vector, colour, alpha, rotation) and `obj` / `scale` in the spec.
- `MKSpecValidator` accepts the new `scene3D` keys.

## Measured, one CPU, 1920x1080, same pose, exploded

`examples/camera/camera_real_spec.json`, 13,238 painted faces:

| renderer | ms/frame | notes |
| --- | --- | --- |
| painter (round 11) | 459-494 | 13,238 painted, 13,749 culled |
| z-buffer, `aa: 1` | 490 | 168,976 pixels written |
| z-buffer, `aa: 2` | 1,059 | 675,841 pixels written at 3840x2160 |

Full video: 420 frames, 21.0 s at 20 fps, see `examples/camera/camera_real_spec.json`.

## What looks better, and what it costs

Better, and clearly so:

- **No seams.** The painter draws each face as its own filled path, so neighbouring triangles leave
  a dark hairline between them; on a 27k-face mesh that reads as a wireframe over the whole body.
  The z-buffer fills pixels, so the body is solid.
- **Correct overlap.** With a painter's sort, a face that is nearer on average can still be drawn
  behind one that is farther at the point where they meet; parts that interpenetrate (the lens
  inside its barrel, the strap crossing the body) show the wrong one. The depth test resolves this
  per pixel.
- **Clean silhouette.** `aa: 2` removes the stair-stepping on the outline and on the thin strap.

What it costs:

- **2.2x per frame for AA.** 490 ms -> 1,059 ms. Half of that is the four times larger pixel count,
  the rest is the filter-down pass.
- **Memory.** The frame buffers are a full ARGB image plus a 64-bit depth image: 24.9 MB at 1x,
  99.5 MB at 2x, allocated once per rasteriser.
- **Transparency is dropped, not blended.** In the depth path a part with alpha below 1 is skipped
  entirely (a single depth buffer cannot order transparent surfaces). The round 11 shell fade does
  not work there, so this spec keeps every part opaque; the painter path still fades.
- **No clipping, no texture.** Same as round 11: geometry outside the near plane is not clipped, and
  the 2K texture set was not downloaded, so surfaces are shaded flat by normal.

## Not done

- Textures: the glTF references a 2K texture set; we shade by normal instead, so no image decoding,
  no UV mapping and no filtering were added.
- The painter path was left as it was. It is still the faster one for small procedural models
  (round 11: 14 ms for the 3D pass on 737 faces), so both renderers stay.
