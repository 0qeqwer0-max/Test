# Changelog

## Round 39 - the 2D and gallery layer moved to `extras/`, and the engine builds lean

- **Nothing deleted, one quarter of the source out of the build.** The ten packages the round 38 reachability map named, and the gallery-only visuals, moved out of `BaselineOfMK` into `extras/` in the same repo: `MK-Characters`, `MK-Props`, `MK-Filters`, `MK-Director`, `MK-Audio`, `MK-Script` and `MK-Toolkit-Widgets` whole, `MK-Charts` out of `MK-Tech`, `MK-Layout-Gallery` (3 classes) out of `MK-Layout`, `MK-Visuals-Gallery` (36 classes) out of `MK-Visuals`, plus `gallery/mk_gallery.st` and the 43 tests that cover them. `src/` goes from 267 to 177 class files and from 24,919/22,682 to 18,798/16,961 nonblank/code lines; the baseline from 19 packages to 12. Every moved class is the same Tonel file with a new package tag, and `extras/README.md` gives each one's job and the exact line that brings it back.
- **The keep-set was measured, not read.** Cut experiments on the moved tree, an image built without each package, four checks: `MK-Layout` fails the erd spec with `MKLayoutEngine` and the flow and tsql specs with `MKRankLayout` (13 suite errors), so 9 of its 12 classes stay - `MKPositionsFile` is the one the map could not see; `MK-Tech` fails flow and tsql with `#MKDiagrams`, so `MKDiagrams` and `MKDevVisuals` stay and only `MKCharts` moves; `MK-Visuals` fails all four specs (`MKErdVisual`, `#MKTopicTreeVisual`, `MKFlowVisual`), so the 25 classes the templates and the kept toolkit name stay; `MK-Toolkit-Code` fails the tsql spec with `#MKCodeTour` and does not move at all. Those are the move-backs, and each one names the check that caught it.
- **The gate held: 26/26 reference frames byte-identical, the shipped `MKSpecRenderJob` 5/5 stills identical, the erd, tree, flow and tsql specs 37/37 stills identical** (erd 4, tree 14, flow 6, tsql 13), the engine suite 255 tests 0 failures 0 errors, and - with the extras loaded on top of the lean baseline - the gallery 50/50 stills identical and `MK-Extras-Tests` 43 tests 0 failures 0 errors. 255 + 43 is the 298 the engine had: no test was deleted, 43 moved and 255 stayed.
- `scripts/frame_gate.sh` grows `spec` and `job` modes: `spec` draws the four 2D specs through the new `scripts/spec_gate.st` (every class reached by symbol, so it compiles in an image built without the packages it measures), `job` runs the shipped `MKSpecRenderJob` in sheet mode; both write manifests, so `compare` works on them. `2d` finds the gallery at `extras/gallery/` when `gallery/` is empty, and `MK_GALLERY` overrides both.
- **A defect in the gate itself, found by gating:** `examples/erd/erd_gate_spec.json` writes its layout to `/tmp` and reads it back when it exists, so a second run drew the first run's positions - one still, 1,775 of 518,400 pixels, on stroke edges and the heading. The gate now deletes the spec's own `/tmp` scratch before drawing and prints `GATE-SPEC-SCRATCH` when it does; the 37 stills are then reproducible run to run and identical between the base and the moved tree.
- `extras/` is a peer of `src/`: `src/` holds the moved Tonel packages unchanged in shape, `gallery/` the gallery, `load_extras.st` and `save_extras.st` load `BaselineOfMKExtras` on top of the engine baseline, `build_extras_snapshot.sh` builds `$PHARO_DIR/mk-extras`, `run_extras_tests.st` runs the moved tests. The extras baseline uses package order rather than `requires:` because Metacello's `requires:` can only name a package the same baseline declares. `docs/ROUND39_EXTRAS.md` records the tables, the cut evidence and what the round does not claim.

## Round 35 - the per part fallback, and a frame that does not move

- **The fallback is per part now.** `MK3DMixedRasterizer` sits between the native path and the reference in `MK3DSceneTemplate>>pathClasses`: the parts the native path accepts are drawn by it and the parts it refuses are drawn by the reference path, in scene order, into one frame and one depth buffer - the reference path's own `WordArray` of ARGB words and `Float64Array` of 1/z doubles. `mkr2_frame_into` is the new entry point that fills caller owned memory with a run of parts and clears nothing; `MKR2_VERSION` is 6, so a library built before it is refused at load. `MK3DRasterizer>>render:explode:on:` is now `beginFrame` / `raster:explode:` / `blitOn:` / `endFrame`.
- **The frame does not move: 24 of 24 frame pairs byte identical, 0 differing pixels, max channel step 0, MAD 0** - round 34 scenes 4 and 5, six frames each, at 1920x1080 and at 960x540. The mixed frame's drawn pixel count equals the pure frame's exactly.
- **Milliseconds per frame (median of frames 2..6, 1 vCPU):** scene 4 (three rotated parts) 821 pure against **390 mixed** at 1920x1080, 773 against **382** at 960x540; scene 5 (textured part) 752 against **232**, 722 against **235**. The refusal that cost 21x in round 34 now costs 2.1x, and the remainder is the reference path's pixels for the refused parts themselves.
- **What each path drew, scene 4:** native 12 parts, 36,160 triangles, 360,166 pixels; reference ringB, ringC, gauge, 20,732 triangles, 1,620 pixels - 0.08% of the frame was costing the whole scene 431 ms a frame. Scene 5: native 14 parts, 56,932 triangles; reference the gauge, 128 triangles at u <= 0.5 and 0 after, **0 pixels at every angle swept**: the textured part is inside the housing and never visible, so round 34 refused that scene on a part that does not appear in it.
- **Refused on purpose:** a refusal that names no part (`aa: 2`, a `quality` key, a library that is not built), a supersampled frame, and a scene where every part is refused all stay on the reference path. A translucent part is dropped by both depth paths, so no split helps it; the painter path is not involved. No direct write on the mixed route: it blits the way pure blits.
- `MK3DMixedTest` (8 tests) pins the choice, the two canvas sizes, the rotated and the visible textured part, the pixel accounting and the depth order. `MK3DPathTest` expects `#mixed` for the procedural camera model now. `docs/ROUND35_MIXED_ROUTE.md` records the tables and the soundness argument. Suite: 297 tests, 0 failures, 0 errors.

## Round 34 - new scenes, authored from scratch, and the whole measurement set re-run on them

- `examples/round34/`: a new kit, `MK3DKit class>>rig` (a sensor pod on a back plate from rounded boxes, a lathe, tori, a sphere, a sphere cap, discs and a cylinder), and eight scenes on it, 119,828 triangles in 15 parts for scenes 1-6 and 120,032 in 18 for scene 7. Nothing in it is a copy, a rename or a parameter tweak of `examples/look` or `examples/camera`. The scenes cover aa 1 and aa 2, rotated parts, a textured part (a 256 px dial in six mip levels under `examples/round34/tex/`), translucent parts, parts culled by the viewport and by facing away, a camera that orbits and one that dollies, and a triangle load 1.8x the heaviest shipped scene.
- **Native against pure at one sample, on the new scenes: 48 frames (4 scenes x 2 canvas sizes x 6), 0 differing pixels, every frame byte identical**, including the per-pixel band scene and the scene with parts culled by the viewport.
- **Path per scene:** 5 of 8 reach the native path; scene 2 is refused for its sample count, scene 4 for one rotated ring, scene 5 for the textured gauge, and scene 8 is a painter scene with no path selection. The refusals are the round 28 reasons unchanged.
- **Milliseconds per frame (median of frames 2..6, 1 vCPU):** 1920x1080 native 26 / pure 580 on the orbit scene, 54 / 1111 on the dolly, 23 / 556 on the translucent scene, 23 / 625 on the culled one; 960x540 native 29 / pure 541, 82 / 1071, 22 / 556, 27 / 584. The refused scenes run pure only: 1233 ms (aa 2), 566 ms (rotated), 573 ms (textured). The painter scene is 1926 ms per frame.
- **The two filters at two samples on the heavy scene, 12 frames at 1920x1080:** differing pixels 2.89-7.65% (mean 5.77%), MAD 0.0295-0.0653 channel units, max channel step 65, lag-1 autocorrelation 0.767, largest frame jump 26.1% of the mean, **sign-flip rate 0.000** over 631,920 channel pairs. Cost 74 ms supersampled native against 1204 ms reference `aa: 2`, 16.3x.
- **Two things the new scenes exposed:** a translucent part is dropped by both depth paths, not blended (7,903 pixels differ at alpha 0.32 against alpha 1.0, max step 197, 960 faces skipped), and 960x540 is not cheaper than 1920x1080 on either path (pure 541 against 580 ms, native 29 against 26 ms) because both rasterise at 1920x1080.
- `MKSpecValidator` knows the scene keys the engine already reads - `band`, `nativeSupersample`, `grid`, `gridStep`, `gridAlpha`, `floor`, `ao`, `shading` - instead of warning about them. `MK3DRigTest` (2 tests) pins the kit's part and triangle counts and the shape of the eight scenes, so a change to either invalidates the note loudly.
- `docs/ROUND34_NEW_SCENES.md` records the tables, the per-frame filter series, what the new scenes show that the old ones did not, and what the round does not claim. Suite: 289 tests, 0 failures, 0 errors.

## Round 33: the record audited against the tree
- No code, no default, no behaviour. `docs/ROUND33_RECORD_AUDIT.md` checks the record rounds 25 to 32 left behind against the tree: the eight notes and the index, every commit hash a note names, every test count re-run at its own commit, three millisecond figures re-measured, and every file, class, selector, scene key, offset and ABI number a note claims.
- Result: eight notes present, indexed and linked; every hash resolves; every claimed test count matches the suite at its own round (233, 248, 258, 261, 274, 284, 286, 286, 287 at the head, 0 failures, 0 errors); two of three millisecond spot-checks reproduce and round 30's `camera_param` figure does not; every code claim holds except a class name that does not exist.
- Record fixes only: the section 0a heading and this round's row, round 26's two class-level test counts (10 not 12, five not four), the round 27 section that was missing here, and round 32's class name plus a note that its clip is not in the tree.
- Suite at the new head: 287 tests, 0 failures, 0 errors, unchanged, because nothing executable changed.

## Round 32 - the filter in motion, and a project-level default

- `nativeSupersample: 2` measured against reference `aa: 2` in motion at 1920x1080, three scenes (the two round 31 used plus `camera_real` scene 2, a 66 degree camera orbit), 230 frame pairs. Differing pixels 4.23-6.48% of the frame, mean absolute difference 0.049-0.062 of a channel step, max channel step 65, and **sign-flip rate 0.000**: the difference never changes direction between frames. Differing-pixel count lag-1 autocorrelation 0.62 (camera scenes) and 0.89 (orbit), largest frame-to-frame jump 13.7% and 3.9% of the mean. It does not shimmer; it is a stable bias that moves with the geometry.
- The 1920x1080 half of round 30's 900-frame claim re-run at the current head: `MKSpecRenderJob`, `memo 0`, fps 20, the six scenes, base `7afebbb` against head - **450 frames, 0 differing frame digests, all six manifest chains equal**. With round 31's 450 at 960x540, the 900-frame record rests on one head.
- `MKVideoSpec` takes `path` and `aa` at the top of a spec file as the project's defaults; `templateFor:` merges them into every scene that does not name its own, so a project picks a path and a sample count once and a scene still overrides either. No default changed, no supersampling shipped.
- Suite: 287 tests, 0 failures, 0 errors (286 plus `MK3DPathTest>>testAProjectDefaultIsWhatASceneInherits`).

## Round 31: the frame handed to cairo as a surface, and supersampling as an option
- `MK3DNativeRasterizer>>blitOn:` no longer builds a `Bitmap` and a `Form`: the frame buffer is wrapped by `MKCairoLib>>imageSurfaceFor:w:h:pitch:format:` (`cairo_image_surface_create_for_data`, no copy), initialised, marked dirty and painted through the same Athens pattern and the same `drawShape:` the Form's paint used. The 8 MB copy, the Form, the second surface and the 2,073,600-pixel Smalltalk premultiply in `AthensCairoSurface class>>fromForm:` are gone; cairo still does the 0.5 scale.
- The composite buffer is written in cairo's byte order (`outBgra`), the order the direct write already uses, because `ARGB32` reads `B,G,R,A` where a depth 32 `Form` wants `A,R,G,B`. Without that flag the wrap is a channel rotation - measured: 559,698 of 2,073,600 bytes wrong on `look/ao_pair` s1 at 960x540.
- `AthensCairoSurface class>>primImageFromData:width:height:pitch:` cannot be called from this image (it passes a bare `0` for the format and the FFI refuses an untyped literal), so the binding lives in `MKCairoLib`. `MK3DNativeRasterizer>>frameWords` rebuilds the reference path's word from the buffer for the parity tests, which used to read the `bitmap` instance variable.
- 960x540, six scenes, `MKSpecRenderJob`, `memo 0`, fps 20: 87.2 s to 41.4 s for 450 frames (51.9 s to 7.9 s for the 400 native ones, 6.6x), and **450 frames, 0 differing frame digests, every manifest chain equal**.
- Native supersampling as an option: `MK3DNativeRasterizer>>supersample:`, scene key `nativeSupersample`, **off by default and ignored by any path that cannot honour it** (`MK3DRasterPath>>supersample:`). A frame is drawn at N times the canvas size with `samples = 1` in the record and `mkr2_resolve`, a new entry point, box-filters it down in one pass. A scene with `aa: 2` and no `nativeSupersample` is refused exactly as before.
- Measured against pure `aa: 2` at 1920x1080, same scenes: `camera_param` s2 1064.1 to 108.9 ms/frame (9.8x), `camera_light` s2 1040.7 to 107.2 (9.7x), `studio_still` s1 692.7 to 82.5 (8.4x); 6.005% / 6.005% / 4.158% of pixels differ, mean absolute difference 0.0572 / 0.0572 / 0.0502 channel units of 255, max channel step 65. No claim that it is better than the reference path.
- The round 30 note and this file recorded that round's pixel proof as 150 frames; corrected to 900 - the six scenes at both canvas sizes, before and after, 0 differing digests, every chain equal. The correction is folded in here because round 30 was already pushed.
- Suite 286 tests, 0 failures, 0 errors. `docs/ROUND31_CAIRO_SURFACE.md` records both halves, the byte-order finding, the tables and what the round does not claim.

## Round 30: the round 24 record under the one definition, and the composite measured
- `native/mkr2_layout.json` grew a `legacy` section: the magic, the version, the two flag bits, the fields of `MkrCamera`, `MkrMesh` and `MkrStats`, and the order of the eight numbers `mkr_abi` answers. `scripts/gen_abi.py` now generates those three structs, `MKR_MAGIC`/`MKR_VERSION`/`MKR_TWO_SIDED`/`MKR_CAIRO_OUT`, `MKR_ABI_FIELDS` and a `static_assert` per field into `native/mkr2_layout.h`, and `magic1`, `version1`, `cameraSize`, `meshSize`, `statsSize`, every legacy field offset, `abi1` and `abiNames1` into `src/MK-Native/MKRasterLayout.class.st`.
- `native/mkraster.cpp` no longer declares the round 24 record: it includes the generated header and `mkr_abi` fills its list from `MKR_ABI_FIELDS`. `MKRasterLib class>>magic`, `version`, `expectedAbi` and `abiNames` answer the generated values, so the last two hand written copies of a layout are gone and `scripts/build_native.sh` refuses a stale one.
- The wire format is unchanged: magic `0x4D4B5231`, version 1, the same eight numbers `144. 56. 16. 112. 16. 32` in the same order. `MK3DAbiTest` grows two tests that pin them and the legacy offsets; the definition's signature pin moved on purpose because the json changed.
- Zero pixel change, measured through `MKSpecRenderJob`: the six scenes of the note at both canvas sizes, before and after - 900 frames, 0 differing frame digests, every manifest chain equal (corrected in round 31: this line said 150 frames, the two scenes item 2 touched, not the full proof). Suite 286 tests, 0 failures, 0 errors.
- The scaled composite was investigated and not shipped: the rule table (7 candidate rules, wrong channel bytes per rule), the cairo cross check (plain cairo at 0.5 is the floor rule and still differs from the engine in 17,057 of 2,073,600 bytes), and the impulse response through `blitOn:` that shows a 2x2 box with floor rounding. The conclusion is that the fix is to render at the canvas size, which is a look change and the owner's decision, not a refactor.
- `docs/ROUND30_SCALED_COMPOSITE.md` records both halves, the rule table, the impulse, the `MK_NATIVE_DIR` trap that makes a baseline silently measure the reference path, and the numbers at both sizes.

## Round 29: one definition of the mkr2 record, the direct write where it is safe, the pipeline measured
- `native/mkr2_layout.json` is now the only place the record is written: the fields of `Mkr2Frame` and `Mkr2Part` in order with their C types, the magic, the ABI version, the flag bits, and the order of the numbers `mkr2_abi` answers. `scripts/gen_abi.py` generates `native/mkr2_layout.h` (the structs, the flag bits, `MKR2_ABI_FIELDS`, and a `static_assert` per field and per struct size) and `src/MK-Native/MKRasterLayout.class.st` (the offsets as Pharo methods, the ABI list, the definition's signature).
- `native/mkrnative.cpp` includes the generated header instead of declaring the record, and `mkr2_abi` fills its list from `MKR2_ABI_FIELDS`, so the order the image reads and the order the library answers cannot disagree. `MK3DNativeRasterizer`'s byte writers read `MKRasterLayout` offsets instead of literals; `MKRasterLib class>>expectedAbi2` answers `MKRasterLayout abi2`. `scripts/build_native.sh` runs `gen_abi.py --check` first, so a stale generated file fails the build.
- `MK3DAbiTest` (7 tests): the fourteen numbers, the field offsets and the definition's signature are pinned, so a field that moves fails the suite until the version is bumped and the pin edited on purpose; the loaded library's `mkr2_abi` is compared field by field with the layout.
- The wire format is unchanged: magic `0x4D4B5232`, version 5, 280/232 bytes, the same fourteen numbers as round 27.
- `MK3DSceneTemplate` asks for the direct write again (`directWrite: true`), and the decision moved into the path: `MK3DNativeRasterizer>>canWriteDirectOn:surface:` answers true only when the canvas transform is the identity and the frame's box fits the surface at the origin, and `prepareTarget:` composites otherwise. 1920x1080 goes direct, 960x540 still composites.
- `MK3DDirectTest` grows three: the 1:1 pipeline frame goes direct, the 960x540 one still composites, and the same real scene drawn both ways at 1920x1080 leaves 0 differing canvas bytes of 8,294,400.
- Measured through `MKSpecRenderJob` on six real scenes, both sizes, every frame drawn: at 1920x1080 the native path goes from 155.1 to 26.4 ms per frame (62.1 s to 10.6 s for the 400 native frames), and 960x540 is unchanged within noise. 900 frames per size per phase, 0 differing frame digests before and after.
- `docs/ROUND29_ONE_RECORD.md` records the definition, the three checks, the direct write condition and the numbers.

## Round 28: one rasteriser protocol, and the scene asks for a path
- `MK3DRasterPath` (MK-Pipeline, abstract): the superclass of both depth paths. It owns the shared state (renderer, width, height, samples, drawn, triangles), the constructor `renderer:width:height:samples:` and the protocol a scene asks: `render:explode:on:`, `canRender:`, `refusalFor:` (`nil` or `{part or nil. reason}`), `quality:`, `directWrite:`, `pathName`, `available`. `canRender:` is derived from `refusalFor:`, so the reason strings the round 25 tests assert are unchanged.
- `MK3DPathSelection` (MK-Pipeline): walks the paths in the order it was given, takes the first that accepts, and keeps the report - `pathName`, `fallback`, `part`, `reason`, `refusals`, `report`. A refusal is the next path's turn, not an error; strict mode raises the first refusal with its reason.
- `MK3DSceneTemplate` stops naming `MK3DRasterizer`: `pathClasses` states the order (native first, the reference last), `pathClass`/scene key `path` (`"native"`, `"pure"`, `"auto"`) is an explicit override that wins, `strictPath`/scene key `strictPath` raises instead of falling back, and `pathReport` answers which path drew and why. One selection per scene, so the native path's uploaded meshes survive the frames.
- `MK3DNativeRasterizer` answers `quality:` and refuses trilinear/phong/env instead of a `doesNotUnderstand`; `canRender:` moved to `refusalFor:`. `MK3DRasterizer` is the reference and refuses nothing, which is why it is last.
- The template asks for the composite (`directWrite: false`): the direct write lands at the surface origin and ignores the canvas transform, and `MKSpecRenderJob` renders at 960x540 by default. Same bytes at 1:1, wrong ones at any other scale.
- Zero pixel change, measured: 108 raw BGRA canvas frames of the `look`, `mesh_edit` and `camera` scenes at 1920x1080 and 66 of them at 960x540, plus the headphone at the clip camera in both paths at 1 and 2 samples - 0 differing frames. The `MK3DNativeTest` classic and pre-AO digests still pass.
- Which path each scene took, from `pathReport`: every `aa: 1` scene without rotated or textured parts now draws natively (the `look` stills, `camera_param` s4, `camera_light` s4, `camera_trellis` s2-5, `camera_real` s3 and s6); every `aa: 2` scene falls back with `samples 2 is not in the native path`; a scene on the procedural camera model falls back naming the rotated part.
- Measured, 68,010 triangles at 1920x1080, five frames each through the template: reference 446 ms, automatic choice (native, composite) 183 ms, native direct write 9 ms. The composite is the cost now.
- `MK3DPathTest` (13 tests). Suite 274 tests, 0 failures, 0 errors. `docs/ROUND28_PATH_SELECTION.md` records the protocol, the order, the refusal list, the pixel proof and the numbers.

## Round 27: the frame into the canvas, the band per pixel, the flat face that fills
- Compiled in round 30 from the three commits (`a7dd2ed`, `0541866`, `e5ae9de`) and added here in round 33, which is where this file had a hole: it went from round 26 to round 28. No number below is new; each is the note's, and `docs/ROUND27_CANVAS_WRITE.md` is the record.
- The studio band is evaluated per pixel instead of once per vertex, so it no longer sawtooths on curvature; the frame record grew the band flag at 272 and the row stride at 276.
- `mkr2_frame` writes the drawn pixels straight into the canvas surface: the surface's stride, a flush before and a mark-dirty after, `MKR2_DIRECT` meaning the buffer is a live surface to write drawn pixels into rather than clear, and `origin:` so a split-screen panel is a frame. A canvas with no surface falls back to the blit. 1920x1080, min of five: headphone 178 to 9 ms, reference 182 to 14 ms, byte identical either way.
- `MK3DRasterizer>>fanFlat:depth:word:`: the flat route for a rotated part handed `fan:` a one element colour array, so `fan:`'s `2 to: words size - 1` loop never ran and every rotated part drew nothing in the pure path. Broken since round 14. `examples/camera/camera_spec.json` scene 2 gains 144 triangles and 996 covered pixels at 1920x1080 aa 1; `MK3DRotatedTest` (3 tests).
- Suites at the three commits, re-run in round 33: 258 after `0541866`, 261 after `e5ae9de`, 0 failures, 0 errors.

## Round 26: the studio look, the baked AO, the contact shadow
- `MK3DPart>>roughness` (default 0.45, per-part scene key `roughness`): 0 polished, 1 fully rough.
- `MK3DRenderer>>shading:` with `#studio` (default) and `#classic`. Studio adds a narrow, roughness-driven reflection band around the horizon to the diffuse term, in `shadeWord:...` and `shade:normal:center:`; classic is the shading of rounds 1-25 and is kept so an older render can be reproduced exactly. Scene key `shading` (`"classic"` or `"studio"`). The band has a hard window (`|t| > 1` answers exactly 0), so a face outside it keeps its classic pixels.
- The studio term uses only `+ - * /`, no `exp` and no trig, because the VM's `exp` and `cos` differ from libm by one ulp on some arguments (round 25) and the term is written twice: once in `MK3DRenderer>>studioTermNormal:vd:roughness:` and once in `native/mkrnative.cpp` `lightTerms`.
- `MK3DMesh>>ambientOcclusion`: per-vertex AO baked once per mesh and cached. **Wired in this round**: it multiplies the ambient term only, in `MK3DRenderer>>shadeWord:...ao:`, `>>shade:...ao:` and `>>lightWord:...ao:`, and in `lightTerms`; the per-part AO buffer is uploaded to the native path, `Mkr2Part` grew the pointer at offset 224 (224 -> 232 bytes), the frame's pad word became the AO flag at 268, `MKR2_VERSION` is 3 and `MKRasterLib>>expectedAbi2` lists twelve numbers. Its own switch: `MK3DRenderer>>ao:` (default on) with `aoActive` = studio AND ao, scene key `ao`, per part `ao`; `#classic` never carries it.
- The bake is fixed, not just wired: eighteen cosine-weighted directions, eight samples at 3..10 cells, first sample three cells out (two cells out let a convex sphere occlude itself and read 0.59). Sphere, box and cylinder bake to exactly 1.000; a torus (R 46, r 24) to min 0.364 / mean 0.841; the four meshes of the reference scene bake in 79 ms at build time.
- `MK3DSceneTemplate>>shadow:`: the contact shadow is the product's own footprint (union of `MK3DPart>>worldBounds:`), on the ground plane at the product's lowest point (scene key `floor`), three projected passes, on the canvas before either renderer, so the depth path and the painter path both get it. Scene key `shadow`. 1 ms per 1080p frame. The fixed 300 x 62 ellipse at 960 @ 790 is gone.
- Scene key `grid`: one pixel lines on a 60 px pitch over the gradient (`gridStep` 60, `gridAlpha` 0.05), off unless asked for, one path and one fill.
- `MK3DMesh>>sphereR:sides:rings:` and `>>torusR:r:sides:rings:`, `MK3DKit>>sphereTorus`, `examples/look/` specs and `scripts/look_still.st` for the stills.
- `MK3DLookTest` (10 tests): the bake's safety properties (flat and convex stay at 1.0, a crease does not, the bake is deterministic), AO's frame behaviour (a sphere is word for word unchanged, a torus only darkens), the switches, the footprint, the shadow on both paths, the grid.
- `MK3DNativeTest` grows five: studio+AO parity on a sphere/torus pair and on the reference scene (0 differing words of 2,073,600), the pre-AO studio digest with `ao: false`, and the ABI check for the two new fields.
- Measured, 1920x1080, the reference scene: pure path classic 328 ms, studio+AO off 397 ms, studio+AO on 399 ms, so the band costs 69 ms and the AO 2 ms per frame; native path 114-176 ms with 0 differing words. Suite 248 tests, 0 failures, 0 errors.
- `docs/ROUND26_LOOK.md` records what each term is, which constant to turn, the terms that live in both the image and the C file, and the measured cost per frame and per mesh bake.

## Round 25: the native depth path, byte for byte
- `native/mkrnative.cpp`: the whole per-vertex pipeline in C++ — `worldVertices:explode:`, `project:`, `shadeWord:`, `shade:` + `wordFor:alpha:`, and the scanline fill with the depth buffer, the two-sided winding swap and the grain branch — in doubles, in the image's association order, with `-ffp-contract=off`.
- `MK3DNativeRasterizer` (MK-Pipeline): builds the scene record (camera basis, light, one part each, mesh buffers uploaded once per mesh), calls the library, and blits the result the same way `MK3DRasterizer>>blitOn:` does.
- `MKRasterLib`: round 25 entry points `mkr2_abi`/`mkr2_open`/`mkr2_frame`/`mkr2_close`/`mkr2_project` plus a second ABI check, so a moved struct field fails at load naming the field.
- Byte parity, tested: `MK3DNativeTest` (9 tests) renders the same scene both ways and counts differing words. The shipping reference scene (26,987 triangles, 1920x1080, `aa: 1`) is identical in all 2,073,600 words, as is the parametric teardown with grain on. `project:` is also checked vertex by vertex against `MK3DCamera>>project:`.
- Measured, 5 runs each at 1920x1080: reference scene 394 ms -> 114 ms for the whole frame (3.5x), and the fill alone 291 ms -> 11 ms (26x). The scene record costs under 1 ms per frame, so the round 24 note's 50-100 ms marshalling estimate was wrong by an order of magnitude.
- The Athens blit (103 ms per 1080p frame) is now the bottleneck and both paths pay it; a small scene (5,036 triangles) gains only 1.14x for that reason. `docs/ROUND25_NATIVE_RASTERISER.md` records the numbers and the next step.
- Refused rather than approximated: textures, the phong/env/trilinear quality keys, `aa: 2`, and rotated parts (the flat path shades through `MK3DRenderer>>shade:`, whose bucket cache makes a face's colour depend on which face filled the bucket first). `canRender:` answers the reason.
- Not wired into the product yet: `MK3DSceneTemplate>>rasterizer` still answers `MK3DRasterizer`.
- Tests: suite 233 tests, 0 failures, 0 errors on a stock Pharo 12 image with the library built.

## Round 24: render manifest, native library resolution and an ABI check
- `MKManifest` (MK-Pipeline): every spec render writes `<output>.build.json` with the sha256 of the spec, of all 274 `.st` files under `src/`, of the output video, and of every frame buffer that went into the encoder, plus a chain digest over the frame list. `MK_MANIFEST=0` turns it off.
- `scripts/manifest_check.st`: re-hashes the spec, the sources and the output, recomputes the frame chain, prints `MANIFEST OK ...` or one line per problem, exits non-zero. Catches a changed source, a changed spec, a changed video and an edited frame list.
- `MK_STRICT=1`: re-renders and compares each frame against the recorded digest, stopping at the first frame that is not in the manifest, by frame number.
- `MKFrameHash` (sha256 through libcrypto, about 5 ms for a 1080p frame; the image's own SHA256 class needs 4 s, so the manifest records `none` instead of falling back to it).
- `MKNativeLibrary` + `MKAvLib`/`MKCryptoLib`/`MKRasterLib`: library names resolve over `MK_NATIVE_DIR`, the image directory, `<engine>/native` and the legacy `/downloads/pharo`, so the hardcoded `/downloads/pharo/libmkav.so` is gone; macOS and Windows names are answered too.
- `native/mkraster.cpp` + `scripts/build_native.sh`: the first shipped C++ (depth-buffer triangle fill, two-sided option, Form or Cairo byte order). `MKRasterLib>>checkAbi` compares magic, version, struct sizes and field offsets, and refuses a mismatched library with the fields named.
- Tests: `MKManifestTest` (26 tests) covering the search order, the SHA-256 vectors, the manifest round trip, each check failure, the strict frame comparison, the ABI report and one real triangle rendered through the library; suite 224 tests, 0 failures on Pharo 12.
- Not in this round: the native rasteriser is not wired into `MK3DRasterizer`. `docs/ROUND24_MANIFEST.md` section 6 records the two decisions that blocks (where the projection lives, what parity covers) and the measured headroom (547 ms -> 23.8 ms for a 60k-triangle 1080p frame).

## Round 23b: reference track for code lessons
- `MKRefTrack` (MK-Toolkit-Code): memory boxes with a value each, one name tag per variable with an arrow into its box, a box that grows to cover every name pointing at it (a reference: two names, one box), separate boxes for a copy, in-place value changes with a pop and a green flash, and one line of note text under the boxes.
- `codeTour` scene key `ref` (`names`, `boxes`, `values`, `size`, `refAt`, `refFrom`, `tagAt`, `note`, `noteAt`) turns the track on under the code; a step's `ref` object drives it: `tag`, `value` + `box`, `flash`, `note`.
- `MKSceneTemplate>>addLabel:` now places Arabic (Pango) text with `fitAt:` instead of `at:`, so headings and captions are centred instead of running off the right edge.
- `scripts/spec_timeline.st`: prints every scene's start and end plus every codeTour step caption with its absolute seconds, for placing narration or subtitles.
- Tests: `MKRefTrackTest` (13 tests); suite 170 tests, 0 failures on Pharo 12.
- Example `examples/cpp/reference_spec.json` plus `reference.cpp` / `reference_copy.cpp`: `int &x` explained in 51.9 s, Arabic captions, silent.

## Round 23: array track for code lessons
- `MKArrayTrack` (MK-Toolkit-Code): value cells, a compared pair with a comparison chip, swaps that arc the value labels to the other cell, a shrinking end marker for the active range with a bound badge, and green overlays on the sorted tail. Driven from a timeline.
- `MKKeys` kind `position`: keyframed absolute moves ({time. {x. y}}), so one mobject can be moved many times from one keys list without drift.
- `codeTour` scene keys `array`, `arraySize`, `arrayAt`, `arrayFrom`, `arrayLimit`, `arrayFrozen`; a step's `array` object drives the track: `limit`, `bound` (+ `keep`), `compare`, `swap`, `set`, `freeze`. New scene key `speed` scales typing time including the per-token floor.
- Tests: `MKArrayTrackTest` (10 tests, pass on Pharo 12).
- Example `examples/cpp/bubble_sort_spec.json` (the user's bubble sort, Arabic captions, 77 s).
- Known limit: Pango renders mixed Arabic + multi-token Latin/digit runs in reverse order inside one string ("4 - i - 1" comes out "i - 1 - 4", "10 30 80 100" comes out reversed), so Arabic captions keep to single Latin tokens and numbers go in their own Latin labels or in the track.

## Rounds 18 and 19: assembly and per-pixel quality
- `scripts/assemble.py`: places GLB parts inside a host body (fit, anchor, beside), per-label procedural materials (leather, steel, brass, glass), inner liner, openings, guide bars from socket to exploded position. `scripts/mesh_edit.py`: palette bake, `facing` and `disc` selectors. `scripts/glb_load.py`: GLBs without UVs or textures.
- `MK3DRasterizer>>quality:` keys `trilinear`, `phong`, `env` (scene key `quality`). Measured 1 CPU at 1080p, textured 60k body: base 2039 ms, trilinear 2089, phong 2253, phong+env 2464, all three 2514 per frame.
- Later in round 19: host `screws`, `subdivide` op (clean back-door cut), kept lens glass with env reflection, self-contained recipes in `examples/camera/assembly/` and `examples/camera/camera_assembly_spec.json` (exploded still plus credits scene for the Meshy parts).
- Known limits: animated `explode` and `camera` keys did not move for real-part OBJ scenes in my tests (cause not found), so orbit clips are stepped, one scene per frame. Rear cavity edges are jagged. Docs for these rounds are still to be written.

## Round 17: textures
- `MK3DTexture`, `MK3DMesh>>uvs/texture`, OBJ `vt`, scene key `texture`, `MK3DRasterizer>>fillRowsTex:` (per pixel perspective-correct bilinear base colour, metal/roughness), UV-preserving decimation in `scripts/mesh_edit.py`. Docs: `docs/ROUND17_TEXTURES.md`.

## Round 16: GLB import and mesh editing
- `scripts/glb_load.py`, `scripts/mesh_edit.py` (weld, components, select, label, remove, tint, move, rotate, decimate, OBJ with vertex colours), `MKObjLoader` vertex colours, `MK3DMesh>>colors`, per-vertex lighting once per part. Recipes and spec `examples/camera/camera_trellis_spec.json`. Docs: `docs/ROUND16_MESH_EDIT.md`.

## Round 15: material tools
- `MK3DPart>>grain:` (per-pixel leather/brushed grain, planar mapped), `MK3DKit` screws, recessed lens with glass, scene keys `light` and `glow`, backdrop seam fix. Spec `examples/camera/camera_light_spec.json`. Docs: `docs/ROUND15_MATERIALS.md`.

## Round 14: own parametric camera
- `MK3DMesh`: `lathe:sides:`, `knurledRingR:height:teeth:depth:`, `roundedBoxW:h:d:radius:segments:`, `sphereCapR:height:sides:`. New `MK3DKit` (`camera35`, 17 parts). `scene3D` key `kit`.
- Fix: `MK3DRasterizer` stored z instead of 1/z in the depth buffer (wrong occlusion in rounds 12/13).
- Video `examples/camera/camera_param_spec.json`: 18 s. Docs: `docs/ROUND14_PARTS.md`.

## Round 13: smooth shading, faster fill, procedural internals
MK-Pipeline, one example, docs. No other package touched.
- Gouraud shading: `MK3DMesh>>normals` (area weighted vertex normals, cached), `MK3DRenderer>>shadeWord:normal:center:` (packed ARGB, no Color per vertex), `MK3DRasterizer` lights per vertex and interpolates across the triangle. Painter path left flat.
- Faster fill: the scanline loop steps the edge functions, depth and colour channels by a constant per pixel instead of recomputing them. 1920x1080, one CPU, same pose, 13,234 faces: z-buffer 490 -> 338 ms, z-buffer aa 2 1,059 -> 626 ms, painter 139 ms.
- `scene3D` key `extras`: parts built from the engine's own primitives (box, cylinder, disc) added to an imported model, so a teardown can show a sensor, board, battery and lens elements inside a shell that has no interior. Procedural, and labelled as such.
- Fixed the round 12 callout bug: the rasteriser now re-prepares the camera at the logical size after the blit, so labels land correctly with `aa` > 1.
- Video `examples/camera/camera_real_spec.json`: 8 scenes, 440 frames, 22.0 s at 20 fps, 450,362 B, 139.0 s wall.
- Docs: `docs/ROUND13_SMOOTH.md` (what changed, before/after numbers, and what is still weak: no textures, shell-only mesh, no transparency in the depth path).

## Round 12: real mesh, z-buffer and anti-aliasing
MK-Pipeline, one example, docs and the asset converter changed. No other package touched.
- Real asset: Poly Haven `Camera_01` (CC0 1.0, author Rajil Jose Macatangay), glTF 2K downloaded and converted by `scripts/gltf2obj.py` (stdlib only) to `examples/camera/camera01.obj`: 21,347 vertices, 26,987 triangles, four material groups. No decimation needed; 13,238 faces survive back-face culling per frame.
- `MKObjLoader class>>groupsFromString:` / `groupsFromFile:` (one mesh per `usemtl`/`o`/`g`), `MK3DModel class>>boundsOf:` / `fromObj:scale:` / `paletteFor:`, `MK3DModel>>name:`.
- New `MK3DRasterizer`: per-pixel z-buffer (1/z), ARGB `WordArray` + 64-bit depth buffer, scanline barycentric fill, `samples: n` supersampling filtered with `Form>>scaledToSize:`, blitted as one Athens paint. `MK3DSceneTemplate` gained `renderer` (`painter`/`depth`), `aa`, per-part `parts` overrides and `obj`/`scale`; `MKSpecValidator` knows the new keys.
- Measured, one CPU, 1920x1080, same pose, 13,238 painted faces: painter 459-494 ms/frame; z-buffer 490 ms; z-buffer with `aa: 2` 1,059 ms. Video `examples/camera/camera_real_spec.json`: 420 frames, 21.0 s at 20 fps.
- Honest limits: the depth path drops transparent parts instead of blending them (one depth buffer cannot order them), so the shell fade only works in the painter path; no clipping and no textures in either.
- Docs: `docs/ROUND12_REALMESH.md` (source, licence, conversion, measurements, what looks better and what it costs).

## Round 11: software 3D (scene kind scene3D)
Nine classes added to MK-Pipeline, plus a spec kind, an example, tests and docs. No other package touched.
- Software renderer in Smalltalk: `MKVec3`, `MK3DMesh` (box, cylinder, ring, disc), `MK3DPart`, `MK3DCamera` (orbit + perspective), `MK3DFace`, `MK3DRenderer` (back-face culling, ambient + Lambert + fill + rim + small specular, painter's algorithm far to near, per-part alpha), `MK3DModel` (procedural camera, 26 parts / 1288 faces / 1050 vertices), `MK3DSceneTemplate` (spec kind `scene3D`) and `MKObjLoader` (Wavefront OBJ, n-gons and negative indices).
- `MKSpecValidator` knows the `scene3D` kind and its optional keys; the render estimate uses 120 ms per frame for it.
- Measured, one CPU, 1920x1080, `examples/camera/camera_spec.json`: 460 frames / 23.0 s at 20 fps in 14.3 s wall, 1.17 MB; a full 3D frame costs 28.7-35.6 ms (background, shadow, 3D, callouts, overlay), the 3D pass alone 14 ms for 737 painted faces. Not a z-buffer: depth ordering is a painter's sort by mean face depth, there is no clipping and no texture.
- Tests: 14 new SUnit tests (vectors, rotation, meshes, projection, depth, culling and sort order, explode anchors, the model, OBJ reading, normalisation, template keys, validator). Suite: 129 tests, 0 failures, 0 errors.
- Docs: `docs/ROUND11_3D.md` (class map, spec keys, measured costs, limits, what a real product needs); `docs/AUTHORING.md` gained a `scene3D` section.

## Round 10: keep-warm worker and preloaded image
Only scripts and docs changed. No engine package touched, so the 55-section regression was not rerun (the 8b run still describes the engine).
- Preloaded image (kept): `scripts/build_snapshot.sh` and `scripts/save_repo.st` build a Pharo image with the MK baseline already loaded, keyed on the hash of the non-test sources and rebuilt only when they change; `scripts/fresh_snap.sh` runs a script in a throw-away copy of it. Startup 3.30 s -> 0.25 s per fresh image, spec validation 4.5 s -> 0.35 s, the SUnit suite 4.2 s -> 1.7 s.
- Keep-warm worker (kept): the render worker now outlives the command. `spec_render.py` reuses a live worker (pid and ready files in `out/.worker-<source hash>-<scale>`), starts one detached when none is running, and the worker stops by itself after 15 idle minutes (`MK_IDLE`, `scripts/spec_serve.st`). Job names carry the client pid and results are published by atomic rename.
- Scale-separated workers (kept, needed for identical pixels): the contact sheet draws stills at 640x360 and shares the class-level text caches with whatever runs next in the same image, which shifted glyph antialiasing by up to 30/255. Sheet and full renders now use separate workers, and a full render after a sheet is byte-identical to one from a fresh image again.
- Measured, Python closure spec (620 frames, 1920x1080 at 20 fps): contact sheet 5.10 s -> 0.87 s; cold full render 25.02 s -> 16.00 s with a worker already warm, 18.71 s with a freshly started worker, 21.62 s from nothing including the one-time snapshot build; one-caption re-render 7.26 s -> 1.99 s; a rerun where every scene hits cache 0.11 s.
- Measured, C++ spec (2691 frames, 12 scenes): cold full render 123.88 s -> 104.65 s.
- Outputs unchanged: `out/python_closure_v3b.mp4` and `out/cpp_v3b.mp4` are byte-identical (md5) to the round 9 renders. 115 SUnit + 6 Python tests pass.
- Not done: pipelining draw and encode is not pursued, because the encoder already runs concurrently in its own process and the measured 54 ms per drawn frame inside the loop (against 20-28 ms standalone) is one-core CPU contention, not idle waiting. Pre-warming font caches at worker start only moves that cost from the first scene to the start. Background-layer caching stays out: a background-only frame draws in 7-15 ms against 20-28 ms for a full frame, so it could save at most ~1.9 s of CPU in a 25 s render, and that saving overlaps with encoding.

## Round 9: cold-render speed
Only MK-Pipeline, MK-Tests, scripts and docs changed. No engine package touched, so the 55-section regression was not rerun (8b run still describes the engine).
- Persistent worker (kept): `MKSpecRenderJob >> serveQueue:` plus `scripts/spec_serve.st`; `spec_render.py` starts one Pharo image per run and feeds it scene jobs through a file queue (job-N.json -> job-N.done), falling back to isolated images. Measured cold full C++ render: 123.88 s vs 152.83 s (8d, isolated images); output vs 8d video PSNR avg 60.7 dB over 2771 frames (1281 frames identical, none below 45 dB; not byte-identical because the encoder preset changed to veryfast for final, same as 8d, and encoder is not bit-deterministic across runs of different framing).
- Cache key (kept): now includes ENGINE version tag, ffmpeg version, fontconfig family hash and encoder preset. Atomic cache lock (flock): a second concurrent render is refused. Default jobs = nproc (1 here, so no speed gain measured; earlier 2-worker probe was slower on 1 CPU).
- Validator estimate (kept, mixed result): per-scene-kind ms/frame rates from the 8d cold profiles, scaled to the measured 187 s classic render. C++ spec: 187 s (exact by construction, old fixed rate said 144 s). T-SQL spec: 289 s; its real classic render time was not re-measured this round, so treat as unverified. `flow` kind is unmeasured (uses 50 ms/frame).
- Header-bbox visual test (kept): heading pixel bounding box is identical at 5 camera positions of a codeTour. 115 SUnit + 6 Python tests pass.
- Not done: static background-layer caching in animated scenes (not attempted, no pixel-verified implementation); pipe-buffer tuning (not measured; encoder pipe was 24.9 s of the 8d total, on a 1 CPU box a larger buffer is not expected to help).

## Round 8d speed addendum
- `scripts/spec_render.py`: direct still/contact-sheet preview, 640x360/6fps preview, single-scene selection, full render, per-scene SHA-256 cache and stream-copy concat. Isolated worker images and optional `--jobs` concurrency. Generic independent scenes only; stateful ER cached rendering explicitly refused.
- MKSpecRenderJob profiles build/draw/copy/pipe/encoder-tail costs. MKSpecFrameMemo reuses exact static pixel buffers only for known clamped animations without updaters/trackers. All requested frames still go to the encoder. No shared renderer/animation class changed.
- `examples/python`: actual Python mutable-default example, real stdout before and after the fix, 31-second spec-only video. 1080p render completed in 39.61 s including startup for six scenes.
- Measured C++: previous cold full render 187 s; cached-render path cold population 152.83 s, one-caption edit 8.32 s (11 hits, 1 miss), unchanged warm rerun 0.106 s (12 hits). Direct 12-scene preview sheet 5.26 s. More evidence in docs/AUTHORING_COST.md.

## Authoring round 8d: pre-render validation and a C++ review
- MKSpecValidator checks every scene, accumulates indexed errors/warnings, validates source paths and line selectors, RGB colours, text/RTL risks and timing, then reports length/frame count and a calibrated render estimate. `scripts/validate_spec.sh path.json` is one command with a failing shell exit code for invalid input. Reports validator-only and whole-command wall time separately.
- `examples/cpp/student.cpp` preserves the student's original message verbatim. `wrap.cpp` puts its three sections in functions, with #line directives. g++ 11.4.0 output is saved unedited. A separate syntax-only pass and scope probe are labelled as modified input; logical review is labelled separately in the Arabic captions.
- `examples/cpp/cpp_review_spec.json` drives title, terminal, codeTour, diff, table and outro scenes through the shared spec runner. Includes a broken spec for validation demonstrations. No custom C++ scene script, no face/mouth animation.
- Visual fix in generic templates: headings/captions stay fixed while codeTour camera pans, and title/outro honor common decorations.
- Only MK-Pipeline and MK-Tests changed, plus scripts/examples/docs. No renderer, shared drawing engine or gallery builder changes in this round. The latest engine pixel regression remains the 8b run (55/55 sections, pixel-identical to round 7); this is not a new full-gallery render.

## Authoring round 8c: spec-driven scenes without a model
- Five new scene kinds in MK-Pipeline, all read from a spec file and needing no ER model: codeTour (MKCodeTourTemplate: code from a file or inline, cut with from/until; steps with lines, say, hold, marks, note, values; squiggles; error panels; lines chosen by number, {block}, {find} or {from, toEnd}), diff (MKCodeDiffTemplate), flow (MKFlowSceneTemplate), table (MKTableSceneTemplate), terminal (MKTerminalSceneTemplate). title and outro now work without a model. Common parts on every generic scene: heading, texts (text, size, colour name, position, start), caption.
- Arabic text is detected and drawn with MKMob arText: automatically (no per-script helper).
- MKVideoSpec: model is optional (`forScenes:`), width/height/fps are read from and written to the file, relative paths (source files, output) resolve against the spec file's folder (`resolvePath:`).
- `scripts/spec_video.st`: renders any spec (MK_SPEC, MK_OUT, MK_SPEC_ONLY=1).
- `examples/tsql/tsql_review_spec.json`: the T-SQL review video as a spec, 13 scenes, 213.1 s (same scene list as examples/tsql_review.st). 51 lines against 148 lines of Smalltalk; numbers and limits in docs/AUTHORING_COST.md.
- 7 new tests (MKPipelineTest): 95 tests pass. No engine code changed in 8c (only MK-Pipeline), so the 8b gallery regression (55/55 DONE, pixel identical to round 7) still describes the engine.

## Authoring round 8b: repetition measured, spec -> video
- `scripts/measure_repetition.py` counts the authoring boilerplate over every video script outside `src/` (examples/*.st, examples/erd/*.st, gallery/mk_gallery.st): 20 timelines, 15 typed scene lengths, 134 `tl add:`, 66 title/caption helper calls, 198 literal coordinates, 482 typed timing numbers, 72 run-time class look-ups, 13 repo preambles, 10 error wrappers, 9 render calls, over 1039 lines in 10 scripts. Numbers and per-script breakdown in docs/AUTHORING_COST.md.
- New package **MK-Pipeline** (13 classes): MKErdModel (ER model as an object: entities, attribute kinds, relationships, captions, summary), MKSqlSchemaImporter (`MKErdModel fromSql:`: tables, primary keys, computed columns, foreign keys, link tables with M/N cardinalities, warnings), MKAutoTiming (scene lengths and gaps from content), MKSceneTemplate plus the scene kinds title / erdBuildUp / erdHighlight / erdMove / erdPinned / outro, MKVideoSpec (a whole video as JSON, format mk-video-spec v1: writeTo:, readFrom:, describe, timelines, render) and MKJsonSafe.
- MKErdVisual: `model:` and `nodeIdsOf:withOwned:` so a scene can name an entity or relationship instead of an internal node id.
- `scripts/erd_video.st`: one call from DDL to video. Reads the SQL, writes the spec file, prints the scene list, renders; when the spec file exists it is read instead of the SQL, so the video is edited as JSON. Verified: out/erd_video.mp4, 32.1 s, 1920x1080 at 20 fps, 6 scenes, no hand-written scene code.
- 15 new tests (MKPipelineTest): SQL import (entities, link tables, foreign keys, attribute kinds, comments and unknown tables), model and spec JSON round trips, captions, auto timing, the model from the user's ERDEntity shape (MKFakeErdEntity), building every scene without rendering. 88 tests pass.

## Layout layer round 8a
- New MK-Layout classes: MKLayoutResult, MKGraphvizLayout (dot/neato/fdp/sfdp via -Tplain, inch to pixel and y flip in one place), MKNativeLayout (fallback), MKLayoutEngine (strategy + fallback with warning), MKPositionsFile (JSON mk-positions v1, validated, merge never partial, numeric move:to: / nudge:by:), MKLayoutEditor (Roassal editor: drag, Save positions, Reset to auto; window UNTESTED).
- New MK-Visuals classes: MKErdNode, MKErdVisual (entities, weak entities, id/single/derived/multi/composite attributes, relationships incl. identifying and n-ary, cardinalities; layout: sfdp default; positions: and savePositionsTo:).
- Example examples/erd_school.st with examples/erd/school_model.st (school schema of the T-SQL review); docs/LAYOUT.md.
- 19 new tests (MKLayoutEngineTest). Existing builders unchanged.
- Fixes compared with the user's ERDGraph code (analysis in the earlier addendum): ids separate from labels (no split on spaces), complete positions only, 0.01 px instead of integer truncation, weak/identifying styling kept in the drawing.

## Authoring round 7
- Split into small objects with defaults and aliases: charts (MKChartAxesVisual: mapBlock, drawAxisArrows, drawXTicks:, drawYTicks:; MKAxesVisual defaults only; MKBadgeVisual; MKUnderlineVisual) and widgets (MKCounterVisual, MKProgressVisual, MKCardVisual, MKDonutVisual, MKLineTrackerVisual). 25 of 57 builders are split now.
- Added 2 test groups (54 tests).

## Authoring round 6
- MKGitAutoVisual (computeLayout, drawLaneLabels, drawCommit:index:) and MKDiagramSequenceVisual (drawActor:index:, drawMessage:index:at:, openOrCloseActivation:kind:y:at:) rewritten as small objects. Defaults: gitAuto at 1130@420, dx 88, dy 120, gap 0.55; diagram sequence at 60@240, width 900, height 620, gap 0.9.
- Re-ran the full regression of the round 5 code: 55/55 DONE, 20 sections pixel-identical.

## Authoring round 5
- MKGitVisual, MKDiffVisual, MKWalkVisual, MKVennVisual rewritten as small objects with defaults and aliases (git: position/horizontalSpacing/verticalSpacing/stagger; diff: position/fontSize/stagger; walk: startTime/stagger; venn: stagger). Not split: MKGitAutoVisual.
- Fixed the "Undeclared variable" load warnings: MK-Visuals builders and MKNarratedVideo no longer name MKDevVisuals, MKDiagrams, MKCharts, MKMathVisuals, MKSheets, MKTransitions, MKWidgets or MKNRenderTool directly. They look the class up at run time with Smalltalk at:. A fresh load now prints 0 Undeclared warnings (it printed 227).

## Authoring round 4
- MKStackVisual, MKTableVisual, MKSequenceVisual, MKPlotVisual rewritten as small objects with defaults and alias setters (stack: position/fontSize; table: position/columnWidth/fontSize/stagger; sequence: position/stagger; plot: function/range/duration). MKDiagramSequenceVisual (with #call/#self/#return kinds) is not split.
- docs/TECH_VERIFY.md: how a verifier ran SQL Server 2019 in an unprivileged chroot, as reported, run once, not a tested script.

## Authoring round 3
- MKFlowVisual, MKTreeVisual, MKEquationVisual rewritten as small objects with defaults and alias setters (flow: position/fontSize/stagger, tree: position/horizontalSpacing/verticalSpacing/stagger, equation: position/fontSize/stagger).
- General toolkit fixes found while making the T-SQL video: flow edge labels that would overlap move sideways until clear (MKFlowVisual); the code tour caption is at least 34 px (MKCodeTour). Gallery sections 29-32 (code tour with small text) and the state-machine flows (39, 45) change slightly on purpose.
- T-SQL review video (examples/tsql_review.st, examples/tsql/*) built around the user's four notes plus the GO/batch finding, with the real SQL Server 2019 messages from the verification log: error 911 (USE in the same batch), reversed FK (no error, 2627/547 later), instructors typo (in the notes only), error 207 (result_id), error 2628 ('In Progress' 11 chars in nvarchar(10)). The trailing comma in CREATE TABLE is accepted by SQL Server 2019.

## T-SQL review example
- examples/tsql_review.st (+ examples/tsql/): a T-SQL explanation and debugging video built only from existing general tools (MKCodeTour, flow, table, code diff, terminal). No new toolkit class was needed. Run: scripts/fresh.sh scripts/load_repo.st examples/tsql_review.st (about 4 min render, 118 s video, on-screen Arabic, no narration audio).

## Authoring round 2
- MKNarratedVideo scene DSL (MK-Script) with examples/narrated.st, examples/narrated_dsl.st and fixtures in examples/fixtures; the DSL output is pixel-identical to the plain MKBuilder example.
- MKTerminalVisual, MKBulletsVisual, MKBarChartVisual rewritten as small objects with defaults and alias setters.
- 9 new tests (38 total). MKDirector not wrapped; the other 54 builders unchanged.

## Authoring round 1
- New package MK-Visuals: abstract MKVisual (fluent builder: on:, setters, build, copyWith:, forwarding to the home toolkit) and 57 generated builders (MKTerminalVisual, MKTreeVisual, MKFlowVisual, MKBarChartVisual, MKEquationVisual, MKSheetVisual ...). The seven toolkit classes keep their old class-side calls, which now delegate to the builders.
- docs/AUTHORING.md, examples/authoring.st, 6 new tests (32 total). scripts/gen_builders.py is the one-off generator.

## Deep OO redesign
- Rate functions merged: MKEasing and MKEase removed, their curves moved into MKRate (hash: noise helper, smoothClamped:, dampedSpring: replace MKEase inOut:/spring:). New MKRateFunction hierarchy (MKSelectorRate, MKReversedRate, MKComposedRate, MKBlockRate); MKAnim rate accepts a symbol or an MKRateFunction; MKRate named:value: goes through MKRateFunction.
- New package MK-Layout: MKLayout with MKFlexLayout, MKGridLayout, MKTreeLayout, MKRankLayout, MKForceLayout; the old class-side layout calls delegate to them.
- MKAnim documented and organised as a template method with hook protocols; MKCameraMove removed.
- Protocols refined (hooks, printing, initialization). New tests: MKRateFunctionTest, layout object tests (26 tests).

## Refactor (Tonel repo)
- Source moved to Tonel layout: src/<Package>/<Class>.class.st, 15 MK packages plus BaselineOfMK and MK-Tests. Generated from the loaded image (scripts/export_tonel.st); 128 classes.
- Renamed the toolkit classes: MKTech->MKDevVisuals, MKTech2->MKDiagrams, MKTech3->MKCharts, MKTech4->MKWidgets, MKTech5->MKTransitions, MKTech6->MKMathVisuals, MKTech7->MKSheets; shared helpers (fade, label, mono, box, show) now live once in the abstract MKToolkit. Moved equation, matrix, probTree, edgeLabelFrom, solveChain to MKMathVisuals and stitch to MKTransitions.
- Class comment on every class; method protocols normalised by heuristic.
- Added SUnit package MK-Tests (18 tests), BaselineOfMK, loader and runner scripts, gallery script that loads from the repo.
- Docs: README, ARCHITECTURE, LICENSE.md (licence undecided), per-package docs, inventory.
- Added Number>>max:min: as a Tonel extension in MK-Core (it was missed by the first export; regression sections 23-27 failed because of it).
- Not done: deep OO redesign (see ARCHITECTURE.md known gaps). Legacy scripts that reference missing classes (mk_p5_compile, mk_p6, mk_p7, mk_bridge_fix, mk_run_fix) and the v5 project build are excluded.


## Environment
- Runs on Pharo 12 (64-bit, build 1599). Pharo 14 ("stable" at get.pharo.org) fails: `subclass:instanceVariableNames:classVariableNames:package:` was removed. On Pharo 12 it only prints deprecation notices.
- Get it: `curl -sSL https://get.pharo.org/64/120+vm | bash` inside the project folder (the sources assume the folder is /downloads/pharo).
- `run.sh FILE.st` launches headless with `FONTCONFIG_FILE=/etc/fonts/fonts.conf` and `LD_PRELOAD` of libfreetype, libharfbuzz, libfontconfig, libcairo from /lib/x86_64-linux-gnu. Without the preload Pango finds no fonts and Arabic renders as boxes. Needs Noto Kufi Arabic and Source Sans Pro installed, plus ffmpeg.
- Scripts must end with `Smalltalk snapshot: false andQuit: true.` or the headless run does not exit.
- `PNGReadWriter putForm:` fails on Athens surface forms. Dump raw BGRA (`LibC memCopy: surface getDataPtr to: ba size:`) and let ffmpeg convert.

## Added
- `mk_fx.st` (MKFx): per-scene fade in/out (0.45s) and Ken Burns (zoom 1.0 to 1.06 with a small per-scene drift via pathTransform).
- `mk_job.st` + `render_all.sh`: chunked, resumable render. One scene per job (`job.txt`: `idx t0 t1 out [fx|nofx] [mascot]`), output out/sNN.mp4, then `ffmpeg -f concat -c copy`. Full v5 (324.5s, 20fps, 1080p) renders in about 6 minutes.
- `mk_lottie.cls` (MKLottie): mini Lottie player. Reads a Lottie JSON with STONJSON, linear keyframes, parent chains, split-dimension position, scale and rotation, rounded rects and ellipses with fill and emulated stroke, layer opacity. No expressions, masks, images or bezier easing (the mascot file has none). Loaded with the MKLoad format.
- `backups/`: earlier versions of mk_job and mk_lottie.

## Not recovered
- v15 to v22 features (MKBeats keyword poses, the original mote drift and wrapped-title fix) were lost with the old workspace. The v14 backdrop motes still exist. Wrapped titles already wrap by Pango width.

## Not included
- Videos, VM/image, audio, and mascot/mascot.json (third-party asset from the hyperframes repo: registry/blocks/lottie-character-walk/assets/mascot.json; fetch it yourself and check its license).

## Mascot trial (scene 1)
- `mk_job.st` option `mascot` draws the Lottie character on a light card (bottom left, clipped to the card, scale 0.5) because the character is a dark navy silhouette and vanishes on the dark backdrop. The character itself is unmodified.

## Character engine v1
- New: `MKChar`, `MKCharPlayer`, `MKCharData`, original `MKChar robo`, rim outline and glow for dark characters, procedural walk/point/nod/hop/idle/blink, cue API with word-timing cues. See DESIGN_CHARACTER_ENGINE.md.
- `mk_chartrial.st` renders a 14s trial (mascot plus robot). The trial reads narr_words.txt (narration word timings, not included in the repo).

## Scene-with-characters trial
- mk_charscene.st: v5 scene 1 with mascot (left) + robot (right), rim/glow, gestures cued to narr_words, audio muxed. Robot moved to the right edge to clear the caption pill.

## Director layer
- mk_director.cls (MKDirector), mk_dirscene.st (scene 1 driven by the director, no hand-placed cues), DESIGN_DIRECTOR.md.

## Staging layer
- mk_props.cls, mk_charplayer_x.cls (cover/flinch, MKChar stubborn), director v2 rule table, mk_propscene.st, finish_props.sh. Backend C: mk_charplayer_c.cls + mkc/MKCharC.st.

## People + meaning gestures (v15)
- mk_people.cls: narrator (thobe, beard, cap) and skeptic (hoodie, headphones). Same skeleton as robots.
- mk_gestures.cls (gen_gestures.py, 2-link IK): chest, open, stop, weigh L/R, sorrow, cover, recoil, shrug, hips, cross, think, scratch, plead.
- mk_director v3: phrase track from v5/cues.txt, phraseRules meaning->gesture.
- mk_charplayer_x: standing legs straightened when still (no kick pose).
- mk_propscene: scale 0.85, ground 1045.

## Faceless front-facing characters + staged interactions (v16)
- mk_people2.cls: narratorF / doubterF (faceless, front view, thobe+beard+cap, hoodie+red headphones).
- gen_gestures.py: front-view shoulders (+-48), new gestures raise, receive, pointU, pointR, pointNU. Old table: backups/mk_gestures_v1.cls.
- mk_props2.cls: beam (light from above), book (descending revelation), wall (bricks = stubbornness), qrise (question marks rising from head), glow (heart glow), check (false 'I am guided' bubble).
- mk_scene2.st: hand-authored staging per scene (MKSCENE=1|2|4). sheet2.sh makes contact sheets.
- mk_props3.cls: smoke (looping modulo puffs), ripple (phase-shifted rings), bolt (flash + jagged bolt); used in scene2 staging.

## v17 effects arsenal
- mk_easing.cls (ported from Motion Canvas easings, see NOTICE), mk_props4.cls: fire v2 (heat ramp+embers), smoke v2, rays (god rays+flash ring), burst, bolt v2 (branching+screen flash). Easings applied to book (bounce), wall bricks (bounce), question marks (elastic).

## MKT general toolkit, round 1 (mkt/)
- MKRate (Manim-style rate functions + MKEasing fallback), MKMob (mobject: polys, groups, text incl. Arabic), MKAnim families (Create/Uncreate/DrawBorderThenFill/Write/FadeIn/FadeOut/Grow/SpiralIn/Shift/Rotate/ScaleTo/Recolor/Transform/Indicate/Wiggle/ApplyWave/ShowPassingFlash/Circumscribe/Flash/FocusOn), MKTimeline (play/chain/all/sequence/laggedStart/delay/loop).
- Mobject constructors: circle, rect, roundRect, polygon, regular, star, line, polyline, arrow, arc, brace, text, arText, group, numberLine, axes, graph, table; arrangeRight/Down/Grid.
- Gallery: mkt/mk_tk_gallery.st (MKT_SECTION=1..7). Formulas written from memory of the Manim/Motion Canvas designs; Manim source not re-read this round.

## MKT round 2
- Verified against real sources (fetched this round): Manim rate_functions.py, indication.py, creation.py, animation.py; Motion Canvas flow chain/all/delay/sequence/loop.ts.
- Rate functions already matched (smooth, rush_into/from, slow_into, double_smooth, there_and_back(+pause), running_start, not_quite_there, wiggle, lingering, exponential_decay). Added full Manim ease set, smoothstep family, squish.
- Corrected from source: Indicate scale 1.2 (was 1.25) + PURE_YELLOW; Wiggle scale 1.1, rotation 0.01*TAU, 6 wiggles, run_time 2; ShowPassingFlash time_width 0.1 and bounds formula; Circumscribe buff 0.1u, time_width 0.3, run 1; Flash 12 lines, len 0.2u, radius 0.1u, time_width 1; FocusOn grey 0.2 opacity shrinking dot, run 2; DrawBorderThenFill rate double_smooth; MKTimeline loop index is 0-based like Motion Canvas.
- New: flex row/column (gap, align), labeledNumberLine, labeledAxes, barChart, pieChart (mk_tk_ext.cls). Gallery sections 8, 9.

## MKT round 3
- New: MKShow (scene sequencing + transitions: slide, fade, zoomIn, zoomOut from Motion Canvas; slideIn, crossFade from MoviePy; wipe, iris), camera (pan/zoom, fixed HUD), MKTracker/MKTrackTo + mobject updaters, TransformMatchingShapes (timeline matchShapes:), MKParticles (sparks, smoke, confetti, snow, rain, burst), code block (tokenizer + colours, monospace via Pango), matrix mobject, glyph text, Typewriter + caret, BounceIn, WaveText, TextLerp.
- Fixes found while reading Manim source: sub-animation lag formula (get_sub_alpha), ApplyWave homotopy, FadeIn shift sign/scale, Grow on groups, Write lag defaults.

## MKT round 4 (mk_tk_r5.cls)
- Radial/linear gradient glow (MKGfx glow:, linearFrom:), MKLight (rays + glow), MKLightning (recursive branching, flicker, flash), MKRipples, MKWaves, shadow:blur:color: on any mobject, wrapped:width:size:align: text wrapping (Latin + Arabic), timeline codeDiff:to:size:at:dur:.
- Fixed: typewriter caret position on grouped text, matrix entries vs brackets.

## MKT round 5 (mk_tk_r6/r7/r8.cls)
- Rates: springAnime/Bouncy/Soft/Stiff, springMC, elasticAnime, bounceAnime, cssEase, cssEaseInOut, steps8, cubicX1:y1:x2:y2:t:.
- MKFollowPath (arc-length, Catmull-Rom, orient), MKPhaseFlow, textAlong:, codeDiffTokens: (intra-line diff).
- MKPostFx per-frame filters: blur (tilt-shift band), bloom, grade (sat/contrast/bright/tint), vignette. Render hook in MKNRenderTool>>render:.
- MKCodeTour: typing at cps, dim others, selection bar, token marks, callouts+arrows, value badges, captions, camera zoom, narration-derived hold. MKKeys keyframe anim, MKPace.
- Number>>max:min: clamp helper.

## MKT round 6 (r7/r8 edits)
- MKCodeTour: whole-token typing (no clip glitch), view: n (scrolling long files via camera + fade), evaluated value badges (blocks), squiggle:token:from:to:message:, panel:from:gap: (test/output panel), visibleFrom:to: (tabs, before/after), put:/allMobs, captions fixed on screen.
- MKPostFx masks: rx0 ry0 rx1 ry1 + outside (filter only inside / only outside a rectangle). MKStagger delays (1D and grid).

## MKT round 6 part 2 (mk_tk_r9.cls, MKTech)
- terminal:lines:..., fileTree:..., rowBar:..., stack:frames:..., cells:..., pointer:..., linked:..., sequence:actors:messages:..., git:commits:..., bars:..., diff:old:new:..., treeLayout:/tree: (Manim/Sage tidy tree).

## MKT round 7 (mk_tk_r10.cls, MKTech2)
- Text-in-box fix: MKMob>>fitAt: centres text ink (Latin drawn 1.10*size above its anchor, Pango text 10px right), chips/callouts/badges/panel/gutter/captions sized from real textWidth, caption auto-shrinks to 1800px. MKTech label:/mono: use it.
- flow:nodes:edges: (dagre-style layout, back edges), walk: (state machine), table:rows:, layers:names:notes:, timeline:milestones:, sequence: v2 (self calls, activation bars), gitAuto: (auto lanes, rounded branch/merge curves), rounded:radius:, chip:text:.
- gallery: MKT_FPS / MKT_OUT env for quick check renders.

## MKT round 8 (mk_tk_r11.cls, MKTech3)
- niceTicks:to:count:, axes:x:y:at:size:count:start: (returns a map block), plot:map:fn:x:color:start:dur:, brace:from:to:depth:side:color:label:size:start:, badge:number:at:color:start:, underline:from:to:color:start:, barChart:values:labels:at:size:start:, bullets:items:at:width:size:start:gap: (Arabic right aligned), forceLayout:edges:radius:, network:labels:edges:at:radius:start:gap:.

## MKT round 9 (mk_tk_r12.cls, MKTech4; fixes in r10/r11)
- gridPoints:cols:cell:gap:at:, flexXs:in:gap:justify:at:, card:title:body:at:size:start:, counter:to:at:size:color:start:dur:suffix:, progress:at:width:value:start:dur:, donut:values:labels:at:outer:inner:start:gap:, lineTracker:map:fn:x:color:start:dur:, show:tl:from:to: (hard-cut visibility).
- Fixes: bar chart hides index ticks (axes ... showX:), network edges follow nodes (per-snapshot segments, forceLayout ... every:), flowchart edges that skip ranks route along a side lane.

## MKT round 10 (mk_tk_r13.cls, MKTech5)
- wipe:dir:at:dur:color:, iris:at:dur:color:, titleCard:, lowerThird:, tokenFly:, equation:parts:at:size:start:gap: (text + fractions).

## Round 11
- MKTech5: pushSlide:out:in:dir:at:dur:, crossFade:out:in:at:dur:, matrix:rows:..., probTree:..., equation sup/sub parts. Gallery sections 50, 51.

## Round 12
- New mkt/mk_tk_r14.cls (MKTech6): numberLine, interval, venn, matVec (+brackets, matrixBlock). Section 52.
- probTree: branch labels now sit beside the edge (edgeLabelFrom:to:), not on it.

## Round 13 (built, NOT delivered in a report before the stop)
- New mkt/mk_tk_r15.cls (MKTech7): sheet (spreadsheet grid), cellAt, rangeBox, formulaBar, solveChain (algebra steps with notes), stitch (scene stitcher, push and fade, Remotion TransitionSeries overlap timing). Sections 53, 54.
- Sources read: Manim table.py (row/column labels, lines between rows, cell highlight idea), Remotion TransitionSeries.tsx (next scene starts at previous end minus transition time).

- Fixed: the depth-buffer rasteriser cached its canvas paint per canvas, so every frame after the first showed the first frame's pixels. Animated camera and explode keys now move for depth-renderer scenes (found in round 19).
- Added `panels` host option to scripts/assemble.py: flat inward-facing quads for the cavity floor and walls. Replaces the cracked liner floor in the rear-open recipe (assemble_rear_open.json).
- `panels` also takes `shape: cyl` (inward-facing cylinder wall) for the lens tube inside the cavity.
- New example assemble_rear_clean.json: the shell-copy liner is removed and the cavity is built only from `panels` (floor, ceiling, side walls, back wall, lens tube). No speckle, no ghost arcs; the liner was the source of both.
- Subdividing the dial/knob faces before the `dials` label removes the jagged dark/steel edge on the knobs (all four assembly recipes).
- assemble_rear_clean.json: inset seam bezel around the back-door opening (four thin `seam` quads hugging the cut edge) hides the ragged opening cut; two steel film rails on the cavity back wall; floor/wall panels overlap by 0.008 to close grazing-angle hairlines.
- New example assemble_front_exploded.json: front three-quarter exploded view. Its cavity panels are clamped to z=-0.15 because the front plate is recessed (leather z=-0.06, viewfinder window z=-0.12) and full-depth panels poke through it from a front view.
- Dropped the dead `liner` key from the clean recipes: steps_after removes all interior faces before panels are added, so the liner never survived to the render.

## Round 21: mesh editing in the engine
- New MK3DMeshEditor (MK-Pipeline): Smalltalk twin of scripts/mesh_edit.py and the panel helpers in assemble.py. Selectors box, plane, fplane, facing, disc, label, not, all, any (same JSON schema); subdivide:times:, remove:, label:as:, move:by:, tint:rgb:mix: (both split shared vertices), addPanel: (flat quad, facing +1/-1), addCylinderWall:, recipe: (JSON step list), asGroups (back to MK3DMeshes for the renderer).
- New splitAtPlane:at: clips every triangle that crosses a plane, so box/plane selections that test triangle centroids end exactly on the plane. This is the general fix for the sawtooth edge seen at material boundaries (centroid tests on long thin triangles).
- MK3DMeshEditorTest: 9 tests (area preservation, exact cut, normals, colour interpolation, panel facing, cylinder inward, recipe round trip).
- scripts/compat10.st and scripts/run_tests10.st: run on Pharo 10 (no Float64Array, PackageOrganizer default is nil). 138 tests, 1 pre-existing error on Pharo 10 (MKLayoutEngineTest testEditorDragSaveResetHeadless).
