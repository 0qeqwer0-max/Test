# Round 27: the frame straight into the canvas, the band per pixel, and the flat face that never filled

Round 27 shipped without a note file. This one was compiled in round 30 from the three round 27 commits
(`a7dd2ed`, `0541866`, `e5ae9de`) and from what `docs/ROUND28_PATH_SELECTION.md` and
`docs/ROUND29_ONE_RECORD.md` say about it, so the index has an entry for every round. No number here is
new: each is the commit's own measurement.

## The reflection band, evaluated per pixel (`a7dd2ed`)

The studio band is a narrow window on the reflected view direction. Round 26 evaluated it once per vertex
and let Gouraud carry the result, which draws a sawtooth on curvature because the window is thinner than
the vertex spacing. The band is now evaluated per pixel, and the frame record grew the switch that says
which: the band flag at 272, the row stride following at 276.

## The frame written straight into the canvas (`0541866`)

The native path filled a `ByteArray`, copied it into a `Bitmap` and let Athens composite the whole
surface: three passes over 8 MB per 1080p frame. `mkr2_frame` already writes premultiplied BGRA, which is
what cairo keeps, so the drawn pixels go into the canvas surface's own memory: the surface's stride, a
flush before and a mark-dirty after, and the `MKR2_DIRECT` flag meaning "this buffer is a live surface,
do not clear it, write only drawn pixels". `origin:` is what makes a panel of a split screen a frame, and
a canvas with no surface falls back to the blit.

Measured at 1920x1080, one core, min of five, same scene and camera both ways: headphone (9,756
triangles) 178 -> 9 ms, reference (26,987 triangles) 182 -> 14 ms. Byte identical either way: 0 of
307,200 bytes on a 320x240 sphere and grain cylinder, 0 of 307,200 between the pure path and the direct
write, and a panel at (300,40) lands there with nothing outside it touched. Suite 258 tests.

## The flat face that never filled (`e5ae9de`)

`MK3DRasterizer>>raster:explode:` shades an unrotated part per vertex and a rotated part flat, one colour
for the face, because a rotated part's normals are in model space. The flat route handed `fan:` a one
element colour array for an n corner face, and `fan:` walks `2 to: words size - 1`: with one word the
loop never ran, so every face of every rotated part was skipped and a rotated part drew nothing at all in
the pure path. The native path refuses rotated parts, so nothing caught it and the part did not fall back
either; it disappeared from the frame. Broken since round 14, where the depth path arrived with the flat
route. `fanFlat:depth:word:` repeats the face colour per corner, so `fan:` keeps its contract.

Renders of `examples/camera/camera_spec.json` scenes 2-5 change, because the procedural camera model
carries three rotated parts (`dialLeft`, `dialRight`, `shutterButton`): scene 2 gains 144 triangles and
996 covered pixels at 1920x1080 aa 1, and the frame with those three parts left out is byte identical
before and after, so nothing else moved. No golden and no parity scene contains a rotated part.
`MK3DRotatedTest` (3 tests). Suite 261 tests.

## Why it matters to round 30

The direct write is what makes 1920x1080 fast, and it is the route round 30 measured against the 960x540
composite: `docs/ROUND30_SCALED_COMPOSITE.md` has both columns and the rule table for the composite.
