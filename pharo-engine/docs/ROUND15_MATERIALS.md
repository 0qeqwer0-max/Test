# Round 15: material tools, aimed at the Flow-enhanced look

Target: the user's Flow-enhanced image of the round 14 kit camera (leatherette, brushed metal, coated lens,
knurled wheels, stitched strap, soft studio light, white backdrop). It is a look target only.

## New, general tools
- `MK3DPart>>grain: {amount. cellsU. cellsV}` per-pixel grain in the depth rasteriser. The coordinates are the
  part's local position projected along the dominant axis of each face normal, so the pattern stays fixed on
  the surface while the camera moves. Equal cell counts give leatherette; a low u and a high v give brushed streaks.
  Cost: one hash and three multiplies per pixel on grained parts only.
- `MK3DKit class>>addScrews:` screw heads from the lathe primitive; `addMaterials:` assigns grain by part.
- Open, recessed lens barrel (the profile ends in a recess) with dark blue glass behind it, so the glass is visible.
- Scene keys: `light` (dark heading/caption/leader ink and a lighter floor shadow), `glow` (false removes the blue
  halo), with the existing `bgTop`/`bgBottom` for the white backdrop.
- Backdrop band seams fixed (bands overlap).

## Honest gap to the Flow image
Flow adds things this engine does not have: real reflections and specular on glass and metal, texture maps with
true leather pores, stitching, hinges, depth of field and soft contact shadows. We have vertex lighting with one
specular term, hash grain, a flat floor ellipse. Stitching and hinges are NOT built yet. Expect the video to read as
a clean render of a simple camera, clearly behind the Flow still.
