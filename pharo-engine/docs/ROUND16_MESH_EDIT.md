# Round 16: editing an image-to-3D mesh (TRELLIS.2) inside the engine

Input: `camera_trellis2.glb` (user supplied): one primitive, one material, 297,802 triangles, 241,132 vertices,
2048x2048 base colour and metal/rough textures (webp). Not committed to the repo (12.9 MB); the recipes below
rebuild the OBJs from it.

## Tools (all general, numpy/scipy/Pillow only, no network)
- `scripts/glb_load.py` reads positions, UVs, indices and the base colour texture from a GLB.
- `scripts/mesh_edit.py` `Mesh`: weld (median colour at seams), connected components (0 = largest), select by
  component / largest-k / plane / box / label / not / all / any, remove, label (split into named parts),
  tint, move (splits shared vertices), rotate, vertex-cluster decimation (colour = per-cell median), OBJ export with
  `v x y z r g b` and one `g` group per part. A recipe is a JSON list of steps, see the file header.
- Engine: `MKObjLoader` reads the colour columns, `MK3DMesh>>colors`, the rasteriser lights every vertex once per part
  per frame (it used to light each face corner), and lights baked colours instead of the part colour.
- Recipes: `examples/camera/trellis_recipe_{whole,split,recolor}.json`; spec `camera_trellis_spec.json`.

## What the mesh is
After welding positions: 146k vertices, 41 connected components. Component 0 is the body (183,654 tris), component 1
the strap ribbon (105,804 tris, a 1 m long stretched band), the other 39 are fragments (about 8k tris, dropped).
So the strap is removed by component, not by hand coordinates.

## What works
- Strap removal, fragment cleanup, orientation fix, plane/box splitting into parts, per-part tint and move,
  exploded view of the parts.
- Colour: the texture is sampled per vertex, so texture detail is lost beyond the vertex density.

## What does not
- The body is one fused thin-walled shell. Parts cut by a plane have open edges; there are no real internals, so a
  teardown of sensor/board/battery is impossible from this mesh (use the round 14 kit for that).
- Clustering decimation rounds off edges and opens holes in thin walls below about 50k triangles.
- No texture sampling per pixel yet (UVs are not carried into the renderer), so the PBR textures are not used; no
  metal/roughness at all.
- The lens is a recessed dark circle in the mesh, not a lens: nothing there to separate.
