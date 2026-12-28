# Round 26: the look terms, what they cost, and where they live twice

Four terms were added or changed in round 26. Every one of them is a switch: a spec that asks for
nothing new renders as it did, and `shading: classic` still reproduces rounds 1-25 pixel for pixel.

Measured on this machine, Pharo 12, the shipping reference scene (`examples/camera/camera_param_spec.json`
scene 3, the Poly Haven Camera_01 at 26,987 triangles, 1920x1080, `aa: 1`, t = 2.5 s), best of 5:

| configuration | pure path | native path | painter path |
| --- | --- | --- | --- |
| classic, AO not applicable | **328 ms** | 176 ms | — |
| studio, AO off | **397 ms** | 174 ms | 181 ms |
| studio, AO on | **399 ms** | 114 ms | 182 ms |

The two numbers that matter: the studio band costs **69 ms** per 1080p frame on the pure path, and the
baked AO costs **2 ms**. The native path's spread (114-176 ms) is noise on a frame that is already
three times faster than the pure one; the Athens blit at the end is most of what is left.

## The terms

### 1. The studio reflection band (round 26, commit "the studio look")

A narrow band around the horizon, added to the diffuse term. `MK3DRenderer>>studioTermNormal:vd:roughness:`
and `lightTerms` in `native/mkrnative.cpp`.

Turn: `MK3DRenderer>>shading:` `#studio` / `#classic`; scene key `"shading"`. Width and strength come
from `MK3DPart>>roughness` (scene key `"roughness"`, 0 polished .. 1 rough, default 0.45), which is
`t := (rd y - 0.10) / (0.015 + (r * 0.20))` — the 0.10 is the band's height, the 0.015 the floor of its
width, the 0.20 how much roughness widens it, and `0.6 * band * (1 - (0.6 * r))` its strength. The
window is hard (`|t| > 1` answers exactly 0), which is what keeps a face outside the band at its
classic value. It uses only `+ - * /`: no `exp`, no trig, because the VM's `exp` and `cos` differ from
libm by one ulp on some arguments and the term is written twice.

### 2. The baked ambient occlusion (round 26)

`MK3DMesh>>ambientOcclusion` bakes one value per vertex, 0 enclosed .. 1 open, once per mesh and
cached. It multiplies the **ambient term only** — `(ambient * ao) + (diffuse * lam) + ...` — in
`MK3DRenderer>>shadeWord:...ao:`, `>>shade:...ao:` and `>>lightWord:...ao:`, and in `lightTerms`.

Turn: `MK3DRenderer>>ao:` (default on) with `aoActive` = `studio AND ao`, so `#classic` never carries
it; scene key `"ao"`; per part `MK3DPart>>ao` (scene key `"ao"` inside a `parts` entry). A frame that
switches AO mode rebuilds the native mesh cache, and a classic or AO-off frame never pays for the bake.

The bake: a 24-cubed occupancy grid over the mesh bounds, marked by the mesh's own vertices; eighteen
fixed directions (twelve cube diagonals, six axes), cosine weighted; a direction counts only within
about 72 degrees of the vertex normal (`dn > 0.30`); eight samples at 3..10 cells out, stopping at the
first marked cell. Three cells out, not two: a ray two cells out still passes through the cell shell of
the surface it left, and on a convex sphere that read as 0.59 — a convex surface occluding itself.

Baked values, measured (`min / mean`):

| mesh | vertices | min | mean |
| --- | --- | --- | --- |
| box 100 x 60 x 40 | 8 | 1.000 | 1.000 |
| sphere R 46 | 8,258 | 1.000 | 1.000 |
| cylinder R 40 | 74 | 1.000 | 1.000 |
| torus R 46, r 24 | 4,608 | 0.364 | 0.841 |
| Camera_01_strap | 4,684 | 0.165 | 0.872 |
| Camera_01_lens_body | 6,128 | 0.000 | 0.750 |
| Camera_01_lens | 2,987 | 0.000 | 0.540 |
| Camera_01_body | 7,548 | 0.000 | 0.790 |

Flat faces and convex solids come out at exactly 1.0, which is the rule this term has to keep: a bake
that darkens a convex silhouette or a flat face is wrong and gets fixed, not shipped. The 0.000 values
are interior vertices (inside a lens barrel, behind a strap), which is correct.

Cost of the bake, per mesh, once per mesh at build time and cached:

| mesh | vertices | triangles | bake |
| --- | --- | --- | --- |
| sphere R 46 | 8,258 | 16,320 | 30 ms |
| torus R 46, r 24 | 4,608 | 4,608 | 18 ms |
| Camera_01_lens | 2,987 | 4,826 | 10 ms |
| Camera_01_body | 7,548 | 8,217 | 27 ms |
| the reference scene, all four meshes | 21,347 | 26,987 | **79 ms** |

### 3. The template contact shadow (round 26)

Rounds 1-25 drew a fixed 300 x 62 ellipse at 960 @ 790, three passes, whatever the object was. It is
now the product's own footprint: `MK3DPart>>worldBounds:` (eight corners of the part's box, turned and
moved, so it costs the same on a 74 vertex cylinder as on a 7,548 vertex shell), unioned by
`MK3DSceneTemplate>>shadowBox:`, drawn as three circles on the ground plane at the product's lowest
point and projected through the camera.

Turn: scene key `"shadow"` (true/false, default true); `"floor"` puts the plane at a fixed world y.
The three passes are scales 1.0 / 0.78 / 0.58 with alphas 0.16 / 0.16 / 0.14, in `>>shadow:`.

Because it is drawn on the canvas before either renderer runs, the depth path and the painter path get
the same shadow. Cost: **1 ms** per frame, measured as twenty draws in a row (20 ms), of which the
footprint itself is 0.5 ms (twenty footprint computations in 10 ms).

### 4. The background grid (round 26)

One pixel lines on a 60 px pitch over the gradient, so a still has a designed background instead of a
flat wash. Turn: scene key `"grid"` (default false), with `"gridStep"` (60) and `"gridAlpha"` (0.05).
Cost: one path and one fill, measured at under 10 ms per 1080p frame (on/off 405 vs 411 ms is the
frame's own noise). The first version drew 51 separate lines and cost 77 ms; that is why it is one path.

## What lives in both the image and the C file

`native/mkrnative.cpp` is the same arithmetic as the image, written twice. Everything below is a term
that exists in both places and must be changed in both, or the parity tests fail (which is the point of
`MK3DNativeTest`):

| term | image | C |
| --- | --- | --- |
| ambient, diffuse, fill strength, rim strength, specular, shininess | `MK3DRenderer>>setCamera:width:height:`, `>>shadeWord:...ao:`, `>>shade:...ao:` | `lightTerms`, `shadeWordC`, `shadeFlatWordC` |
| the light and fill directions | `MK3DRenderer>>light:`, `>>setCamera:...` | `Mkr2Frame>>light`, `>>fill` |
| the studio band (round 26) | `MK3DRenderer>>studioTermNormal:vd:roughness:` | `lightTerms` |
| the ambient occlusion (round 26) | `MK3DRenderer>>aoOf:face:` / `>>aoArrayFor:`, `MK3DMesh>>aoForFace:` | `lightTerms`, the face mean in `renderFrame2` |
| per-vertex rotation, translation, projection (round 25) | `MK3DPart>>worldVertices:explode:`, `MK3DCamera>>project:` | `renderFrame2`, `projectPoint` |
| the scanline fill, the depth buffer, the two-sided swap, the grain branch (round 25) | `MK3DRasterizer>>fillRows:...` | `fillTriangle` |
| the packed word rounding | `wordFor:alpha:`, `shadeWord:` | `comp255`, `channelDegrees`, `colorComponent` |

Two things deliberately live only in the image and cross the boundary as numbers: the camera basis
(`MK3DCamera>>prepareFor:height:`, twelve doubles) and the cosine and sine of each part's rotation. The
VM's `cos` differs from libm by one ulp on some arguments, and one ulp there moves every projected
vertex — round 25 measured 28,807 of 2,073,600 words differing before that moved.

The structs are checked at load: `MKRasterLib>>expectedAbi2` lists magic, version, sizeof frame (272),
sizeof part (**232**, was 224), the frame's parts/out/stats offsets, the part's rotCos/color/alpha
offsets, the AO pointer offset (**224**) and the frame's AO flag offset (**268**). A library built
before round 26 answers version 2 and is refused at load with the field named.

## Parity, this round

`MK3DNativeTest` renders the same scene both ways and counts differing words:

| scene | words compared | differing |
| --- | --- | --- |
| box, 320x200 | 64,000 | 0 |
| three boxes, 400x300 | 120,000 | 0 |
| cylinder with grain, 320x240 | 76,800 | 0 |
| sphere + torus, studio + AO, 320x240 | 76,800 | 0 |
| **reference scene, studio + AO, 1920x1080** | **2,073,600** | **0** |

And the switch is proven, not assumed: classic reproduces `07baa3...` (small scene) and `1e9038...`
(reference scene) from before round 26, and studio with `ao: false` reproduces `501b22...` (small
scene) and `30085b...` (reference scene) from `0a130e5`.

## Stills

- `docs/round26_ao_on.png` / `docs/round26_ao_off.png` — the sphere/torus pair, AO on and off. The
  sphere is the control: 0 of 76,800 words change. The torus hole darkens; at 1920x1080 the two frames
  differ in 93,781 pixels and not one of them gets brighter.
- `docs/round26_shadow.png` — the camera35 product on its own footprint.
- `docs/round26_studio_still.png` — the reference scene, same camera and geometry, over the gradient
  and grid.

Render any of them with:

```
MK_SPEC=examples/look/ao_pair_spec.json MK_STILL=/downloads/ao_pair.png \
  PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st scripts/look_still.st
```

## Known limitations, stated rather than hidden

- The AO is per vertex and interpolated, so a crease narrower than the mesh's vertex spacing is only
  partly dark. The grid is 24 cells over the longest side, so a feature smaller than one cell can be
  missed entirely.
- The band and the specular are evaluated per vertex (Gouraud). On a coarse mesh their edges step at
  the vertex level; that is visible in the stills as a fine sawtooth along the reflection band.
- AO does not apply to the textured per-pixel path's texture lookup, only to the light the texture is
  multiplied by.
