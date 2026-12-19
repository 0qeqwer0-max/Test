# Authoring guide

Round 1 of the authoring redesign. Every toolkit visual that used to be one large class-side method with a long keyword list is now a **builder object** (package MK-Visuals, subclass of `MKVisual`). The old class-side calls still work and delegate to the builders, so existing scripts and the gallery are unchanged.

## The pattern
```smalltalk
end := (MKTerminalVisual on: tl)
	lines: { '$ npm test'. 'running 3 suites...'. 'PASS  src/math.test.js'. 'FAIL  src/list.test.js' };
	at: 90 @ 230; size: 36; start: 0.6; cps: 24; gap: 0.5;
	build.
```
- `on: timeline` starts a builder. One setter per parameter, named after the old keyword (`lines:`, `at:`, `size:`, `start:`, `gap:` ...). `build` runs it and answers what the old method answered (usually the end time in seconds).
- `start:` defaults to 0. All other parameters are required: a missing one raises an error naming the parameter and the builder.
- Parameters are values in a dictionary (`args`), so a configured builder can be kept and reused: `copyWith: { #items -> ... } asDictionary` answers a new builder with changed parameters and leaves the original untouched.
- Equivalent old call: `MKDevVisuals terminal: tl lines: ... at: ... size: ... start: ... cps: ... gap: ...`.
- Extending: subclass a builder and override `build` (or a helper). Messages a builder does not understand are forwarded to its home toolkit class (`MKTerminalVisual home` answers `MKDevVisuals`), which is how the original code runs unchanged.

## Verified example
`examples/authoring.st` (run: `scripts/fresh.sh scripts/load_repo.st examples/authoring.st`) writes a terminal, a bar chart and three bullets in the fluent style and renders `out/authoring.mp4`. A frame is in docs/authoring.png.

## Builders (57, plus MKErdVisual)
- **MKCharts**: MKAxesVisual, MKBadgeVisual, MKBarChartVisual, MKBraceVisual, MKBulletsVisual, MKChartAxesVisual, MKNetworkVisual, MKPlotVisual, MKUnderlineVisual
- **MKDevVisuals**: MKBarsVisual, MKCellsVisual, MKDiffVisual, MKFileTreeVisual, MKGitVisual, MKLinkedVisual, MKPointerVisual, MKRowBarVisual, MKSequenceVisual, MKStackVisual, MKTerminalVisual, MKTreeVisual
- **MKDiagrams**: MKChipVisual, MKDiagramSequenceVisual, MKFlowVisual, MKGitAutoVisual, MKLayersVisual, MKPathVisual, MKTableVisual, MKTimelineVisual, MKWalkVisual
- **MKMathVisuals**: MKBracketsVisual, MKEquationVisual, MKIntervalVisual, MKMatVecVisual, MKMatrixBlockVisual, MKMatrixVisual, MKNumberLineVisual, MKProbTreeVisual, MKSolveChainVisual, MKVennVisual
- **MKSheets**: MKCellAtVisual, MKFormulaBarVisual, MKRangeBoxVisual, MKSheetVisual
- **MKTransitions**: MKCrossFadeVisual, MKIrisVisual, MKLowerThirdVisual, MKPushSlideVisual, MKStitchVisual, MKTitleCardVisual, MKTokenFlyVisual, MKWipeVisual
- **MKWidgets**: MKCardVisual, MKCounterVisual, MKDonutVisual, MKLineTrackerVisual, MKProgressVisual

Parameter names are the old keywords; see docs/packages/MK-Visuals.md and each class comment (the original method comments were kept).

## Rewritten builders (round 2)
MKTerminalVisual, MKBulletsVisual and MKBarChartVisual are real objects now: named accessors, defaults, alias setters and small private methods (addWindow, typeCommand:at:, addBar:index: ...). Numeric logic is unchanged.
- terminal: position 40@40, fontSize 36, start 0, typingSpeed 24, lineGap 0.5. Aliases: position:, fontSize:, typingSpeed:, lineGap:.
- bullets: position 40@40, width 700, size 42, gap 0.8, start 0.
- barChart: origin 100@800, size #(600 300), start 0. Alias: origin:.
Each has a test for defaults and for equality of timeline length with the old class-side call.

## Round 3: flow, tree, equation
MKFlowVisual, MKTreeVisual and MKEquationVisual are small objects too. Defaults: flow at 960@200, size 30, gap 0.5; tree at 960@200, dx 120, dy 120, gap 0.5; equation at 960@540, size 60, gap 0.6. Edge labels in flow charts that would overlap are moved sideways. Tests: defaults, aliases and equality with the class-side call.

## Round 4: stack, table, sequence, plot
Defaults: stack at 330@900, width 360, size 30; table at 420@300, colW 440, size 34, gap 0.5 (highlight nil); sequence at 60@230, width 1100, height 640, start 0, gap 1; plot x #(0 6.3), color white, start 0, dur 2. Aliases: position:, fontSize:, columnWidth:, stagger:, function:, range:, duration:. The class-side call (for example MKDevVisuals stack:...) now builds through these objects, so the tests check defaults, concrete mob counts and end times rather than old-vs-new output. Old-vs-new equality was checked by pixel comparison of gallery sections (docs/REGRESSION.md).

## Round 5: git, diff, walk, venn
Defaults: git at 130@440, dx 150, dy 130, gap 0.7; diff at 1050@380, size 28, gap 0.5; walk from 0, gap 0.6; venn start 0, gap 0.6. The diff is split into diffRows (the LCS) and drawRow:index:at:. Builders no longer name the toolkit classes directly (they use Smalltalk at:), which removed the load-time Undeclared warnings.

## Round 6: gitAuto, diagram sequence
Defaults: gitAuto at 1130@420, dx 88, dy 120, gap 0.55; diagram sequence (messages with #call, #return, #self kinds) at 60@240, width 900, height 620, start 0, gap 0.9. The defaults are the values used in the gallery, not general-purpose choices.

## Round 7: charts and widgets
Defaults: axes (both classes) size #(1000 520), count 6, showX true; badge color light blue; underline dur 0.6; counter size 60, color white, dur 2, suffix empty; progress width 520, dur 2.5; card size #(300 130); donut outer 220, inner 120, gap 0.5; lineTracker x #(0 6.3), color white, dur 4. Required values without a natural default (positions, data) have none and raise a "missing parameter" error when you forget them. MKAxesVisual is a pass-through: its drawing lives in MKChartAxesVisual.

## Round 8a: layout layer and ER diagrams
MKErdVisual (58th builder) takes `entities:`, `relationships:`, `layout:` (#sfdp default), `canvas:`, `positions:`, `savePositionsTo:`, `start:`, `gap:`, `fontSize:`. It is a small object of steps (collectNodes, computeLayout, drawAll). See docs/LAYOUT.md.

## Narrated scene DSL (round 2)
`MKNarratedVideo` sits on MKScript and MKBuilder. It writes the script text (`kind|numbered|narration|fields`), builds the scenes, and renders.
```smalltalk
MKNarratedVideo new
	title: 'العلم نور' sub: '...' says: 'narration text';
	list: 'ثلاث خطوات' items: #('a' 'b' 'c') says: '...';
	quote: '...' source: '...' says: '...';
	wordTimings: 'examples/fixtures/words.txt';   "start|end|word per line"
	total: 12.0;
	renderTo: 'out/narrated_dsl.mp4' fps: 10
```
Other scenes: claim:body:says:, numberedList:items:says:. `evenTimings: wordsPerSecond` makes an estimated timing when no words file exists (not a real alignment).
Verified: `scripts/fresh.sh scripts/load_repo.st examples/narrated_dsl.st` runs headless; its output is pixel-identical (psnr inf) to the hand-written examples/narrated.st. Fixtures: examples/fixtures/script.txt and words.txt (tiny, made up, no audio).

## Limits
- Only 25 builders (terminal, bullets, barChart, flow, tree, equation, stack, table, sequence, plot, git, diff, walk, venn, gitAuto, diagram sequence, chartAxes, axes, badge, underline, counter, progress, card, donut, lineTracker) were split into small objects (axes is defaults only). The other 32 are still the mechanical verbatim bodies, with the old keyword names and only `start:` defaulted.
- MKDirector (character scenes) is not wrapped by the DSL: it needs characters and word files and no verified command exists. The DSL covers narrated title, list, quote and claim scenes.
- evenTimings was only exercised with Arabic narration. Real alignment needs a words file.
- Not every builder has its own test: the split builders do, with a mix of value and count checks; the others do not.

## Specs and scene templates (round 8b)
A video can be data instead of code. `MKVideoSpec` holds a title, an `MKErdModel`, the layout and positions paths, the output path, the frame size, the fps and a list of scenes; each scene is a dictionary with a `kind` and its parameters. `MKSceneTemplate` looks the kind up (title, erdBuildUp, erdHighlight, erdMove, erdPinned, outro), fills every parameter the scene leaves out from the model and answers a built scene.

```smalltalk
| spec |
spec := MKVideoSpec forErd: (MKErdModel fromSql: 'examples/tsql/corrected.sql' asFileReference contents).
spec writeTo: 'out/erd_video_spec.json'.
spec render.
```

Or from the shell, one call: `scripts/fresh.sh scripts/load_repo.st scripts/erd_video.st`. When the spec file already exists it is read instead of the SQL, so the video is edited as JSON and rendered again. `MK_SPEC_ONLY=1` writes the spec and prints the scene list without rendering. Measured costs and what is still hand-written: docs/AUTHORING_COST.md.

### Generic scenes (round 8c)
Kinds that need no model: title, outro, codeTour, diff, flow, table, terminal. Example: `examples/tsql/tsql_review_spec.json` (the T-SQL review, 13 scenes). Render: `MK_SPEC=examples/tsql/tsql_review_spec.json scripts/fresh.sh scripts/load_repo.st scripts/spec_video.st`. A codeTour scene:

```json
{"kind":"codeTour","file":"original.sql","from":"create table instructors","until":"create table course","yOffset":6,"steps":[
 {"lines":{"block":"instructors"},"say":"sentence shown under the code","hold":4},
 {"squiggle":{"line":"instructor_id int foreign","token":"references instructors","message":"wrong direction"}},
 {"panel":["FAIL ERROR 2627 ...","second line"]}]}
```
A codeTour scene can also carry a reference track, for lessons about references, pointers and copies: `"ref": {"names": ["a","x"], "boxes": [1,1], "values": [5], "size": 40, "refAt": [960,730], "refFrom": 0.9, "tagAt": {"a": 1.2, "x": 4.2}, "note": "نفس الصندوق", "noteAt": 4.4}` draws memory boxes under the code with one name tag and arrow per variable; names that share a box number point at the same box, which grows to cover them. A step drives it with `"ref": {"tag": "x"}`, `{"value": 10, "box": 1}`, `{"flash": 1}` or `{"note": "..."}`. `examples/cpp/reference_spec.json` is a full example, and `MK_SPEC=... scripts/fresh.sh scripts/load_repo.st scripts/spec_timeline.st` prints every caption's absolute seconds for narration.

Every scene may also carry `heading`, `texts` (list of text, size, color gold|green|red|grey|white, at, from), `caption`, `seconds` (otherwise a rule or the built length). Files are relative to the spec file.

### 3D scenes (round 11)
Kind `scene3D` draws a product from `MK3DModel` through an orbiting `MK3DCamera` with `MK3DRenderer`, all of it software: projection, back-face culling, flat shading, a painter's depth sort and per-part alpha. Keys: `model` (`camera`), `camera` (`[[t, yaw, pitch, distance], ...]`), `explode` (`[[t, 0..1], ...]`), `shell` (alpha of the shell parts over time), `shellParts`, `labels` (`{text, part|point, at, from}`), `target`, `fov`, `bgTop`, `bgBottom`, `shadow`. Example: `examples/camera/camera_spec.json`.

```sh
python3 scripts/spec_render.py examples/camera/camera_spec.json --mode sheet --out out/camera_sheet.png
python3 scripts/spec_render.py examples/camera/camera_spec.json --mode full  --out out/camera_3d.mp4
```

An imported mesh can replace the procedural parts: `MKObjLoader fromFile: 'model.obj'` answers an `MK3DMesh` (`centeredScaledTo:` normalises its size). Measured costs, what looks convincing and the renderer's limits (no z-buffer, no clipping, no textures): docs/ROUND11_3D.md.


## Validate a whole spec before rendering (round 8d)

```sh
scripts/validate_spec.sh examples/cpp/cpp_review_spec.json
```

This checks the full scene list and accumulates indexed errors instead of stopping at the first scene. `MKSpecValidator validateFile:` returns an object with `isValid`, `errors`, `warnings`, `report`, `totalSeconds`, and `estimatedRenderSeconds`. Each issue is `{severity. sceneIndex. fieldPath. message}`; scene 0 means a file-level issue.

Checks cover format/version, integer dimensions/fps, required scene keys, known kinds, source paths, source cuts and line selectors, squiggle and mark tokens, named/RGB colours, points, text width heuristics, mixed Arabic/Latin text and hidden directional controls, table shape/highlights, flow edge references, ER model presence/move shape, negative/late timing and a codeTour shortened by explicit seconds. Unknown keys are warnings to catch typos. Invalid input returns a nonzero shell exit status. The deliberate failure example is `examples/cpp/cpp_review_spec_broken.json`.

`VALIDATION-TIME` measures the validator only. `COMMAND-WALL-TIME` also includes copying a fresh Pharo image and loading the repository. Rendering estimate is `(frames * 0.05 + 5) rounded` seconds, calibrated on this machine and not a universal performance claim. The validator builds codeTour timelines to estimate their content-driven length but draws no pixels and launches no renderer.

### Validator limits

This is an in-code v1 schema, not an external JSON Schema standard implementation. STON reads the file, so some STON syntax beyond strict JSON may be accepted. It catches malformed shapes and reports their scene, but a malformed nested object can produce one general `invalid value` error for that scene rather than a tailored error for each field. File paths are checked for sources; output-parent writability is not proved and rendering can still fail on permissions, codecs or fonts. ER node existence and external layout/positions content are not fully checked. Width warnings are estimates, not proof of final layout. RTL checks flag risks; only rendered frames prove visual order. It does not compile C++ automatically: diagnostics are supplied evidence, collected separately for the example. No promise of catching every semantic or rendering error.

## Fast iteration (round 8d speed addendum)

```sh
# 640x360 still per scene, drawn once at 75% of its duration, no video rendering:
python3 scripts/spec_render.py examples/cpp/cpp_review_spec.json --mode sheet --out out/sheet.png
# 640x360 at 6 fps, only scene 5:
python3 scripts/spec_render.py examples/cpp/cpp_review_spec.json --mode preview --scene 5 --out out/preview.mp4
# Full resolution and fps, independent cached scenes, then stream-copy concat:
python3 scripts/spec_render.py examples/cpp/cpp_review_spec.json --mode full --out out/full.mp4
# Optional parallel workers (default 1); --cold forces misses for measurement:
python3 scripts/spec_render.py examples/cpp/cpp_review_spec.json --mode preview --jobs 2 --cold
```

No extra Python packages. Python standard library and existing ffmpeg/ffprobe only. Each scene gets an isolated fresh image. `--jobs` is explicit because more workers need more memory and one available CPU may make them slower.

The cache key is SHA-256 of canonical scene data, top-level model/settings, dimensions/fps, all non-test Smalltalk source files (automatic template/engine version), and the contents of referenced source/positions files. Output filename and other scenes do not affect a scene's key. This is conservative: any engine/template source change invalidates all scenes. Changing one scene's caption invalidates just that scene. Cache files live in `out/scene-cache` and may be deleted safely. New renders are probed and moved into the cache only after success. The coordinator concatenates matching codec/resolution/fps clips without re-encoding. No audio or cross-scene transitions are supported by this path.

Stateful ER layout scenes are deliberately excluded from cached/parallel video rendering: the old runner remains available and preserves their shared positions-file workflow. Contact sheets can still build them sequentially. Cache keys do not capture every external dependency (system fonts, ffmpeg binary, OS libraries). Clear the cache after changing those. No cross-process cache lock yet: do not launch two coordinators on the same cache simultaneously.

The worker profiles scene build, drawing, pixel copy, encoder-pipe writes, and encoder-tail wait. Pipe time includes encoding backpressure; it is not a pure codec CPU measurement. It emits every requested output frame. Static-frame reuse only applies to a small known set of clamped animations with no updaters/trackers. Matching keyframe values or finished animations reuse the last pixel buffer; active transitions render normally. Unknown animation classes disable this optimization. Preview is for layout/motion checks, not judging full-resolution text quality. A single still cannot prove an entire scene is correct.
