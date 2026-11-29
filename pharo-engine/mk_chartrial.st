"Character engine trial: mascot (from Lottie data, procedural clips) + original robot. Output /downloads/pharo/out/char_trial.mp4"
[ | mascot robo pm pr secs ns W |
Smalltalk compiler evaluate: '/downloads/pharo/v5/scenes.st' asFileReference contents.
Smalltalk compiler evaluate: '/downloads/pharo/mk_char_data.st' asFileReference contents.
Smalltalk compiler evaluate: '/downloads/pharo/mk_load.st' asFileReference contents.
(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_lottie.cls'.
(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_char.cls'.
(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_charplayer.cls'.
mascot := (Smalltalk globals at: #MKChar) fromLottie: '/downloads/pharo/mascot/mascot.json'.
mascot rim: (Color r: 0.92 g: 0.94 b: 1.0) width: 2.5.
robo := (Smalltalk globals at: #MKChar) robo.
W := '/downloads/pharo/narr_words.txt'.
pm := (Smalltalk globals at: #MKCharPlayer) char: mascot screenX: 120 ground: 930 scale: 0.62 flip: 1.
pm glow: (Color r: 0.55 g: 0.65 b: 1.0).
pm walkFrom: -600 to: 900 at: 0.4 speed: 230.
pm pointAt: 7.4 target: -117 hold: 4.0.
pr := (Smalltalk globals at: #MKCharPlayer) char: robo screenX: 1800 ground: 930 scale: 0.8 flip: -1.
pr walkFrom: -300 to: 650 at: 2.0 speed: 190.
pr nodOnWords: W from: 7.5 to: 11 every: 3 amp: 7.
pr hopAt: 11.6 height: 110.
secs := 14.
ns := (Smalltalk globals at: #MKNScene) seconds: secs paint: [:c :nc :u | | t |
	t := u * secs.
	(Smalltalk globals at: #MKBackdrop) paint: c nc: nc ts: t.
	pm drawOn: c t: t.
	pr drawOn: c t: t ].
(Smalltalk globals at: #MKNRenderTool) new render: { ns } w: 1920 h: 1080 fps: 20 to: '/downloads/pharo/out/char_trial.mp4'.
Stdio stdout nextPutAll: 'TRIAL-DONE'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString, ' ', e class name; lf; flush. e signalerContext shortStack linesDo: [:l | Stdio stdout nextPutAll: l; lf ] ].
Smalltalk snapshot: false andQuit: true.
