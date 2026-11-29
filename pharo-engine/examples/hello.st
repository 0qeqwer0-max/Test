"Minimal scene: a gold title and a circle that draws itself, rendered to out/hello.mp4 (1280x720, 20 fps, 4 s).
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/hello.st"
[ | repo tl title c out |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
tl := MKTimeline new.
title := MKToolkit label: 'Hello MK' size: 80 color: (Color r: 0.95 g: 0.78 b: 0.3) at: 640 @ 120.
tl add: title.
MKToolkit fade: title tl: tl from: 0 to: nil.
c := MKMob circle: 90. c at: 640 @ 420. c stroke: Color white. c width: 6. tl add: c.
tl play: ((MKCreate on: c) dur: 1.8; rate: #outCubic:; yourself) at: 0.8.
out := repo, '/out/hello.mp4'.
MKNRenderTool new render: { tl sceneSeconds: 4 } w: 1280 h: 720 fps: 20 to: out.
Stdio stdout nextPutAll: 'DONE ', out; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
