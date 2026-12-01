Self-contained assembly recipes. GLBs are Meshy AI outputs, CC BY 4.0 (see NOTICE).
The lean code-only zip does NOT ship the .glb files; drop them back into this
directory (bm.glb, pcb.glb, bat.glb, sh.glb, sp.glb, ls.glb, mp.glb) before
running a recipe.

Run from the repo root:
  python3 scripts/assemble.py examples/camera/assembly/assemble_exploded.json examples/camera/assembly/exploded
This writes exploded.obj, textures and exploded_scene.json (not shipped).
examples/camera/camera_assembly_spec.json renders the exploded still plus a
credits scene (spec_render.py ... --cold).

Recipes:
- assemble_closeup.json        closeup still of the body with labels
- assemble_exploded.json       exploded still + credits scene
- assemble_rear_open.json      rear-open view, shell-copy liner floor (shows the
                               speckle/ghost-arc defects the liner causes)
- assemble_rear_clean.json     rear-open view, liner removed, cavity built from
                               `panels` only (floor, ceiling, side walls, back
                               wall, lens tube `shape: cyl`), inset seam bezel
                               around the door opening, steel film rails.
                               Dial and opening-edge faces are subdivided before
                               labelling for crisp edges.
- assemble_front_exploded.json front three-quarter exploded view, same parts and
                               guide lines; cavity panels are clamped to z=-0.15
                               so they cannot poke through the recessed front
                               plate (leather at z=-0.06, viewfinder window at
                               z=-0.12). Use the rear recipe for rear views: the
                               deep clamp shows the floor-to-back-wall
                               transition in the rear view.
