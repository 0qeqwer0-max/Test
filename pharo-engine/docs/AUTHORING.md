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
Every scene may also carry `heading`, `texts` (list of text, size, color gold|green|red|grey|white, at, from), `caption`, `seconds` (otherwise a rule or the built length). Files are relative to the spec file.

