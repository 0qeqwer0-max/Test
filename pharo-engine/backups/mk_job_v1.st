"job file /downloads/pharo/job.txt: idx t0 t1 out"
[ | f parts idx t0 t1 out scenes sc ns t |
Smalltalk compiler evaluate: '/downloads/pharo/v5/scenes.st' asFileReference contents.
f := '/downloads/pharo/job.txt' asFileReference contents trimBoth.
parts := f substrings: ' '.
idx := parts first asInteger. t0 := (parts at: 2) asNumber. t1 := (parts at: 3) asNumber. out := parts at: 4.
scenes := Smalltalk globals at: #MKScenes.
sc := (scenes at: idx) value.
t := Time millisecondClockValue.
ns := (Smalltalk globals at: #MKNScene) seconds: (sc seconds * (t1 - t0)) paint: [:c :nc :u | sc paint value: c value: nc value: t0 + (u * (t1 - t0))].
(Smalltalk globals at: #MKNRenderTool) new render: { ns } w: 1920 h: 1080 fps: 20 to: out.
Stdio stdout nextPutAll: 'JOB-DONE ', idx printString, ' ms ', (Time millisecondClockValue - t) printString; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
