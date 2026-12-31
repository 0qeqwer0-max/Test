> Pre-refactor inventory. Class names MKTech..MKTech7 are now MKDevVisuals, MKDiagrams, MKCharts, MKWidgets, MKTransitions, MKMathVisuals, MKSheets (see ARCHITECTURE.md). File names mk_tk_r*.cls no longer exist in the repo; the code lives in src/. Section 4 limits still apply.

# Montage Kit (Pharo) - complete inventory

Built from CHANGELOG.md, NOTICE, DESIGN_*.md, the .cls/.st sources and the gallery file (mkt/mk_tk_gallery.st), counted by script on the final tree. Status words: DONE = works and was rendered and looked at; PARTIAL = works with stated gaps; MINIMAL = thin or unproven. Nothing here is a claim from memory that I could check in the files; where I could not check, it says so.

## 0a. Round notes index (25 to 39)

The rounds after the pre-refactor inventory below. Each note is the record of what shipped, what was
measured and what was refused; this table is the index, so a note that is missing here is missing from
the record.

| Round | Note | What it settled |
|---|---|---|
| 25 | [`ROUND25_NATIVE_RASTERISER.md`](ROUND25_NATIVE_RASTERISER.md) | The native depth path in C++ (`libmkraster`, `mkr2_frame`), the per-vertex pipeline moved across, the Athens blit named as the next bottleneck. |
| 26 | [`ROUND26_LOOK.md`](ROUND26_LOOK.md) | The studio look (reflection band), the baked per-vertex AO and the contact shadow; `Mkr2Part` grew the AO pointer, version 3. |
| 27 | [`ROUND27_CANVAS_WRITE.md`](ROUND27_CANVAS_WRITE.md) | The frame written straight into the canvas surface, the band evaluated per pixel, the row stride (version 5), and the rotated part whose flat faces never filled. The note was compiled in round 30 from the three round 27 commits. |
| 28 | [`ROUND28_PATH_SELECTION.md`](ROUND28_PATH_SELECTION.md) | One protocol for the rasteriser paths and the scene asking for a path instead of naming a class; the direct write turned off in the template. |
| 29 | [`ROUND29_ONE_RECORD.md`](ROUND29_ONE_RECORD.md) | `native/mkr2_layout.json` as the one definition of the mkr2 record, `scripts/gen_abi.py`, the direct write where the transform is the identity, the pipeline measured. |
| 30 | [`ROUND30_SCALED_COMPOSITE.md`](ROUND30_SCALED_COMPOSITE.md) | The round 24 record (the eight numbers `mkr_abi` answers and the three structs) generated from the same definition; the 0.5 composite measured and refused, with the rule table and the impulse response. |
| 31 | [`ROUND31_CAIRO_SURFACE.md`](ROUND31_CAIRO_SURFACE.md) | The frame buffer wrapped as a cairo surface, so the composite's copy and Form are gone and cairo keeps the 0.5 scale (450 frames, 0 differing digests); native supersampling as an opt-in scene key, measured against pure `aa: 2`. |
| 32 | [`ROUND32_FILTER_IN_MOTION.md`](ROUND32_FILTER_IN_MOTION.md) | The same filter question in motion at 1920x1080: 230 frame pairs, sign-flip rate 0.000, differing-pixel count autocorrelated 0.62-0.89, so the difference is stable and does not shimmer; the 1920x1080 half of the 900-frame record re-run at one head (450 frames, 0 differing digests); the project-level `path` and `aa` defaults a scene inherits. |
| 33 | [`ROUND33_RECORD_AUDIT.md`](ROUND33_RECORD_AUDIT.md) | The record audited against the tree: the eight notes and this index, every commit hash a note names, every test count re-run at its own commit (287 at the head), three millisecond figures re-measured, and every file, class, selector, offset and ABI number checked. No code changed; the record defects it found are fixed. |
| 34 | [`ROUND34_NEW_SCENES.md`](ROUND34_NEW_SCENES.md) | Eight new scenes on a new kit (`MK3DKit class>>rig`, 119,828 triangles in 15 parts), the whole measurement set re-run on them alone: native against pure at one sample (48 frames, 0 differing pixels, byte identical at both canvas sizes), the path and refusal each scene takes, ms per frame for both routes at 1920x1080 and 960x540, and the two filters at two samples on the heavy scene (2.9-7.7% of pixels, MAD 0.029-0.065, max step 65, zero sign flips, largest frame jump 26.1% of the mean). Three of the eight scenes never reach the native path, translucent parts are dropped by both depth paths, and 960x540 is not cheaper than 1920x1080 on either. |
| 35 | [`ROUND35_MIXED_ROUTE.md`](ROUND35_MIXED_ROUTE.md) | The per part fallback: `MK3DMixedRasterizer`, `mkr2_frame_into` (version 6), one depth buffer shared by both paths, 24 of 24 frames byte identical, scene 4 2.1x and scene 5 3.2x faster. |
| 36 | [`ROUND36_MINIMAL_LINES.md`](ROUND36_MINIMAL_LINES.md) | The render path measured and cut for the fewest lines: marshalling from 1,785 to 1,258 code lines, the path from 3,984 to 3,322 (-16.6%), the ABI record defined once. |
| 37 | [`ROUND37_GENERATED_KERNEL.md`](ROUND37_GENERATED_KERNEL.md) | The fill kernel defined once and generated, measured and dropped: it works and costs 3.9x the lines it replaces, so it is not in the tree; the trap in three costumes. |
| 38 | [`FRAME_GATE.md`](FRAME_GATE.md) (no `ROUND38_*.md`) | The frame gate itself - the 3D dump, the 2D stills, the package cut that builds an image without the package - the erd spec nobody had run, the fifth costume, and what the ten-package block costs: 26/26 frames identical, tsql failing on `#MKCodeTour`. |
| 39 | [`ROUND39_EXTRAS.md`](ROUND39_EXTRAS.md) | The 2D and gallery layer moved to `extras/`: 7 packages whole and 40 classes out of 3 that stayed, `src/` 267 -> 177 class files and 24,919/22,682 -> 18,798/16,961 nonblank/code, 26/26 frames, 5/5 job stills and 37/37 spec stills identical, 255 tests in the engine and 43 with the extras loaded. |

Round 27 shipped without a note; round 30 compiled one from its three commits, so every round from 25 on
now has a file and every file above is reachable from this table. Round 38's record is `FRAME_GATE.md`,
which is the document the round wrote; it has no `ROUND38_*.md` note of its own.

## 0b. What the engine baseline loads (after round 39)

Round 39 moved the 2D and gallery layer out of `BaselineOfMK` into `extras/` in the same repo. The
sections below this one describe the pre-refactor tree and are kept as the record; this table is the
build as it stands.

| Item | Before round 39 | After round 39 |
|---|---|---|
| Packages in `BaselineOfMK` | 19 + `BaselineOfMK` | 12 + `BaselineOfMK` |
| `src/` class files | 267 | 177 |
| `src/` nonblank / code lines | 24,919 / 22,682 | 18,798 / 16,961 |
| Engine suite | 298 tests, 0 failures, 0 errors | 255 tests, 0 failures, 0 errors |
| Extras suite (`MK-Extras-Tests`, needs `extras/`) | - | 43 tests, 0 failures, 0 errors |
| 3D gate | 26 frames | 26 of 26 identical |
| Shipped job (`MKSpecRenderJob`, sheet) | 5 stills | 5 of 5 identical |
| 2D spec gate (erd, tree, flow, tsql) | 37 stills | 37 of 37 identical |
| Gallery 2D gate (24 sections, 2 stills each) | 50 stills | 50 of 50 identical with `extras/` loaded |

What the baseline loads now: `MK-Core`, `MK-Layout` (9 of 12 classes), `MK-Visuals` (25 of 61 classes),
`MK-Mobjects`, `MK-Animation`, `MK-Native`, `MK-Render`, `MK-Toolkit-Base`, `MK-Toolkit-Code`,
`MK-Tech` (`MKDiagrams`, `MKDevVisuals`), `MK-Pipeline` and `MK-Tests`.

What moved to `extras/src/`: `MK-Characters`, `MK-Props`, `MK-Filters`, `MK-Director`, `MK-Audio`,
`MK-Script`, `MK-Toolkit-Widgets` (whole packages), `MK-Charts` (out of `MK-Tech`),
`MK-Layout-Gallery` (out of `MK-Layout`), `MK-Visuals-Gallery` (out of `MK-Visuals`), and
`MK-Extras-Tests`. `extras/README.md` is the per-package and per-class record with the exact line that
brings each one back.

## 0. Numbers

| Item | Count |
|---|---|
| Engine .cls files / lines | 15 files, 1,719 lines (36 classes, 224 methods) |
| Engine .st scripts / lines | 36 files, 934 lines |
| C backend binding (mkc/MKCharC.st) | 204 lines (C source is in the separate zip mkchar-0.1-src) |
| Toolkit mkt/*.cls (MKT) | 19 files, 54 classes, 521 methods |
| Toolkit lines incl. gallery | 3,783 (gallery file alone about 720) |
| Gallery sections | 54 numbered sections (1 to 54) plus a metrics test (99) |
| Third-party source copies kept for reference (src/) | 16 files |
| Backups folders | backups/mkt_r2 ... mkt_r12 (a few b-variants), engine versions as _v1/_v2 |
| Render format | 1920x1080, 20 fps, H.264, no audio in gallery |

Not done for this inventory: I did not re-render all 54 sections together after the last edits. Each section was rendered and looked at in the round that built it. Later edits (text-fit fix in round 7, tree label fix in round 12, notes fix in round 13) were re-rendered only for the sections they touched. A full regression render is the first next step (see section 6).

## 1. Engine core, director, characters, props, effects, C library

### 1.1 Core video engine (Montage Kit v14 base)
| Item | Where | Status | Notes |
|---|---|---|---|
| FFI to Cairo, Pango, PangoCairo, libav | ARCHITECTURE.md lists MKCairoLib, MKPangoLib, MKPangoCairoLib, MKAvLib; scripts mk_pango.st, mk_av.st, mk_native_*.st | DONE | Needs run.sh LD_PRELOAD of freetype, harfbuzz, fontconfig, cairo, or Arabic shows as boxes (CHANGELOG, Environment). |
| Script parse and scenes (Title, Quote, Claim, List) | mk_script.cls: MKText, MKWords, MKAlign, MKBackdrop, MKScene and 4 subclasses, MKScript, MKBuilder | DONE | Arabic text, word-timed reveal from narration word timings. |
| Render, encode, mux, QA, silence | mk_render.st, mk_enc.st, mk_dec.st, mk_mux.st, mk_qa.st, mk_silence.st | DONE | Chunked resumable render: mk_job.st + render_all.sh (one scene per job). Full v5 (324.5 s) takes about 6 min. |
| Scene fade and Ken Burns | mk_fx.st (MKFx) | DONE | 0.45 s fades, zoom 1.0 to 1.06. |
| TTS and voice build | mk_tts_defs.st, mk_tts_link.st, mk_voice_build*.st | PARTIAL | Present in the tree. I did not re-read or re-run these for this inventory. |
| ASR | ARCHITECTURE.md: whisper.cpp CLI, "to become FFI" | PARTIAL | CLI only. Whisper text is garbled on verses (DESIGN_DIRECTOR.md limit). |
| Lottie player | mk_lottie.cls (MKLottie) | PARTIAL | Linear keyframes, parent chains, rounded rects and ellipses, fill and emulated stroke, opacity. No expressions, masks, images or bezier easing. |

### 1.2 Characters
| Item | Where | Status | Notes |
|---|---|---|---|
| Character skeleton and renderer | mk_char.cls (MKChar, fromLottie:, robo, rim: outline and glow for dark characters) | DONE | |
| Procedural motion player | mk_charplayer.cls (MKCharPlayer): walk, point, nod, hop, idle, blink, word-timed cues | DONE | |
| Extra reactions | mk_charplayer_x.cls: cover, flinch, MKChar stubborn, straightened legs when still | DONE | |
| Meaning gestures | mk_gestures.cls (generated by gen_gestures.py, 2-link IK): chest, open, stop, weigh L/R, sorrow, cover, recoil, shrug, hips, cross, think, scratch, plead, plus front-view raise, receive, pointU, pointR, pointNU | DONE | Gesture table is data (1 method + table), generated. |
| People (side view) | mk_people.cls: narrator (thobe, beard, cap), skeptic (hoodie, headphones) | DONE | |
| Faceless front-facing people | mk_people2.cls: narratorF, doubterF | DONE | User rule: no mouth or face animation. None exists. |
| Original robot | MKChar robo | DONE | |

### 1.3 Director
| Item | Where | Status | Notes |
|---|---|---|---|
| MKDirector v1 to v3 | mk_director.cls, DESIGN_DIRECTOR.md | PARTIAL | Keyword rules (word to intent or prop), phrase beats, density limits, mood scaling, phrase track from cues.txt, meaning-to-gesture rules. Not built (per the design doc): emphasis from word duration, question-sentence rules, per-scene mood from the script, entrances chosen by scene. Keyword matching depends on whisper text. |
| Staged scenes | mk_propscene.st, mk_scene2.st (hand-authored staging per scene, MKSCENE=1, 2 or 4), mk_dirscene.st, mk_charscene.st, finish_props.sh, sheet2.sh | PARTIAL | Props are placed by hand per scene. Only v5 scenes 1, 2, 4 were staged. |

### 1.4 Props and effects (engine)
| Item | Where | Status |
|---|---|---|
| Props v1: fire, paradise, scale, question marks | mk_props.cls | DONE |
| Props v2: beam, book, wall, qrise, glow, check bubble | mk_props2.cls | DONE |
| Props v3: smoke, ripple, bolt | mk_props3.cls | DONE (superseded in part by v4) |
| Props v4 "effects arsenal": fire v2 (heat ramp, embers), smoke v2, god rays, burst, bolt v2 (branching, flash) | mk_props4.cls | DONE |
| Easings (Motion Canvas port) | mk_easing.cls (MKEasing: sine, quad, cubic, expo, back, elastic, bounce, thereAndBack) | DONE. Used by book (bounce), wall bricks (bounce), question marks (elastic). |

### 1.5 C library
| Item | Where | Status | Notes |
|---|---|---|---|
| libmkchar (character maths in C) | mkc/libmkchar.so, header and source in the separate zip /downloads/mkchar-0.1-src-4840535e.zip | PARTIAL | Pharo binding mkc/MKCharC.st and mk_charplayer_c.cls (MKCharPlayerC); director switch MKBACKEND=c in mk_dirscene.st. The binding header comment says it was written against the C header and not executed by its author. A fixed version exists in backups (MKCharC_fixed_v1.st), which suggests a later run, but I did not re-run it for this inventory. |

### 1.6 Known loss
- v15 to v22 features (MKBeats keyword poses, original mote drift, wrapped-title fix) were lost with an old workspace and are not recovered (CHANGELOG, Not recovered). Wrapped titles already wrap by Pango width.
- Third-party mascot.json is not in the repo license-wise; the tree has mkc/mascot.json (hyperframes asset). The user said license caution is not needed, but the CHANGELOG still says to fetch and check it.

## 2. General toolkit MKT, by round

Section numbers refer to the gallery: `MKT_SECTION=n ./run.sh mkt/mk_tk_gallery.st`. "Read" means the source file was fetched and read in that round. "Own" means my own design with no source. Round numbers follow the CHANGELOG headings. The section-to-round mapping for sections 10 to 33 is read off the gallery order and the CHANGELOG text (the gallery comments do not name rounds), so treat those exact boundaries as inferred.

### Round 1 (sections 1 to 7) - base
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Rate functions (Manim set) | MKRate class>>smooth:, rushInto:, thereAndBack: ... (17 selectors) | 6 | Own from memory of Manim (round 1 not read); verified in round 2 | DONE |
| Mobjects (polys, text incl. Arabic, groups) | MKMob class>>circle:, rect:h:, roundRect:h:r:, polygon:, line:to:, arrow:to:, text:size:, arText:size:, group: | 7 | Own, Manim-style API | DONE |
| Animations (Create, Uncreate, DrawBorderThenFill, Write, FadeIn/Out, Grow, SpiralIn, Shift, Rotate, ScaleTo, Recolor, Transform, Indicate, Wiggle, ApplyWave, ShowPassingFlash, Circumscribe, Flash, FocusOn) | MKAnim subclasses in mk_tk_anim.cls, started with MKAnim class>>on: | 1 to 5 | Manim designs from memory, corrected in round 2 | DONE |
| Timeline | MKTimeline>>play:at:, chain:at:, all:at:, sequence:gap:at:, laggedStart:lag:at:, delay:anim:at:, loop:of:at: | 5 | Own; Motion Canvas flow design | DONE |
| Constructors: regular, star, arc, brace, numberLine, axes, graph, table, arrangeRight/Down/Grid | mk_tk_lib.cls | 7, 8 | Own | DONE |

### Round 2 (sections 8, 9, plus fixes seen in 10, 11)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Full ease set (sine, quad, cubic, quart, quint, expo, circ, back, elastic, bounce) and smoothstep family, squish | MKRate class>>easeInSine: ... easeOutBounce:, smoothstep:, smootherstep:, squish:a:b:t: | 9 | Manim rate_functions.py (read) | DONE |
| Flex row and column | MKMob class>>flex:horizontal:gap:align:, row:gap:, column:gap: | 8 | Own, Motion Canvas flow idea | DONE |
| Labeled number line and axes, bar chart, pie chart | MKMob class>>labeledNumberLine:to:len:step:size:, labeledAxes:y:w:h:size:, barChart:labels:w:h:gap:, pieChart:r: | 8 | Own | PARTIAL (basic; later replaced in practice by MKTech3 charts) |
| Source-accuracy fixes (Indicate 1.2 and yellow, Wiggle, ShowPassingFlash, Circumscribe, Flash, FocusOn, DrawBorderThenFill) | MKIndicate, MKWiggle, MKShowPassingFlash, MKCircumscribe, MKFlash, MKFocusOn | 10, 11 (and 3, 4) | Manim rate_functions.py, indication.py, creation.py, animation.py; Motion Canvas chain/all/delay/sequence/loop.ts (all read) | DONE |

### Round 3 (sections 12 to 18)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Scene sequencing and transitions (slide, fade, zoomIn, zoomOut, slideIn, crossFade, wipe, iris) | MKShow>>add:secs:transition: | 15 | Motion Canvas transitions and interpolation (read); MoviePy fx (read) | DONE |
| Camera pan and zoom, fixed HUD | MKTimeline>>camera, addFixed: | 12 | Own | PARTIAL (camera does not affect overlay effects) |
| Trackers and updaters | MKTracker, MKTrackTo class>>tracker:from:to: | 13 | Own, Manim ValueTracker idea | DONE |
| TransformMatchingShapes | MKTimeline>>matchShapes:to:dur:at: | 14 | Own, Manim transform_matching_parts (read) | DONE |
| Particle systems (sparks, smoke, confetti, snow, rain, burst) | MKParticles class>>preset: | 16 | Own | DONE |
| Code block with tokenizer and colours, matrix mobject | MKMob class>>codeBlock:size:, matrix:size:gap:by: | 17 | Own | PARTIAL (simple tokenizer) |
| Text effects: Typewriter with caret, BounceIn, WaveText, TextLerp, glyph text | MKTypewriter, MKBounceIn, MKWaveText, MKTextLerp, MKMob class>>glyphText:size: | 18 | Motion Canvas textLerp (read); own | DONE |

### Round 4 (sections 19 to 22; file mk_tk_r5.cls)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Gradient glow, linear gradient | MKGfx class>>glow:r:col:k:on:, linearFrom:to:stops:rect:on: | 19 | Gizeh ColorGradient (read, MIT) | DONE |
| Light rays, lightning, ripples, waves | MKLight, MKLightning, MKRipples, MKWaves | 19, 20 | Own | DONE |
| Shadow, text wrap (Latin and Arabic) | MKMob>>shadow:blur:color:, wrapped:width:size:align: | 20, 22 | Own | DONE |
| Code diff | MKTimeline>>codeDiff:to:size:at:dur: | 21 | Own | DONE |

### Round 5 (sections 23 to 28; mk_tk_r6/r7/r8.cls)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Springs and CSS rates | MKRate class>>springAnime:, springBouncy:, springSoft:, springStiff:, springMC:, elasticAnime:, bounceAnime:, cssEase:, cssEaseInOut:, steps8:, cubicX1:y1:x2:y2:t: | 26 | anime.js index.js (read), Motion Canvas spring.ts (read) | DONE |
| Path motion, text on path, phase flow | MKFollowPath, MKPhaseFlow, MKMob class>>textAlong:size:points:closed:from:to: | 27 | Manim movement.py (read) | DONE |
| Intra-line code diff | MKTimeline>>codeDiffTokens:to:size:at:dur: | 28 | Own | DONE |
| Post filters: blur (tilt-shift), bloom, grade, vignette | MKPostFx class>>install:, hook in MKNRenderTool>>render:w:h:fps:to: | 23, 24, 25 | Own | DONE (whole-frame filters, see limits) |
| Code-explanation tour | MKCodeTour class>>on:lines:size:at:, MKKeys, MKPace | 29 | Motion Canvas Code.ts (read), Manim code_mobject.py (read), shiki-magic-move README (read) | DONE (user's favourite) |

### Round 6 (sections 29 to 33)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Debug walkthrough: scrolling view, evaluated value badges, squiggle, output panel, Arabic caption | MKCodeTour>>view:, squiggle:token:from:to:message:, panel:from:gap: | 30 | Own; ray.so ideas from DeepWiki page, not source | DONE |
| Before/after panes, tabs | MKCodeTour>>visibleFrom:to:, put: | 31, 32 | Own | DONE |
| Stagger (1D and grid) and filter masks | MKStagger class>>delays:from:amount:ease:, MKPostFx region masks | 33 | GSAP gsap-core.js distribute() idea (read; no code copied, GSAP licence) | DONE |

### Round 6 part 2 (sections 34 to 38; mk_tk_r9.cls, class MKTech)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Terminal window | MKTech class>>terminal:lines:at:size:start:cps:gap: | 34 | Own | DONE |
| File tree | MKTech class>>fileTree:entries:at:size:start:gap: | 34 | Own | DONE |
| Call stack, array cells, pointer, linked list | MKTech class>>stack:frames:at:width:size:push:pop:, cells:values:at:cell:start:gap:, pointer:label:at:color:, linked:values:at:cell:start:gap: | 35 | Own | DONE |
| Sequence diagram v1, JSON viewer | MKTech class>>sequence:actors:messages:at:width:height:start:gap: | 36 | Own | DONE (JSON viewer: shown in section 36; no separate selector found by my method scan, so I could not confirm its entry point) |
| Git graph, diff view | MKTech class>>git:commits:..., diff:old:new:at:size:start:gap: | 37 | Own; Mermaid git renderer NOT read at this round | DONE |
| Tidy tree and sorting bars | MKTech class>>treeLayout:root:, tree:children:root:at:dx:dy:start:gap:, bars:values:at:width:maxH: | 38 | Manim graph.py _tree_layout (read) | DONE |
| Shared helpers | MKTech class>>fade:tl:from:to:, label:size:color:at:, mono:size:color:at:, box:h:at:stroke:fill: | all | Own | DONE |

### Round 7 (sections 39 to 42; mk_tk_r10.cls, MKTech2) - plus the text-in-box fix
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Text centring by real glyph ink (user's fix) | MKMob>>fitAt:, fitScale: | all label users | Own, measured | DONE. Facts: Latin text is drawn about 1.10 x size above its anchor; Pango text (Arabic, mono) is 10 px right of centre. |
| Flowchart (rank layout, back edges, side lanes) | MKTech2 class>>flow:nodes:edges:at:size:start:gap: | 39, 45 | dagre.js (read: longestPath rank, barycenter order, nodesep 50, ranksep 50) | PARTIAL (no crossing minimisation beyond barycenter; long-edge routing added round 9) |
| State machine walk | MKTech2 class>>walk:nodes:info:from:gap: | 39 | Own | DONE |
| Sequence v2 (self calls, activation bars) | MKTech2 class>>sequence:actors:messages:at:width:height:start:gap: | 40 | Mermaid svgDraw.js (read) | DONE |
| Auto git graph with curved merges | MKTech2 class>>gitAuto:commits:at:dx:dy:start:gap: | 40 | Mermaid gitGraphRenderer.ts (read) | DONE |
| Table viewer, network layers, timeline | MKTech2 class>>table:rows:at:colW:size:start:gap:highlight:, layers:names:notes:at:width:size:start:gap:, timeline:milestones:at:width:start:gap: | 41, 42 | Own | DONE |
| Rounded shapes, path, chip | MKTech2 class>>rounded:radius:, path:pts:color:width:head:from:, chip:text:size:color:stroke:fill:at:from:to: | 39 to 42 | Own | DONE |

### Round 8 (sections 43, 44; mk_tk_r11.cls, MKTech3)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Nice ticks, axes, function plot | MKTech3 class>>niceTicks:to:count:, axes:x:y:at:size:count:start:, plot:map:fn:x:color:start:dur: | 43 | d3-array ticks.js (read) | DONE |
| Brace, number badge, underline | MKTech3 class>>brace:from:to:depth:side:color:label:size:start:, badge:number:at:color:start:, underline:from:to:color:start: | 43 | Manim brace.py (read; own quadratic curves) | DONE |
| Bar chart, bullets (Arabic right aligned) | MKTech3 class>>barChart:values:labels:at:size:start:, bullets:items:at:width:size:start:gap: | 44 | Own | DONE |
| Force layout and network | MKTech3 class>>forceLayout:edges:radius:, network:labels:edges:at:radius:start:gap: | 44 | d3-force simulation.js (read; simplified forces) | PARTIAL (no collision or link-strength tuning) |

### Round 9 (sections 45 to 47; mk_tk_r12.cls, MKTech4)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Grid points, flex positions | MKTech4 class>>gridPoints:cols:cell:gap:at:, flexXs:in:gap:justify:at: | 46 | Manim mobject.py arrange_in_grid (read); Motion Canvas Layout.ts (read, CSS flex semantics, my maths) | DONE |
| Card, counter, progress bar | MKTech4 class>>card:title:body:at:size:start:, counter:to:at:size:color:start:dur:suffix:, progress:at:width:value:start:dur: | 46, 47 | Own | DONE |
| Donut | MKTech4 class>>donut:values:labels:at:outer:inner:start:gap: | 47 | d3-shape pie.js (read) | DONE |
| Line tracker, hard-cut show | MKTech4 class>>lineTracker:map:fn:x:color:start:dur:, show:tl:from:to: | 47 | Own | DONE |
| Fixes: bar chart without index ticks, edges following nodes, long-edge routing | MKTech3>>axes ... showX:, forceLayout ... every:, MKTech2>>flow | 45, 46 | Own | DONE |

### Round 10 (sections 48, 49; mk_tk_r13.cls, MKTech5)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Wipe, iris | MKTech5 class>>wipe:dir:at:dur:color:, iris:at:dur:color: | 48 | Remotion wipe.tsx, slide.tsx (read) | PARTIAL (full-frame cover panels, not real clipping of scene content) |
| Title card, lower third, token fly | MKTech5 class>>titleCard:title:sub:at:start:, lowerThird:name:role:at:start:dur:, tokenFly:text:size:from:to:color:start:dur: | 49 | Own | DONE |
| Equation (text, fractions) | MKTech5 class>>equation:parts:at:size:start:gap: | 49 | Own; Manim tex mobjects not read | PARTIAL |

### Round 11 (sections 50, 51; mk_tk_r13.cls)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Real push-slide (moves both scenes) | MKTech5 class>>pushSlide:out:in:dir:at:dur: | 50 | Remotion slide.tsx, linear-timing.ts (read) | DONE (moves only the mobs you list) |
| Cross-fade between scenes | MKTech5 class>>crossFade:out:in:at:dur: | 50 | Remotion fade.tsx (read) | DONE (incoming mobs must have no other opacity keys) |
| Equation superscript and subscript | MKTech5 class>>equation:parts: with {base. #sup. script} | 51 | Own | PARTIAL (one script per base, no roots or brackets) |
| Matrix with brackets and ringed cell | MKTech5 class>>matrix:rows:at:cell:size:start:gap:hl: | 51 | Manim matrix.py (read) | DONE |
| Probability tree (2 levels, path products) | MKTech5 class>>probTree:root:branches:at:dx:dy:start:gap: | 51 | Own | PARTIAL (fixed at 2 levels). Branch labels moved off the lines in round 12 (edgeLabelFrom:to:). |

### Round 12 (section 52; mk_tk_r14.cls, MKTech6)
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Number line with ticks, labels, tip | MKTech6 class>>numberLine:lo:hi:at:len:step:major:start: | 52 | Manim number_line.py (read) | DONE (horizontal only) |
| Open and closed intervals | MKTech6 class>>interval:on:from:to:openLo:openHi:y:color:label:start: | 52 | Own | DONE |
| Venn diagram | MKTech6 class>>venn:sets:notes:start:gap: | 52 | Own | PARTIAL (explicit centres, not area-proportional) |
| Matrix times vector, step by step | MKTech6 class>>matVec:rows:vec:at:start:gap: | 52 | Own (matrix layout from Manim matrix.py, round 11) | PARTIAL (matrix times vector only) |

### Round 13 (sections 53, 54; mk_tk_r15.cls, MKTech7) - built, never reported before the stop
| Tool | Entry point | Section | Source | Status |
|---|---|---|---|---|
| Spreadsheet grid, formula bar, range boxes, filled results | MKTech7 class>>sheet:data:at:cell:size:start:, formulaBar:text:at:w:start:until:, rangeBox:sheet:from:to:color:start:until:, cellAt:sheet:row:col:text:color:start: | 53 | Manim table.py (read, layout idea) | PARTIAL (checked in two full-frame views; no close-up sheet; no formula parsing, formulas are plain text you write) |
| Algebra solving chain with notes | MKTech7 class>>solveChain:steps:at:size:start:gap: | 53 | Own | PARTIAL (notes position fixed after a first render clipped them; rechecked once) |
| Scene stitcher (push and fade, chained) | MKTech7 class>>stitch:scenes:kinds:hold:dur:start: | 54 | Remotion TransitionSeries.tsx (read, overlap timing) | DONE (push and mid-fade frames checked) |

## 3. Sources

### 3.1 Actually read (fetched and read in a round)
| Source | Round | Licence note |
|---|---|---|
| Manim: rate_functions.py, indication.py, creation.py, animation.py, composition, fading, growing, transform_matching_parts | 2, 3 | MIT, (c) 2018 3Blue1Brown LLC / Manim Community |
| Manim: movement.py, code_mobject.py, graph.py (tree layout), mobject.py (arrange_in_grid), brace.py, matrix.py, number_line.py, table.py | 5 to 13 | MIT |
| Motion Canvas: flow chain/all/delay/sequence/loop.ts, transitions, interpolationFunctions.ts, timingFunctions.ts, spring.ts, Code.ts, Layout.ts, examples quickstart.tsx | 2 to 12 | MIT, (c) 2022 Motion Canvas |
| MoviePy fx (SlideIn, CrossFadeIn, Blink, Rotate, MirrorX) | 3 | MIT, (c) Zulko |
| Gizeh gizeh.py (ColorGradient, star, ellipse) | 4 | MIT, (c) Zulko |
| anime.js v3.2.2 src/index.js (spring, elastic, bounce, bezier) | 5 | MIT, (c) Julian Garnier |
| shiki-magic-move README | 5 | idea only |
| GSAP gsap-core.js (distribute) | 6 | GSAP "standard license": no code copied, own implementation |
| dagre.js; mermaid gitGraphRenderer.ts and sequence svgDraw.js | 7 | MIT (ideas ported by hand, no JS run) |
| d3-array ticks.js; d3-force simulation.js; d3-shape pie.js | 8, 9 | ISC / BSD-style, ideas only |
| Remotion: slide.tsx, wipe.tsx, fade.tsx, linear-timing.ts, TransitionSeries.tsx | 10, 11, 13 | Remotion licence (source-available; ideas only, no code copied) |
| easings.net via Motion Canvas timingFunctions comment | engine | formulas |

NOTICE holds the MIT text for Manim and Motion Canvas and per-round notes. The user said licence caution is not needed; the notes are kept anyway.

### 3.2 NOT read (named in reports as not read)
- Motion Canvas example scenes other than quickstart.tsx (tweening.tsx does not exist at the path I tried).
- graphviz and Mermaid flowchart/layout renderers.
- Manim tex mobjects (so equations are my own layout, not LaTeX).
- ray.so source files (only a DeepWiki summary page).
- Any Remotion code beyond the transitions package files listed above.
- For the engine: the whisper.cpp, Lottie spec and Pango docs were not re-read for this inventory.

## 4. Known limits and bugs by area

- Camera and post filters: the camera does not affect overlay effects; post filters (blur, bloom, grade, vignette) apply to the whole frame unless masked by a rectangle.
- Text: Pango text has no true alpha (fades are approximated); Latin vs Pango anchors differ by 1.10 x size and 10 px (handled in fitAt:, so only labels made through MKTech label:/mono: are centred correctly; raw MKMob text is not).
- Transitions (MKShow wipe, iris): full-frame cover panels, not true clipping. pushSlide, crossFade and stitch only move or fade the mobs you pass in; fixed-layer items do not move; crossFade/stitch need incoming mobs without their own opacity keys.
- Equation: one superscript or subscript per base, no roots, no brackets, fractions one level, no LaTeX.
- Matrix: no determinant; matVec is matrix times vector only; no matrix times matrix.
- Probability tree: fixed at 2 levels.
- Venn: explicit centres, not proportional; 2 or 3 sets in practice (only 2 shown).
- Number line: horizontal only.
- Flowchart: dagre ideas only; crossings are reduced by barycenter, not minimised; long edges use side lanes.
- Force layout: simplified forces; network edges follow nodes by per-snapshot segments (not smooth curves).
- Spreadsheet: no formula engine; values and results are written by the caller. Sheet grid has a one-pixel artifact at the bottom-right corner (seen in section 53 frames).
- Venn digits and mono text use mono letter spacing, so "4 6 8" looks spaced out.
- Heavy sections (33) take over 110 s per render; use MKT_FPS for a check render. Parallel Pharo runs collide, so render one section at a time.
- Environment: Pharo 14 does not run the sources; Pharo 12 only. Scripts must end with `Smalltalk snapshot: false andQuit: true.`.
- Engine: director depends on whisper text (garbled on verses); props placed by hand per scene; Lottie player has no expressions or masks; the C backend run status is unverified here; v15 to v22 features lost.
- Validation: no automatic test suite. "DONE" means rendered and viewed in the round that built it. No full-gallery regression render after the last edits.

## 5. File and zip map; how to run

### Zips in /downloads
| File | Contents |
|---|---|
| mk_pharo_src_v14plus.zip (final, attached) | NOTICE, CHANGELOG.md, all root *.cls and *.st, mkt/ (toolkit and gallery), run.sh |
| montage_pharo_v14-77f1be5a-e3259c97.zip | original v14 base |
| mkchar-0.1-src-4840535e.zip | C library source for libmkchar |
| montage_python_v1_legacy-639d0717-ef2fb44e.zip | legacy Python version |

### Folder /downloads/pharo
- run.sh: launches Pharo 12 headless with the font preloads. Use `./run.sh FILE.st`.
- mkt/: mk_tk_rate, mob, lib, anim, timeline, ext, r3 to r15 (.cls) and mk_tk_gallery.st. Load order in the gallery: rate, mob, lib, anim, timeline, ext, r3 ... r15.
- mkc/: MKCharC.st, libmkchar.so, mascot.json.
- v5/: cues.txt, bounds.json, gen.py, mkspecs.py (the narrated video project data).
- src/: third-party source copies used for reference only.
- backups/: dated copies (mkt_r2 ... mkt_r12) and engine v1/v2 files. Round 13 backup is made after this inventory (backups/mkt_r13).
- ARCHITECTURE.md, DESIGN_CHARACTER_ENGINE.md, DESIGN_DIRECTOR.md, CHANGELOG.md, NOTICE.
- out/: renders (gallery sections mkt_gallery_sN.mp4, round videos, contact sheets). Not in the zip.

### Run one gallery section
```
cd /downloads/pharo
MKT_SECTION=52 ./run.sh mkt/mk_tk_gallery.st      # writes out/mkt_gallery_s52.mp4
MKT_SECTION=52 MKT_FPS=8 MKT_OUT=/tmp/check.mp4 ./run.sh mkt/mk_tk_gallery.st   # quick check render
```
Success prints `DONE <path>`, failure prints `ERR <message>` and a stack. Render one section at a time. Join sections with ffmpeg concat (libx264 crf 25, no audio).

### Using a tool in your own script
Load the files in the gallery order, build a timeline, call the tool, then render. Example from section 52:
```
T6 := Smalltalk globals at: #MKTech6.
nl := T6 numberLine: tl lo: -4 hi: 6 at: 480@330 len: 760 step: 0.5 major: 1 start: 0.3.
T6 interval: tl on: nl from: -3 to: 2 openLo: false openHi: true y: 330 color: blue label: '[-3, 2)' start: 1.0.
```

## 6. Suggested next steps, ranked

1. Full regression render of sections 1 to 54 with a contact sheet (about 60 to 90 minutes of render time) to catch breakage from later edits. DONE-status above is per-round, not current.
2. Close-up text check of sections 53 and 54 (round 13 was not through the close-up sheet step).
3. A single "explainer template" script: title card, 3 content scenes with stitch, lower third, outro, driven by one data table. It ties the existing tools into the actual deliverable.
4. Real clipping for wipe and iris (clip the scene instead of a cover panel).
5. Equation v2: roots, brackets, multi-level fractions, aligned multi-line derivations.
6. Matrix times matrix step-through and determinant; Venn with 3 sets and proportional areas.
7. Run and verify the C backend (libmkchar) end to end, then decide whether to keep both backends.
8. Automated check: render every section at low fps and fail if a frame is blank or a label overlaps its box edge.
9. Read the Motion Canvas example scenes and the Manim tex mobject source, the two items reported as not read for several rounds.
10. Recover the lost v15 to v22 engine features (MKBeats poses, mote drift) if still wanted.

## Appendix A. Per-file class and method counts (script output)
| File | Lines | Methods |
|---|---|---|
| mkt/mk_tk_anim.cls | 332 | 76 |
| mkt/mk_tk_ext.cls | 168 | 35 |
| mkt/mk_tk_lib.cls | 132 | 26 |
| mkt/mk_tk_mob.cls | 342 | 78 |
| mkt/mk_tk_r10.cls | 210 | 13 |
| mkt/mk_tk_r11.cls | 135 | 13 |
| mkt/mk_tk_r12.cls | 81 | 8 |
| mkt/mk_tk_r13.cls | 125 | 11 |
| mkt/mk_tk_r14.cls | 78 | 7 |
| mkt/mk_tk_r15.cls | 70 | 7 |
| mkt/mk_tk_r3.cls | 75 | 14 |
| mkt/mk_tk_r4.cls | 241 | 33 |
| mkt/mk_tk_r5.cls | 180 | 25 |
| mkt/mk_tk_r6.cls | 197 | 25 |
| mkt/mk_tk_r7.cls | 171 | 13 |
| mkt/mk_tk_r8.cls | 188 | 28 |
| mkt/mk_tk_r9.cls | 198 | 18 |
| mkt/mk_tk_rate.cls | 64 | 17 |
| mkt/mk_tk_timeline.cls | 97 | 20 |
| mk_char.cls | 156 | 19 |
| mk_charplayer.cls | 197 | 21 |
| mk_charplayer_c.cls | 70 | 6 |
| mk_charplayer_x.cls | 65 | 7 |
| mk_director.cls | 144 | 19 |
| mk_easing.cls | 52 | 12 |
| mk_gestures.cls | 114 | 4 |
| mk_lottie.cls | 133 | 14 |
| mk_people.cls | 73 | 3 |
| mk_people2.cls | 80 | 3 |
| mk_props.cls | 163 | 20 |
| mk_props2.cls | 88 | 9 |
| mk_props3.cls | 40 | 5 |
| mk_props4.cls | 93 | 7 |
| mk_script.cls | 266 | 39 |

Total methods across all .cls files: 655 (521 toolkit per marker count, the rest engine; marker counting differs slightly from the method scan).
