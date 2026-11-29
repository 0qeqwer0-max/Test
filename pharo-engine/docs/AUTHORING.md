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

## Builders (57)
- **MKCharts**: MKAxesVisual, MKBadgeVisual, MKBarChartVisual, MKBraceVisual, MKBulletsVisual, MKChartAxesVisual, MKNetworkVisual, MKPlotVisual, MKUnderlineVisual
- **MKDevVisuals**: MKBarsVisual, MKCellsVisual, MKDiffVisual, MKFileTreeVisual, MKGitVisual, MKLinkedVisual, MKPointerVisual, MKRowBarVisual, MKSequenceVisual, MKStackVisual, MKTerminalVisual, MKTreeVisual
- **MKDiagrams**: MKChipVisual, MKDiagramSequenceVisual, MKFlowVisual, MKGitAutoVisual, MKLayersVisual, MKPathVisual, MKTableVisual, MKTimelineVisual, MKWalkVisual
- **MKMathVisuals**: MKBracketsVisual, MKEquationVisual, MKIntervalVisual, MKMatVecVisual, MKMatrixBlockVisual, MKMatrixVisual, MKNumberLineVisual, MKProbTreeVisual, MKSolveChainVisual, MKVennVisual
- **MKSheets**: MKCellAtVisual, MKFormulaBarVisual, MKRangeBoxVisual, MKSheetVisual
- **MKTransitions**: MKCrossFadeVisual, MKIrisVisual, MKLowerThirdVisual, MKPushSlideVisual, MKStitchVisual, MKTitleCardVisual, MKTokenFlyVisual, MKWipeVisual
- **MKWidgets**: MKCardVisual, MKCounterVisual, MKDonutVisual, MKLineTrackerVisual, MKProgressVisual

Parameter names are the old keywords; see docs/packages/MK-Visuals.md and each class comment (the original method comments were kept).

## Limits of round 1
- The builders were generated mechanically: the body of each old method was moved verbatim into its builder. The surface is fluent, the inside is still one long method per visual. Splitting those bodies into small objects is later work.
- Parameter names are the old keywords, not always descriptive (`gap:` is seconds between steps).
- Only `start:` has a default.
- Tested: builder versus class-side call give the same result for a terminal; the gallery renders unchanged. Not every builder has its own test.
- Not done yet: a scene DSL on top of MKScript/MKDirector.
