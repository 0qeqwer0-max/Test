"ER diagram of the school schema (examples/tsql/corrected.sql) from the layout layer: sfdp positions -> positions file -> render -> numeric edit -> render again.
Output: out/erd_school.mp4 (scene 1: auto layout, scene 2: the same diagram after one numeric edit read from the positions file), examples/erd/school_positions.json (the saved auto positions).
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/erd_school.st"
[ | repo model title scenes tl v file out edited |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
model := Smalltalk compiler evaluate: (repo, '/examples/erd/school_model.st') asFileReference contents.
title := [:text :tl2 | tl2 add: (MKToolkit label: text size: 44 color: (Color r: 0.95 g: 0.78 b: 0.3) at: 960 @ 50) ].
scenes := OrderedCollection new.
"scene 1: auto layout, saved"
tl := MKTimeline new. title value: 'School schema: auto layout (Graphviz sfdp)' value: tl.
v := (MKErdVisual on: tl) entities: model first; relationships: model last; start: 0.3; gap: 0.1; savePositionsTo: repo, '/examples/erd/school_positions.json'.
v build.
Transcript show: 'layout: ', v layoutResult name, ' fallback: ', v layoutResult usedFallback printString; cr.
scenes add: (tl sceneSeconds: 5).
"scene 2: read the file, move one node by hand (numbers), draw again"
file := MKPositionsFile readFrom: repo, '/examples/erd/school_positions.json'.
file nudge: 'E_Department' by: 140 @ -30.
file nudge: 'A_Department_dep_id' by: 140 @ -30.
tl := MKTimeline new. title value: 'Same file, Department moved by numbers (pinned)' value: tl.
(MKErdVisual on: tl) entities: model first; relationships: model last; start: 0.3; gap: 0.1; positions: file; build.
scenes add: (tl sceneSeconds: 5).
out := repo, '/out/erd_school.mp4'.
MKNRenderTool new render: scenes asArray w: 1920 h: 1080 fps: 20 to: out.
Stdio stdout nextPutAll: 'DONE ', out; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
