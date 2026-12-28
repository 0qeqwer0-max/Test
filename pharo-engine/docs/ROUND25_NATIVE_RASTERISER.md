# Round 25: the native depth path, byte for byte

Round 24 shipped a C++ triangle fill that nothing called, and left two decisions open
(`docs/ROUND24_MANIFEST.md` section 6): where the projection lives, and what parity covers. This
round answers both, and the answer is a native path whose output is **identical to
`MK3DRasterizer` word for word on the shipping scenes**, not close to it.

## What shipped

- `native/mkrnative.cpp` — the exact path: `MK3DPart>>worldVertices:explode:`,
  `MK3DCamera>>project:`, `MK3DRenderer>>shadeWord:...`, `MK3DRenderer>>shade:` +
  `MK3DRasterizer>>wordFor:alpha:`, and `MK3DRasterizer>>fillRows:` with the depth buffer, the
  two-sided winding swap, the bbox clamp and the grain branch. Every value is a C `double`, every
  expression keeps the image's association order, and the build uses `-ffp-contract=off`.
- `MKRasterLib` grows the round 25 entry points (`mkr2_abi`, `mkr2_open`, `mkr2_frame`,
  `mkr2_close`, `mkr2_project`) and a second ABI check, so a moved struct field is a load error
  naming the field instead of a frame of noise.
- `MK3DNativeRasterizer` (MK-Pipeline) — builds the scene record, drives the library, and blits the
  result the same way `MK3DRasterizer>>blitOn:` does.
- `MK3DNativeTest` (9 tests) — the parity harness: it renders the same scene both ways and counts
  differing words. Suite: **233 tests, 0 failures, 0 errors** on a stock Pharo 12 image with
  `native/libmkraster.so` built (224 without it, the 9 new ones skip).

## Decision 1: where the projection lives

**In C++, except two tables of numbers that come from the image.**

The per-vertex work is all native: rotation, translation, projection, the lighting per vertex, the
per-pixel fill. What crosses from the image is:

- the twelve doubles of `MK3DCamera>>prepareFor:height:` (eye, right, up, forward, focal, cx, cy),
- the cosine and sine of each part's rotation (six doubles per part),
- one record per part, pointing at mesh buffers uploaded once per mesh.

That split is not a convenience, it is a measurement. The VM's `cos` and this machine's libm `cos`
differ by one ulp on some arguments:

```
cos(0.7)   Pharo 0.7648421872844884   glibc 0.7648421872844885   (1 ulp)
cos(1.11015625)  the yaw the reference scene hits at t = 2.5 s: same story
```

One ulp in the camera basis moves every projected vertex, and the first version of this round —
which computed the basis in C — differed from the pure path in 28,807 of 2,073,600 words (1.4 %),
all of them by exactly one step in one channel. Passing the basis in took that to zero. The
trigonometric functions stay in the image; the arithmetic that uses them does not.

**What marshalling actually costs** (measured, not estimated — the round 24 note guessed 50-100 ms
per frame for handing over 30k projected points):

| what | best of 5, 1920x1080, 26,987 triangles |
| --- | --- |
| build the scene record (camera, light, 4 parts, pointers) | **0 ms** (under the 1 ms clock) |
| the whole FFI call: 21,347 world vertices, 26,987 triangles projected and filled | **11 ms** |
| `Bitmap copyFromByteArray:` the frame into a Form | 16 ms |
| `blitOn:` — Form, Athens paint, draw | 103 ms |

The 50-100 ms estimate was wrong by an order of magnitude: the image hands over a few kilobytes of
scene description, not 30k points, because the projection moved into C++. The per-frame record is
under a millisecond.

## Decision 2: what parity covers

Byte-identical, tested (`MK3DNativeTest`):

| scene | words compared | differing |
| --- | --- | --- |
| unrotated box, Gouraud from the mesh normals, 320x200 | 64,000 | 0 |
| three boxes, quads fanned, overlapping depth, one behind the camera | 120,000 | 0 |
| cylinder with grain `{0.10. 2.5. 2.5}`, 320x240 | 76,800 | 0 |
| translucent part (alpha 0.5): both paths draw nothing | — | 0 |
| **`camera_param_spec` scene 3, 26,987 triangles, 1920x1080, aa 1** | **2,073,600** | **0** |
| `camera_param_spec` scene 4, 23 parts, grain on, 1920x1080, aa 1 | 2,073,600 | 0 |

`project:` is also checked on its own: 200 vertices around a sphere, screen point, `lastDepth` and
the behind-the-camera answer, all identical.

Refused, with the reason the caller sees (`MK3DNativeRasterizer>>canRender:`):

- **textures** (mip levels, bilinear, trilinear, metal/roughness) — not ported;
- **phong and the environment term** — not ported (they only apply with a texture);
- **`samples > 1`** — `aa: 2` renders at twice the size and filters down with the image's own
  `WarpBlt`; the native path does not reproduce that filter, so it refuses rather than differ;
- **a rotated part** — `MK3DRenderer>>shade:` caches one colour per (part, 1/48 of brightness,
  1/12 of specular, 1/20 of alpha) bucket, so the colour a face gets depends on which face reached
  that bucket first. The flat path is ported in `mkrnative.cpp` but unreachable until that cache is
  ported too. Every scene in the repo has zero rotation, so nothing in the product hits this.

## Before and after, five runs each

Reference mesh (Poly Haven Camera_01, 26,987 triangles), 1920x1080, `aa: 1`, t = 2.5 s:

| | runs (ms) | best |
| --- | --- | --- |
| `MK3DRasterizer` (pure Pharo) | 598, 402, 397, 394, 397 | **394 ms** |
| `MK3DNativeRasterizer` | 278, 118, 183, 114, 187 | **114 ms** |

Both numbers include everything the frame costs: the native one includes building the scene record,
the FFI call, the byte copy into a Form and the Athens blit.

- whole frame: **394 → 114 ms (3.5x)**
- the fill alone: 394 − 103 (the blit, which both paths pay) = 291 ms → 11 ms = **26x**
- drawn pixels and filled triangles are identical (281,371 and 13,105) on both paths.

Parametric teardown (kit camera35, 5,036 triangles, grain on), same canvas:

| | runs (ms) | best |
| --- | --- | --- |
| `MK3DRasterizer` | 289, 269, 196, 258, 266 | **196 ms** |
| `MK3DNativeRasterizer` | 180, 172, 177, 175, 174 | **172 ms** |

Only 1.14x, and that is the honest shape of it: on a small scene the fill is no longer the cost, the
Athens blit is. The win scales with triangle count, and it disappears on scenes small enough that
103 ms of blit swamps a 5 ms fill. The runs are noisy (the VM's own GC shows up as ±70 ms on the
big scene); the tables above are the raw runs, best of five.

## What is left

The blit is now the bottleneck: 103 ms of every 1080p frame, in both paths. It builds a Form from
the pixels, hands it to Athens as a paint and draws it as one shape. The next win is to skip it —
`mkr2_frame` already writes premultiplied BGRA on request, so the library could write the drawn
pixels straight into the canvas surface (`nc surface getDataPtr`), which is one pass instead of
three. That was not attempted this round: writing behind Cairo's back during an active draw is the
kind of change that needs its own parity evidence, and the frame is already byte-identical without
it.

Also still open: textures and the quality keys (phong, env, trilinear) for the `camera_assembly`
scenes, `aa: 2`, and the shade cache that would let a rotated part through.

## Where it is wired

Nothing in the product calls it yet. `MK3DSceneTemplate>>rasterizer` still answers
`MK3DRasterizer`; switching the default is a product decision for a later round, and the scenes
that would benefit least (small triangle counts) are exactly the ones where the blit dominates.
