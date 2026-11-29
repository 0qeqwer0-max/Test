"Authoring with builder objects: a terminal, a bar chart and bullet points written fluently, one reusable builder with copyWith:, rendered to out/authoring.mp4 (1920x1080, 10 fps).
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/authoring.st"
[ | repo tl term bullets end out |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
tl := MKTimeline new.
"1. Fluent builder: one setter per parameter, then build (start: defaults to 0)"
end := (MKTerminalVisual on: tl)
	lines: { '$ npm test'. 'running 3 suites...'. 'PASS  src/math.test.js'. 'FAIL  src/list.test.js' };
	at: 90 @ 230; size: 36; start: 0.6; cps: 24; gap: 0.5;
	build.
"2. Same visual through the old class-side call: identical result"
"MKDevVisuals terminal: tl lines: ... at: ... size: ... start: ... cps: ... gap: ..."
"3. A configured builder is a value: keep it, vary it with copyWith:"
bullets := (MKBulletsVisual on: tl) at: 140 @ 770; width: 700; size: 42; gap: 0.8.
(bullets copyWith: { #items -> #('Readable' 'Reusable' 'Composable') asArray. #start -> 2.5 } asDictionary) build.
(MKBarChartVisual on: tl)
	values: #(12 30 22 41 35); labels: #('Mon' 'Tue' 'Wed' 'Thu' 'Fri');
	at: 1000 @ 500; size: #(620 330); start: 0.3;
	build.
out := repo, '/out/authoring.mp4'.
MKNRenderTool new render: { tl sceneSeconds: 8 } w: 1920 h: 1080 fps: 10 to: out.
Stdio stdout nextPutAll: 'DONE ', out; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
