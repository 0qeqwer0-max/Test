"job file /downloads/pharo/job.txt: idx t0 t1 out [fx]"
[ | f parts idx t0 t1 out scenes sc ns t pb fx lot secs card |
Smalltalk compiler evaluate: '/downloads/pharo/v5/scenes.st' asFileReference contents.
Smalltalk compiler evaluate: '/downloads/pharo/mk_fx.st' asFileReference contents.
f := '/downloads/pharo/job.txt' asFileReference contents trimBoth.
parts := f substrings: ' '.
idx := parts first asInteger. t0 := (parts at: 2) asNumber. t1 := (parts at: 3) asNumber. out := parts at: 4.
fx := (parts size >= 5) not or: [ (parts at: 5) ~= 'nofx' ].
scenes := Smalltalk globals at: #MKScenes.
sc := (scenes at: idx) value.
t := Time millisecondClockValue.
pb := fx ifTrue: [ (Smalltalk globals at: #MKFx) wrap: sc paint index: idx seconds: sc seconds ] ifFalse: [ sc paint ].
(parts size >= 6 and: [ (parts at: 6) = 'mascot' ]) ifTrue: [
	| inner |
	Smalltalk compiler evaluate: '/downloads/pharo/mk_load.st' asFileReference contents.
	(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_lottie.cls'.
	lot := (Smalltalk globals at: #MKLottie) fromFile: '/downloads/pharo/mascot/mascot.json'.
	inner := pb. secs := sc seconds.
	pb := [:c :nc :u | inner value: c value: nc value: u. card := 20@520 corner: 640@860.
		nc roundRect: card radius: 28 color: (Color r: 0.93 g: 0.93 b: 0.95) on: c.
		c clipBy: card during: [
			lot drawOn: c frame: ((u * secs * 30) min: 224) base: { 0.6. 0. 0. 0.6. 20. 286 } ] ] ].
ns := (Smalltalk globals at: #MKNScene) seconds: (sc seconds * (t1 - t0)) paint: [:c :nc :u | pb value: c value: nc value: t0 + (u * (t1 - t0))].
(Smalltalk globals at: #MKNRenderTool) new render: { ns } w: 1920 h: 1080 fps: 20 to: out.
Stdio stdout nextPutAll: 'JOB-DONE ', idx printString, ' ms ', (Time millisecondClockValue - t) printString; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
