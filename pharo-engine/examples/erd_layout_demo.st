"Video example: layout, adjust, pin. School schema (examples/tsql/corrected.sql) as an ER diagram.
Scene 1 title, scene 2 auto layout (Graphviz sfdp) building up, scene 3 the same positions file after a numeric move (moved nodes ringed), scene 4 the pinned entries of the file. Only general tools: MKErdVisual, MKLayoutEngine, MKPositionsFile, MKToolkit labels, MKNRenderTool.
Output: out/erd_layout_demo.mp4 (1920x1080, 20 fps, about 24 s) and examples/erd/school_positions.json + school_positions_pinned.json.
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/erd_layout_demo.st"
[ | repo model gold grey scenes tl v file autoPath pinPath out lab mono title ring info moved lines |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
model := Smalltalk compiler evaluate: (repo, '/examples/erd/school_model.st') asFileReference contents.
gold := Color r: 0.95 g: 0.78 b: 0.3. grey := Color r: 0.7 g: 0.75 b: 0.9.
autoPath := repo, '/examples/erd/school_positions.json'. pinPath := repo, '/examples/erd/school_positions_pinned.json'.
lab := [:tl2 :text :size :y | | m | m := MKToolkit label: text size: size color: ((size >= 100 or: [ y < 100 ]) ifTrue: [ gold ] ifFalse: [ grey ]) at: 960 @ y. tl2 add: m. MKToolkit fade: m tl: tl2 from: 0 to: nil. m ].
scenes := OrderedCollection new.
"1: title"
tl := MKTimeline new.
lab value: tl value: 'Layout, adjust, pin' value: 100 value: 450.
lab value: tl value: 'positions from Graphviz, edited by numbers, saved in a file' value: 44 value: 580.
scenes add: (tl sceneSeconds: 3.5).
"2: auto layout builds up"
tl := MKTimeline new.
lab value: tl value: '1. Auto layout (Graphviz sfdp)' value: 46 value: 45.
v := (MKErdVisual on: tl) entities: model first; relationships: model last; start: 0.3; gap: 0.22; layout: #sfdp; savePositionsTo: autoPath.
info := v build.
lab value: tl value: 'sfdp gives the positions, MK fits them to the frame and saves them in school_positions.json' value: 34 value: 1050.
scenes add: (tl sceneSeconds: 8).
"3: edit by numbers, pin"
file := MKPositionsFile readFrom: autoPath.
moved := { 'E_Department'. 'A_Department_dep_id' }.
moved do: [:id | file nudge: id by: 140 @ -30 ].
file writeTo: pinPath.
tl := MKTimeline new.
lab value: tl value: '2. Move by numbers: nudge: by: 140 @ -30 (the node is pinned)' value: 40 value: 45.
v := (MKErdVisual on: tl) entities: model first; relationships: model last; start: 0; gap: 0; positions: file.
info := v build.
moved do: [:id | | f r |
	f := info at: id. r := MKMob circle: ((f at: 2) max: (f at: 3)) / 2 + 12. r at: f first. r stroke: Color white. r width: 4. tl add: r.
	MKToolkit fade: r tl: tl from: 1.5 to: nil ].
lab value: tl value: 'ringed nodes were moved; the other 20 nodes keep their saved positions' value: 34 value: 1050.
scenes add: (tl sceneSeconds: 6).
"4: what the file holds"
tl := MKTimeline new.
lab value: tl value: '3. Pinned: the file keeps it' value: 46 value: 45.
lines := OrderedCollection new.
(MKPositionsFile readFrom: pinPath) in: [:f2 | | d |
	d := f2 asDictionary.
	lines add: '"format": "mk-positions", "version": 1, "layout": "sfdp",'.
	lines add: '"unit": "px", "yAxis": "down", "anchor": "centre",'.
	lines add: '"canvas": {"x":60, "y":90, "width":1800, "height":930},'.
	moved do: [:id | | n | n := (d at: 'nodes') at: id. lines add: '"', id, '": {"x":', (n at: 'x') printString, ', "y":', (n at: 'y') printString, ', "pinned":', (n at: 'pinned') printString, '},' ].
	lines add: '... 20 more nodes, "pinned": false' ].
lines doWithIndex: [:ln :i | | m | m := MKToolkit mono: ln size: 36 color: Color white at: 150 @ (300 + (i * 70)). tl add: m. MKToolkit fade: m tl: tl from: 0.3 + (i * 0.4) to: nil ].
lab value: tl value: 'positions: file  -> drawn exactly as saved. Missing nodes would come from the auto layout.' value: 34 value: 1000.
scenes add: (tl sceneSeconds: 6).
out := repo, '/out/erd_layout_demo.mp4'.
MKNRenderTool new render: scenes asArray w: 1920 h: 1080 fps: 20 to: out.
Stdio stdout nextPutAll: 'DONE ', out; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
