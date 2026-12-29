# examples/round34 - the rig gauntlet

Seven depth scenes and one painter scene, authored from scratch in round 34, on geometry the engine did
not have before: `MK3DKit class>>rig`, a sensor pod on a back plate built from the engine's own
primitives (rounded box, lathe, torus, sphere, sphere cap, disc, cylinder). 119,828 triangles in 15
parts for scenes 1-6, 120,032 in 18 for scene 7. Nothing here is a copy, a rename or a parameter tweak
of `examples/look` or `examples/camera`.

The scenes exist to cover the cases the shipped scenes did not, so they are chosen for what they
provoke, not for what they look like. Each one, and what it is for:

| # | scene | what it is for |
|---|---|---|
| 1 | orbit, heavy | the triangle load: 119,828 triangles, one sample, camera yaw 0.35 to 2.45 rad over 4 s. The heaviest scene in the repo (the trellis mesh is 68,010). |
| 2 | orbit, heavy, `aa: 2` | the same geometry and the same move at two samples, which is the reference path by refusal: the scene the filters are compared on. |
| 3 | dolly in | a camera that changes distance (1250 to 470) and not angle, so the object grows in frame and the cost grows with it; `band: pixel` puts the studio band on the per-pixel route. |
| 4 | rotated parts | two rings and the gauge turned out of their axes, classic shading, no AO: the refusal the native path makes for any rotated part. |
| 5 | textured gauge | one part with texture coordinates and a 256 px base colour map in six mip levels (`tex/gauge_bc_0..5.png`): the refusal the native path makes for a textured part. |
| 6 | translucent parts | the front element at alpha 0.32 and the baffle at 0.5: a depth-path case, not a native one, because the depth paths drop a translucent part instead of blending it. |
| 7 | culled parts | three parts added through `extras`: one entirely outside the viewport, one crossing the right edge, and a disc facing away from the camera. The scene is 120,032 triangles and the native path draws 57,000 of them. |
| 8 | the same translucency on the painter path | the control for scene 6: the painter path blends the front element the depth paths drop. |

Every scene is `renderer: depth` except 8. Cameras, colours, roughness and the two path keys are in
`rig_gauntlet_spec.json`; the numbers each scene produced are in `docs/ROUND34_NEW_SCENES.md`.

`scripts/validate_spec.sh` checks the file like any other spec. Rendering it whole:

    MK_SPEC=examples/round34/rig_gauntlet_spec.json scripts/fresh.sh scripts/load_repo.st scripts/validate_spec.st
    scripts/spec_render.py examples/round34/rig_gauntlet_spec.json --mode full

The gauge texture is generated, not photographed: a dial face with ticks, an arc, a needle and a fine
checker patch, downsampled to the six levels the depth path samples from.
