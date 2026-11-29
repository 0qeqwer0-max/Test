"Flow chart whose edge labels would overlap: the labels move sideways. Run: scripts/fresh.sh scripts/load_repo.st examples/flow_labels.st  (out/flow_labels.mp4, 3 s)"
[ | repo tl |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
tl := MKTimeline new.
(MKFlowVisual on: tl)
	nodes: { {'st'. 'students'. #box}. {'en'. 'enrollment'. #box}. {'co'. 'course'. #box}. {'re'. 'result'. #box} };
	edges: { {'st'. 'en'. 'student_id'}. {'co'. 'en'. 'c_id'}. {'re'. 'en'. 'result_id'} };
	position: 960 @ 250; fontSize: 38;
	build.
(Smalltalk globals at: #MKNRenderTool) new render: { tl sceneSeconds: 3 } w: 1920 h: 1080 fps: 10 to: repo, '/out/flow_labels.mp4'.
Stdio stdout nextPutAll: 'DONE'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
