# MK - Montage Kit

A Pharo 12 video engine and toolkit for technical and educational explainer videos. Scenes are built from mobjects (shapes, text, code, diagrams), animated on a timeline with Manim-style rate functions, and rendered to mp4 through Cairo, Pango and an ffmpeg-side native library. No mouth or face animation, by design.

Status: working prototype. All 55 gallery sections (1-54, 99) render from this repo in a fresh Pharo 12 image (docs/REGRESSION.md). 115 SUnit tests pass.

> Everything in the Usage section below was run in this repo unless it says **untested**.

## Requirements (what was actually used)
- Pharo 12, 64-bit VM and image (`pharo`, `Pharo.image`, `Pharo.changes`, `*.sources` in one folder). Pharo 14 does not work.
- Linux x86_64. System libraries Cairo (`libcairo.so.2`), Pango, FreeType (`libfreetype.so.6`), HarfBuzz (`libharfbuzz.so.0`), Fontconfig (`libfontconfig.so.1`). `scripts/fresh.sh` preloads these four from `/lib/x86_64-linux-gnu`; change the paths in that script if your distro differs.
- `ffmpeg` on the PATH for frame extraction (used below with `ffmpeg -ss ... -frames:v 1`). The renderer itself uses the native library bound in MK-Native; how that library is provided on a fresh machine is **not verified** outside the original workstation.
- Not needed to run the gallery or tests: Python (only for maintainer scripts), Whisper/TTS tools.

## Usage

All commands run from the repo root. `PHARO_DIR` must point to the folder that holds the Pharo 12 VM and image (default `/downloads/pharo`). `scripts/fresh.sh` copies the image to a temp folder for every run, so your image is never changed.

### 1. Load into an image
Headless check (loads the baseline and prints `MK-LOADED`):
```
PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st
```
Inside a running Pharo 12 image (the same Metacello call the script uses; the `tonel://` path form was run headless, the Iceberg/GUI route was not):
```smalltalk
Metacello new
	baseline: 'MK';
	repository: 'tonel:///ABSOLUTE/PATH/TO/mk-repo/src';
	load.
```
**Untested:** `repository: 'github://USER/REPO:main/src'` (the repo has not been pushed).
Groups: `load: 'Core'` (engine and toolkit only) or default (Core plus Tests); group loading with `load: 'Core'` itself was not run separately.

### 2. Run the tests
```
scripts/fresh.sh scripts/run_tests.st
```
Prints `TESTS 32 failures 0 errors 0`.

### 3. Build and render your own scene
`examples/hello.st` makes a title and a circle that draws itself, and renders 4 s at 1280x720:
```
scripts/fresh.sh scripts/load_repo.st examples/hello.st
```
Output `out/hello.mp4` (the loader and the example are two files given to one Pharo run). A frame is in docs/hello.png. The core of it:
```smalltalk
tl := MKTimeline new.
title := MKToolkit label: 'Hello MK' size: 80 color: Color white at: 640 @ 120.
tl add: title.
MKToolkit fade: title tl: tl from: 0 to: nil.            "visible from 0 s on"
c := MKMob circle: 90. c at: 640 @ 420. c stroke: Color white. tl add: c.
tl play: ((MKCreate on: c) dur: 1.8; rate: #outCubic:; yourself) at: 0.8.
MKNRenderTool new render: { tl sceneSeconds: 4 } w: 1280 h: 720 fps: 20 to: 'out/hello.mp4'.
```
Other animations to try: MKFadeIn, MKFadeOut, MKGrow, MKShift, MKRotate, MKTransform, MKWrite, MKTypewriter (see docs/packages/MK-Animation.md). Technical visuals (terminal, trees, stacks, flowcharts, charts, transitions) are class-side builders on MKDevVisuals, MKDiagrams, MKCharts, MKWidgets, MKTransitions, MKMathVisuals, MKSheets; the best working examples of each are the gallery sections in `gallery/mk_gallery.st`.

The **script/director path** (MKScript parse, MKBuilder, MKDirector with characters, narration word timings) loads, but it was not exercised from this repo, so no verified command is given. It needs narration audio and word timing files that are not in the repo.

### 3b. Fluent builders for technical visuals
```
scripts/fresh.sh scripts/load_repo.st examples/authoring.st      # out/authoring.mp4 (frame: docs/authoring.png)
```
```smalltalk
(MKTerminalVisual on: tl)
	lines: #('$ npm test' 'PASS'); at: 90 @ 230; size: 36; cps: 24; gap: 0.5;
	build.                                  "start: defaults to 0"
```
Old calls such as `MKDevVisuals terminal: tl lines: ...` still work. Full guide: docs/AUTHORING.md.

### 3c. Narrated scene DSL
```
scripts/fresh.sh scripts/load_repo.st examples/narrated_dsl.st   # out/narrated_dsl.mp4, 3 scenes, uses examples/fixtures
```
`MKNarratedVideo new title:sub:says:; list:items:says:; quote:source:says:; wordTimings:; total:; renderTo:fps:` (see docs/AUTHORING.md). Character scenes (MKDirector) are not covered.

### 4. Rate functions and layouts as objects
```
scripts/fresh.sh scripts/load_repo.st examples/rates_layouts.st
```
Prints, for example, `outBounce(0.5)=0.765625`, `flex=#(50 300 550)`, `ticks=#(0 2 4 6 8 10)`:
```smalltalk
f := MKRateFunction named: #outBounce:.            "named curve"
g := (MKRateFunction named: #inSine:) reversed.    "mirrored curve"
h := MKRateFunction linear then: f.                "composition"
f value: 0.5.
(MKFlexLayout widths: #(100 100 100) total: 600 gap: 0 justify: #between origin: 0) compute.
(MKGridLayout count: 4 cols: 2 cell: #(100 50) gap: #(10 10) origin: 0 @ 0) compute.
(MKRankLayout ids: #(1 2 3) edges: #(#(1 2) #(2 3))) compute first.
```
An animation takes either form: `anim rate: #outCubic:` or `anim rate: f`.

### 5. Render a gallery section (video, then a PNG)
```
MK_SECTION=9 scripts/fresh.sh gallery/mk_gallery.st                 # prints DONE .../out/gallery_s9.mp4
ffmpeg -ss 5 -i out/gallery_s9.mp4 -frames:v 1 out/gallery_s9.png    # one frame as PNG
```
Env: `MK_SECTION` (1-54, 99), `MKT_FPS` (default 20, lower is faster for checks), `MKT_OUT` (output file). Output is 1920x1080.

### 6. Regression (all sections)
```
scripts/run_gallery.sh            # sections 1..54 and 99, one at a time
scripts/run_gallery.sh 9 38 39    # chosen sections
```
Each line reads `section N: DONE <path>` or `ERR ...`. Never run two Pharo renders at once. The full run took about 12 minutes, section 33 alone more than 100 s.

## File tree (annotated)
```
mk-repo/
  README.md            this file
  ARCHITECTURE.md      class diagram (mermaid), object design, known gaps
  CHANGELOG.md         refactor and redesign history
  NOTICE               third-party notices (MIT texts, what was read)
  LICENSE.md           licence placeholder: own-code licence not chosen yet
  src/                 Tonel sources, one folder per Pharo package
    BaselineOfMK/        Metacello baseline
    MK-Animation/         Animation classes (MKAnim and subclasses), keyframes, timeline and show composition
    MK-Audio/             Silence trimming and Edge TTS wrapper (TTS wrapper not verified)
    MK-Characters/        Character engine and Lottie player
    MK-Core/              Pure maths and timing: MKRate curves, MKRateFunction objects, stagger, pace, path utilities, tracker
    MK-Director/          MKDirector: shot-level scene direction
    MK-Filters/           Post filters (blur, bloom, grading, vignette) and frame effects
    MK-Mobjects/          Mobject tree (MKMob), state, graphics helpers and light/particle effect objects
    MK-Native/            FFI bindings to Cairo, Pango and the Av (ffmpeg-side) library
    MK-Props/             Prop classes for scenes (MKProp subclasses)
    MK-Render/            Render pipeline: canvas, scene, render tool, encoder, mux and QA probes
    MK-Script/            Script, builder, text, scene classes and the Arabic video scene collection
    MK-Tech/              Technical visuals: dev visuals (terminal, trees, stacks, git, diff), diagrams (flowchart, sequence), charts
    MK-Toolkit-Base/      MKToolkit: abstract base with shared helpers for the class-side toolkits
    MK-Toolkit-Code/      MKCodeTour: pace-tuned code explanation (selection, diff, magic move)
    MK-Toolkit-Widgets/   Widgets (flex, grid, number line), transitions, math visuals (equations, matrices, probability trees), sheets
    MK-Layout/            Layout strategy objects: flex, grid, tree, rank, force
    MK-Pipeline/          Spec -> video: MKErdModel, MKSqlSchemaImporter, MKAutoTiming, MKSceneTemplate and its scene kinds, MKVideoSpec
    MK-Visuals/           MKVisual and 57 fluent builders (MKTerminalVisual ...; terminal, bullets, barChart, flow, tree, equation, stack, table, sequence, plot, git, diff, walk, venn, gitAuto, diagram sequence, chartAxes, badge, underline, counter, progress, card, donut, lineTracker are small objects with defaults), one per toolkit visual
    MK-Tests/             SUnit tests (rates, pace, layouts, diff, smoke)
  gallery/
    mk_gallery.st      the gallery: 55 sections that exercise every toolkit family
  examples/
    hello.st             minimal scene, renders out/hello.mp4
    rates_layouts.st     rate function and layout objects, prints values
    authoring.st         fluent builders: terminal, bar chart, bullets; renders out/authoring.mp4
  scripts/
    fresh.sh             run a script in a throw-away copy of the Pharo 12 image
    fresh_snap.sh        same, but from the preloaded image (no package load, ~0.25 s startup)
    build_snapshot.sh    build that preloaded image; save_repo.st loads the baseline and saves it
    spec_serve.st        keep-warm render worker: serves jobs from a queue directory until idle
    spec_worker.st       one scene or still job, driven by environment variables
    spec_render.py       cached scene renderer: sheet, preview, full; reuses the warm worker
    validate_spec.sh     pre-render check of a spec file, nonzero exit when invalid
    test_spec_render.py  unit tests for the cache key and canonical form
    load_repo.st         load the baseline from src/ (Metacello, tonel://)
    run_tests.st         load and run MK-Tests
    spec_video.st        render any spec file (MK_SPEC=...), model or not
    erd_video.st         one call from DDL to video: reads the SQL, writes an editable spec file, renders it
    measure_repetition.py  counts the authoring boilerplate in the video scripts
    run_gallery.sh       render gallery sections one at a time
    export_tonel.st, load_sources.st, gen_metadata.py, metadata.st
                         maintainer history: produced src/ from the old .cls/.st
                         files (not in this repo); not needed to use it
  docs/
    packages/            one table per package: class, superclass, purpose
    INVENTORY.md         pre-refactor inventory of tools, sources read/not read, limits
    REGRESSION.md        last regression result and pixel comparison
    regression_sheet.png one mid-frame per gallery section
    narrated.st / narrated_dsl.st   narrated scene decks (plain MKBuilder, and the DSL)
    tsql_review.st, flow_labels.st   T-SQL explainer video and the flow label example
    tsql/                original.sql, corrected.sql, check_output.txt, verification_log.txt (SQL Server 2019 run)
    fixtures/            script.txt and words.txt (made-up narration fixtures)
    hello.png            frame of examples/hello.st
    TECH_VERIFY.md       how SQL Server 2019 was run once in a chroot to check the T-SQL video (as reported, not a tested script)
    AUTHORING.md         authoring guide for the builder objects
    AUTHORING_COST.md    measured authoring repetition and what round 8b removes
    authoring.png        frame of examples/authoring.st
  contrib/MKCharC.st   C character backend source, unverified, not in the baseline
  out/                 render output (not committed)
```

## Packages
- **MK-Animation** (31 classes): Animation classes (MKAnim and subclasses), keyframes, timeline and show composition.
- **MK-Audio** (2 classes): Silence trimming and Edge TTS wrapper (TTS wrapper not verified).
- **MK-Characters** (4 classes): Character engine and Lottie player. No mouth or face animation by design.
- **MK-Core** (10 classes): Pure maths and timing: MKRate curves, MKRateFunction objects, stagger, pace, path utilities, tracker. No drawing.
- **MK-Director** (1 classes): MKDirector: shot-level scene direction.
- **MK-Filters** (2 classes): Post filters (blur, bloom, grading, vignette) and frame effects.
- **MK-Layout** (6 classes): Layout strategy objects (MKLayout subclasses): flex, grid, tree, rank, force.
- **MK-Mobjects** (8 classes): Mobject tree (MKMob), state, graphics helpers and light/particle effect objects.
- **MK-Native** (7 classes): FFI bindings to Cairo, Pango and the Av (ffmpeg-side) library. Needs system libraries.
- **MK-Props** (19 classes): Prop classes for scenes (MKProp subclasses).
- **MK-Render** (10 classes): Render pipeline: canvas, scene, render tool, encoder, mux and QA probes.
- **MK-Script** (12 classes): Script, builder, text, scene classes and the Arabic video scene collection.
- **MK-Tech** (3 classes): Technical visuals: dev visuals (terminal, trees, stacks, git, diff), diagrams (flowchart, sequence), charts.
- **MK-Pipeline** (21 classes): ER model from SQL, auto timing, scene templates (ER and generic: codeTour, diff, flow, table, terminal, title, outro) and the video spec (spec -> video).
- **MK-Tests** (11 classes): SUnit tests.
- **MK-Toolkit-Base** (1 classes): MKToolkit: abstract base with shared helpers for the class-side toolkits.
- **MK-Toolkit-Code** (1 classes): MKCodeTour: pace-tuned code explanation (selection, diff, magic move).
- **MK-Toolkit-Widgets** (4 classes): Widgets (flex, grid, number line), transitions, math visuals (equations, matrices, probability trees), sheets.

## Licence
See LICENSE.md and NOTICE. The licence of the project's own code has not been chosen yet.

## ملخص بالعربية
MK أداة بايثارو (Pharo 12) لصناعة فيديوهات الشرح التقني والتعليمي. التحميل: `scripts/load_repo.st` أو Metacello من `src/`. التشغيل: `examples/hello.st` لمشهد بسيط، و`gallery/mk_gallery.st` للمعرض (55 قسماً)، و`scripts/run_tests.st` للاختبارات. كل ما في هذا الملف جُرّب عدا ما كُتب عليه "untested" (التحميل من github).

## Check a video spec before rendering

```sh
scripts/validate_spec.sh examples/cpp/cpp_review_spec.json
# deliberately invalid, returns nonzero:
scripts/validate_spec.sh examples/cpp/cpp_review_spec_broken.json
# render using the same shared runner:
MK_SPEC=examples/cpp/cpp_review_spec.json scripts/fresh.sh scripts/load_repo.st scripts/spec_video.st
```

Errors/warnings have a scene index and field path. The report includes milliseconds for validation, whole-command wall time (fresh Pharo image and loading included), video length/frame count, and estimated rendering seconds. The estimate is machine-specific, not a deadline. See `examples/cpp/README.md` for compiler provenance and honest limits.

Fast spec iteration (generic scenes): `python3 scripts/spec_render.py path.json --mode sheet` draws a contact sheet directly; `--mode preview --scene 5` makes a low-resolution single-scene preview; `--mode full` uses per-scene cache and stream-copy concatenation. `--jobs 2` enables isolated parallel images, subject to available CPU/memory. The render worker is kept warm between commands: it is reused while it is alive, keyed by the source hash and by render scale, and stops after 15 idle minutes (`MK_WORKER_STOP=1` stops it at the end of a run). Detailed commands and limits: docs/AUTHORING.md.
