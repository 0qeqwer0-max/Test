# Round 21: MK3DMeshEditor (general mesh edit tools)

Engine-level port of the polish-edit techniques. No model-specific recipes.

Scene3D key `edit`: a list of steps run on the OBJ groups before the model is built.
Steps: subdivide, split_plane (axis, at), label (select, name), remove, tint, move, panel.
Selectors: box, plane, fplane, facing, disc, label, not, all, any (same JSON as scripts/mesh_edit.py).

split_plane clips every triangle that crosses a plane, so a later box/plane selection is exactly straight.
Without it, selectors test triangle centroids and the cut edge is a sawtooth.

Example: examples/mesh_edit/strip_split_plane_spec.json (drop the split_plane step to see the sawtooth).
Measured on Pharo 10, 1920x1080: before = sawtooth about 25 px deep on a 40-row strip; after = straight edge.
Run on Pharo 10 with scripts/compat10.st (Float64Array shim); tests with scripts/run_tests10.st.
