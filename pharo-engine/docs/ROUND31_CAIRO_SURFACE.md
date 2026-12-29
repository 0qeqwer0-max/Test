# Round 31: the frame handed to cairo as a surface, and supersampling as an option

Round 30 measured the 960x540 route and refused to port Athens' filter to C++. This round takes the
cheap intermediate it recommended - the frame buffer wrapped as a cairo surface, so the copy and the
Form go away and cairo keeps doing the 0.5 scale - and proves it is the same picture. It also gives
the native path a supersampling option that a scene has to ask for by name, and measures it against
the reference path's `aa: 2` rather than claiming it is better.

## 1. What the composite did, and what it does now

`MK3DNativeRasterizer>>blitOn:` did four things per frame at 960x540:

1. `bitmap copyFromByteArray: out` - an 8 MB copy of the 1920x1080 frame into a `Bitmap`;
2. `Form extent: 1920@1080 depth: 32 bits: bitmap`;
3. `f asAthensPaintOn: c` → `AthensCairoSurface>>createFormPaint:` → `fromForm:`, which allocates a
   second 8 MB cairo surface, walks all 2,073,600 pixels in Smalltalk to premultiply them, and copies
   them in - then builds the Athens paint over that surface;
4. `drawShape: (0@0 corner: 1920@1080)` through the canvas' 0.5 transform.

Step 4 is the part worth keeping. Steps 1-3 are now one call:

- `MKCairoLib>>imageSurfaceFor:w:h:pitch:format:` - `cairo_image_surface_create_for_data` over the
  frame buffer's own bytes, no copy;
- `initialize` and `markDirty` on the resulting `AthensCairoSurface`;
- `asAthensPaintOn: c` and the same `drawShape:`, so the paint object, the pattern matrix and the
  transform are the ones step 4 had.

**One thing had to change with it.** The composite buffer was written in the reference path's byte
order, `A, R, G, B` per pixel, because that is what a depth 32 `Form` wants. A cairo `ARGB32` image
surface reads `B, G, R, A`. Wrapping the buffer without saying so is a channel rotation: measured on
`look/ao_pair` s1 at 960x540, **559,698 of 2,073,600 bytes wrong, max channel step 205**. So
`prepareTarget:` sets `outBgra` on the composite route as well - the order the direct write already
puts into the canvas surface, and `MK3DDirectTest` holds the direct write to the composite's bytes at
1:1. With that one flag the two orders are the same order and the wrap is exact.

Two smaller findings, both worth recording:

- Athens' own `AthensCairoSurface class>>primImageFromData:width:height:pitch:` cannot be called: it
  passes a bare `0` for the format and this image's FFI refuses an untyped literal in an `ffiCall`
  (`FFIUnsupportedUntypedLiteral`). The binding lives in `MKCairoLib` with variables instead.
- The parity tests read `(nat instVarNamed: 'bitmap')`. The Bitmap is gone, so
  `MK3DNativeRasterizer>>frameWords` rebuilds the word a depth 32 `Form` would hold from the buffer.
  It is a harness accessor; the canvas is what `blitOn:` hands cairo.

## 2. It is the same picture: 450 frames at 960x540

`MKSpecRenderJob`, `memo 0`, fps 20, `MK_NATIVE_DIR` set, the six scenes round 30 used, before (round
30, `7afebbb`) and after, frame sha256 from each job's own manifest:

| scene | frames | before ms/frame | after ms/frame | speedup |
| --- | --- | --- | --- | --- |
| `look/ao_pair` s1 | 50 | 123.4 | **18.0** | 6.9x |
| `look/ao_pair_noao` s1 | 50 | 119.6 | **16.7** | 7.2x |
| `camera/camera_param` s4 | 100 | 124.5 | **12.9** | 9.7x |
| `camera/camera_light` s4 | 100 | 119.8 | **11.2** | 10.7x |
| `camera/camera_trellis` s4 | 100 | 153.6 | **37.7** | 4.1x |
| `look/studio_still` s1 (pure, `aa: 2`) | 50 | 704.7 | 669.4 | unchanged code |
| **total, 450 frames** | | **87.2 s** | **41.4 s** | |
| **total without the pure scene, 400 frames** | | **51.9 s** | **7.9 s** | **6.6x** |

**450 frames, 0 differing frame digests, every one of the six manifest chains equal.** The
`studio_still` column is the reference path both times and is untouched; its 5% is run-to-run noise on
a 1 vCPU box.

The same six scenes at 1920x1080, before and after: **450 frames, 0 differing frame digests, every
chain equal**, and the millisecond column there does not move (ao_pair 18.6 / 18.6, ao_pair_noao 16.5
/ 17.3, camera_param 15.3 / 17.4, camera_light 10.8 / 11.5, camera_trellis 35.3 / 34.8, studio_still
658.6 / 658.5). That is the expected answer: at 1080p the transform is the identity and the frame goes
straight into the canvas surface, so the code this round replaced never ran there. **900 frames across
both canvas sizes, 0 differing.**

Suite: **286 tests, 0 failures, 0 errors**.

## 3. Supersampling, as an option a scene asks for by name

The native path refuses any sample count but 1, so every `aa: 2` scene falls back to the reference
path. Round 31 adds `MK3DNativeRasterizer>>supersample:` and the scene key `nativeSupersample`:

- **off by default.** No existing scene carries the key, so `factor` is 1 and the frame is the frame
  it was: the 450-frame proof above is with the option absent.
- `MK3DRasterPath>>supersample:` ignores the request on any path that cannot honour it, rather than
  pretending to.
- With a factor of N the frame is drawn at N times the canvas size (`w`, `h` scale), the record still
  carries `samples = 1` - the library's refusal is untouched - and `mkr2_resolve`, a new entry point,
  box-filters every N x N block down to the canvas size in one pass with rounding at half. That image
  is what `blitOn:` hands the canvas.
- A scene with `aa: 2` and no `nativeSupersample` is refused exactly as before; the refusal string now
  says which key asks for it.

Render at N times and box-filter down was chosen over N x N samples inside the fill because it is the
shape the reference path already has (draw at 2x, scale down), so the comparison below isolates the
filter and the cost, not the geometry.

## 4. Numbers against pure `aa: 2`, same scenes

1920x1080, `MK_FPS=5` through `MKSpecRenderJob` for the milliseconds, one `MK_MODE=sheet` frame at
`u = 0.75` for the pixels, same tree, only the spec key differs:

| scene | pure `aa: 2` ms/frame | native `nativeSupersample: 2` ms/frame | speedup | differing pixels | mean abs diff | max channel step |
| --- | --- | --- | --- | --- | --- | --- |
| `camera/camera_param` s2 | 1064.1 | **108.9** | 9.8x | 124,527 of 2,073,600 (6.005%) | 0.0572 | 65 |
| `camera/camera_light` s2 | 1040.7 | **107.2** | 9.7x | 124,527 (6.005%) | 0.0572 | 65 |
| `look/studio_still` s1 | 692.7 | **82.5** | 8.4x | 86,215 (4.158%) | 0.0502 | 65 |

Mean absolute difference is in channel units out of 255, over all three colour channels of every
pixel. `camera_param` and `camera_light` scene 2 are the same geometry, which is why their counts are
identical to the pixel.

What the numbers say: the two frames are the same picture to within a rounding step on 94-96% of the
pixels, and they differ where an edge falls between two sample positions - a max step of 65 on the
pixel that moved, which is a real edge, not noise. The native option is 8-10x faster than the
reference `aa: 2` and it is the only one of the two that runs in the C++ fill.

## 5. What this round does not claim

- It does not claim the native supersampled frame is *better* than the reference `aa: 2`. They differ
  on 4-6% of pixels; which of the two is right is a look decision, and the reference path's own
  downscale is `WarpBlt`, not a box filter.
- It does not change any default. `nativeSupersample` is absent from every shipped spec, and the 450
  frames above are the proof that nothing moved.
- The 960x540 route still rasterises at 1920x1080 and scales down. Rendering at the canvas size
  remains the honest fix and remains a look change, which is the owner's call (round 30, section 4).

## 6. The round 30 correction folded in here

The round 30 note and CHANGELOG recorded its pixel proof as 150 frames (the two scenes its item 2
touched). The full proof was **900 frames** - the six scenes at both canvas sizes through
`MKSpecRenderJob`, before and after, 0 differing frame digests, every manifest chain equal. Both files
say 900 now. The correction is made in round 31 because round 30 was already pushed and its note is a
single record, not a running document.
