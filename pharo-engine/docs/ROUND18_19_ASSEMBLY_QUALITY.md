# Rounds 18 and 19: assembly and per-pixel quality

Only things that were run are described as working.

## Assembly (`scripts/assemble.py`)
A recipe JSON names a host body GLB and a list of parts GLBs. Verified: fit boxes inside the body, `anchor`, `beside`, `grow`, explode vectors per part, per-label procedural materials (leather, steel, brass, glass, flat), an inside-out liner so removed faces show a cavity wall, `steps_after` removal of faces (bottom plate, back door, lens glass), and `guides: true` (bars from socket to exploded position, scene scale adjusted so engine scale is unchanged). Output is an OBJ plus a `*_scene.json` with the parts list.
Examples (self-contained, GLBs included): `examples/camera/assembly/assemble_exploded.json`, `assemble_closeup.json`, see its README.txt. New since the first write-up: host `screws`, `subdivide` op (clean back-door cut), kept lens glass with env reflection for assembled views.

## Selectors (`scripts/mesh_edit.py`)
`facing:[axis,thr]`, `disc:[axis,c1,c2,rmin,rmax]`, `Mesh.bake_palette`. Dark seam strips selected by a thin box gave ragged edges on big triangles; z-level and facing selection gave crisp ones.

## Per-pixel quality (`MK3DRasterizer>>quality:`)
Keys `trilinear`, `phong`, `env` (scene key `quality`). Cost per 1080p frame on 1 CPU, textured 60k body, close camera: base 2039 ms, trilinear 2089, phong 2253, phong+env 2464, all three 2514. Differences on the TRELLIS body are small. Not done: shadow map, ambient occlusion, normal maps.

## Known limits
- Animated `explode` and `camera` keys did not move for real-part OBJ scenes in tests; orbit clips were made as one scene per frame.
- The rear back-door cut has jagged edges and a dark cavity.
- Meshy parts are CC BY 4.0, credited in NOTICE.
