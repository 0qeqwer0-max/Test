# Round 28: one rasteriser protocol, and the scene asks instead of naming a class

Round 25 shipped a second implementation of the depth path and left it unwired: `MK3DSceneTemplate`
still answered `MK3DRasterizer` in code, so the native path existed and no scene used it. Round 25's
changelog says so, and the reason it was left is the interesting part: the two paths did not answer
the same messages, so wiring the second one meant either a special case per path in the template or a
protocol. This round writes the protocol.

## What shipped

- **`MK3DRasterPath`** (MK-Pipeline, abstract): the superclass both depth paths now inherit, and the
  one place the protocol is written down. Shared state (renderer, width, height, samples, drawn,
  triangles), the constructor `renderer:width:height:samples:`, and the protocol:
  `render:explode:on:`, `canRender:`, `refusalFor:`, `quality:`, `directWrite:`, `pathName`,
  `available`, and the accessors. `refusalFor:` answers `nil` or `{part or nil. reason}`;
  `canRender:` is the reason alone, so the existing tests and callers keep the string they had.
- **`MK3DPathSelection`** (MK-Pipeline): the choice and its report. It walks the paths in the order it
  was given, takes the first that accepts, and keeps `pathName`, `fallback`, `part`, `reason`,
  `refusals` and a one line `report`. A refusal is the next path's turn; in strict mode the first
  refusal is raised instead.
- **`MK3DSceneTemplate`** no longer names a path. `pathClasses` states the order (native first, the
  reference last), `pathClass` is an explicit override (scene key `path`: `"native"`, `"pure"`,
  `"auto"`), `strictPath` (scene key `strictPath`) raises instead of falling back, and `pathReport`
  answers what the last frame did and why. The selection is made once per scene, because rotation,
  textures, the quality keys and the sample count do not change between frames, and a fresh path every
  frame would throw away the native path's uploaded meshes.
- **`MK3DNativeRasterizer`** answers `quality:` and refuses what it cannot evaluate (trilinear, phong,
  env), instead of a `doesNotUnderstand`. Its `canRender:` moved to `refusalFor:`; the reason strings
  are unchanged.
- **`MK3DRasterizer`** is the reference path: it refuses nothing, which is why it is last.
- Scene schema: `path` and `strictPath` added to the `scene3D` optional keys.
- `MK3DPathTest` (13 tests).

## Why a superclass and not just a protocol by convention

A documented protocol would have been enough to make the template ask, but the two classes shared
seven ivars and four accessors already, and the refusal logic is the same shape in both. A superclass
puts the constructor and the accessors in one place, makes "this is not a path" a load time fact
(`includesBehavior: MK3DRasterPath`) rather than a convention, and gives a third path somewhere
obvious to start. The alternative - a protocol only - would have left `setRenderer:width:height:samples:`
written twice, which is the kind of duplication this round exists to stop at the boundary.

## The direct write is off in the template, on purpose

`MK3DNativeRasterizer` defaults to writing the drawn pixels straight into the canvas surface's memory
(round 27). The template asks for the composite instead (`directWrite: false`), because it paints a
1920x1080 frame into a canvas that may be scaled down: `MKSpecRenderJob` renders at 960x540 by default
and applies a scale transform. A direct write lands at the surface origin and ignores that transform,
so at any scale but 1:1 it would write the wrong pixels, and at 960x540 it would write past the end of
the surface. The composite goes through the canvas transform exactly as the reference path's blit
does. It costs real time (below), and turning it back on needs an identity-transform check, which is
the next step, not this one.

## Zero pixel change, measured

Every frame the engine produced before comes out byte identical after. The frames were compared as raw
BGRA canvas bytes, sha256, before and after the change, on this machine, with the native library built:

| set | frames | differing |
| --- | --- | --- |
| the 3D scenes of `examples/look`, `examples/mesh_edit` and `examples/camera`, 1920x1080, 3 sample points each (u 0.05, 0.5, 0.95) | 108 | 0 |
| the same scenes at 960x540 (the render job's default size, so the canvas transform is not identity) | 66 | 0 |
| the headphone at the clip camera, native, 1 sample | 1 | 0 |
| the headphone at the clip camera, reference, 1 sample | 1 | 0 |
| the headphone at the clip camera, reference, 2 samples | 1 | 0 |

`examples/camera/camera_assembly_spec.json` scene 1 could not be rendered on this box (its OBJ is not
in the repo), so it is not in the comparison.

The classic and pre-AO goldens are the digests already pinned in `MK3DNativeTest`
(`testClassicShadingReproducesThePreRound26Frame`, `testAoOffReproducesTheStudioFrameBeforeAo`); both
still pass.

## Which path each scene took

From `pathReport`, printed per scene by the digest harness:

| scene | aa | path |
| --- | --- | --- |
| `look/ao_pair_spec` s1 | 1 | native |
| `look/ao_pair_noao_spec` s1 | 1 | native |
| `look/shadow_spec` s1 | 2 | pure (native refused: samples 2) |
| `look/studio_still_spec` s1 | 2 | pure (native refused: samples 2) |
| `mesh_edit/strip_split_plane_spec` s1 | 1 | native |
| `camera/camera_param_spec` s2, s3 | 2 | pure (samples 2) |
| `camera/camera_param_spec` s4 | 1 | native |
| `camera/camera_light_spec` s2, s3 | 2 | pure (samples 2) |
| `camera/camera_light_spec` s4 | 1 | native |
| `camera/camera_trellis_spec` s2, s3, s4, s5 | 1 | native |
| `camera/camera_real_spec` s2, s4, s7 | 2 | pure (samples 2) |
| `camera/camera_real_spec` s3, s6 | 1 | native |
| `camera/camera_real_spec` s5 | - | painter path, no selection |
| `camera/camera_spec` s2-s5 | - | painter path, no selection |

Two refusals are the interesting ones, and both name what caused them:

- the sample count, which is the common case: every `aa: 2` scene in the repo still draws through the
  reference path, and it keeps the sample count it asked for;
- a rotated part. The procedural camera model carries three (`dialLeft`, `dialRight`, ...), so a scene
  built on it at `aa: 1` falls back and the report says `native refused part dialLeft: part dialLeft
  is rotated: ... - drew with pure`.

## What it costs, and what it now saves

One scene, 68,010 triangles, 1920x1080, `examples/camera/camera_trellis_spec.json` scene 2, five
frames each, through the template:

| path | ms per frame |
| --- | --- |
| reference (`MK3DRasterizer`) | 446 |
| automatic choice (native, composite through the canvas) | 183 |
| native, direct write into the surface (1:1 canvas only) | 9 |

So the protocol change alone is 2.4x on the scenes it reaches, and the composite is now the cost: the
direct write would take the same frame to 9 ms, which is where the next round should look.

## Tests

`MK3DPathTest` (13): both paths answer one protocol and are built the same way; the reference refuses
nothing and each path names itself; native chosen when it accepts; reference chosen when native
refuses, with the sample count kept; strict raises with the reason; an explicit override wins and is
not a fallback; the scene key sets the override; the report names the part that caused the fallback
and that part is really rotated; the three quality keys refuse instead of crashing; a scene with a
quality key falls back; the chosen path draws the same canvas bytes as the reference; a fallback draws
what the reference drew before; the selection is made once per scene and a new override is honoured.

Suite: **274 tests, 0 failures, 0 errors** on a stock Pharo 12 image with `native/libmkraster.so`
built (261 before this round; the 13 new ones skip without the library).
