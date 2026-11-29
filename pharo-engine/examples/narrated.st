"Narrated scenes from fixtures: script lines (kind|flag|narration|fields) plus word timings are aligned and rendered with the existing scene classes (title, list, quote). No audio; the timings are fixtures.
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st examples/narrated.st"
[ | repo scenes out |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
scenes := (Smalltalk globals at: #MKBuilder) build: repo, '/examples/fixtures/script.txt' words: repo, '/examples/fixtures/words.txt' total: 12.0.
out := repo, '/out/narrated.mp4'.
(Smalltalk globals at: #MKNRenderTool) new render: ((Smalltalk globals at: #MKScenes) collect: [:x | x value ]) w: 1920 h: 1080 fps: 10 to: out.
Stdio stdout nextPutAll: 'DONE ', out, ' scenes ', scenes size printString; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
