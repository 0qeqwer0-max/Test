"Audio-reactive scene: Arabic words appear on cue while a spectrum ring, a loudness core and a bloom follow a WAV (MKAudioEnvelope + MKAudioPulse + MKPostFx).
Env: MK_AUDIO (wav, required)  MK_WORDS ('word@seconds|word@seconds', Arabic kept with its diacritics)  MK_OUT (silent mp4)  MKT_FPS (default 24)
After rendering, mux the sound:  ffmpeg -i out.mp4 -i voice.wav -c:v copy -c:a aac -shortest final.mp4
Run from the repo root:  MK_AUDIO=/abs/voice.wav scripts/fresh_snap.sh examples/audio_reactive.st"
[ | env M env2 tl words dur gold blue ring row core halo i |
env := OSEnvironment current. M := Smalltalk globals at: #MKMob.
env2 := MKAudioEnvelope fromWav: (env at: 'MK_AUDIO').
dur := env2 duration + 0.7.
words := ((env at: 'MK_WORDS' ifAbsent: [ 'MK@0.3' ]) substrings: '|') collect: [:p | | q | q := p substrings: '@'. { q first. q last asNumber } ].
gold := Color r: 0.95 g: 0.78 b: 0.3. blue := Color r: 0.35 g: 0.62 b: 1.0.
tl := MKTimeline new.
"loudness core: filled disc plus ring"
core := M circle: 120. core at: 960@470. core stroke: gold. core width: 8. core fill: (gold alpha: 0.18). tl add: core.
halo := M circle: 190. halo at: 960@470. halo stroke: (blue alpha: 0.6). halo width: 3. tl add: halo.
tl play: ((MKAudioPulse on: core envelope: env2) gain: 0.55; yourself) at: 0.
tl play: ((MKAudioPulse on: halo envelope: env2) base: 0.9; gain: 0.9; opacityGain: 0.7; yourself) at: 0.
"spectrum ring"
ring := M new.
0 to: 47 do: [:k | | a d | a := k * 2 * Float pi / 48. d := M dot: 15. d at: ((330 * a cos))@((330 * a sin)). d fill: (k even ifTrue: [ gold ] ifFalse: [ blue ]). d stroke: (k even ifTrue: [ gold ] ifFalse: [ blue ]). ring add: d ].
ring at: 960@470. tl add: ring.
tl play: ((MKAudioPulse on: ring envelope: env2) spectrum: true; base: 0.5; gain: 3.0; opacityGain: 0.6; yourself) at: 0.
"spectrum row along the bottom"
row := M new.
0 to: 39 do: [:k | | d | d := M dot: 12. d at: ((k - 19.5) * 44)@0. d fill: (blue alpha: 0.9). d stroke: blue. row add: d ].
row at: 960@985. tl add: row.
tl play: ((MKAudioPulse on: row envelope: env2) spectrum: true; base: 0.3; gain: 2.8; yourself) at: 0.
"words: each fades in on its cue with a loudness pulse, previous one fades out"
words doWithIndex: [:w :n | | t m fade |
	t := w second.
	m := M arText: w first size: 190. m at: 960@500. m stroke: Color white. m fill: Color white. tl add: m.
	tl play: ((MKAudioPulse on: m envelope: env2) base: 0.97; gain: 0.12; yourself) at: 0.
	tl play: ((MKFadeIn on: m) dur: 0.25; yourself) at: t.
	n < words size ifTrue: [ tl play: ((MKFadeOut on: m) dur: 0.3; yourself) at: (words at: n + 1) second - 0.35 ] ].
(Smalltalk globals at: #MKPostFx) install: [:t | | d v |
	v := env2 rmsAt: t.
	d := Dictionary new.
	d at: #bloom put: 0.35 + (1.1 * v). d at: #bloomThr put: 120. d at: #bloomR put: 28. d at: #vignette put: 0.7.
	d ].
(Smalltalk globals at: #MKNRenderTool) new render: { tl sceneSeconds: dur } w: 1920 h: 1080 fps: ((env at: 'MKT_FPS' ifAbsent: [ '24' ]) asNumber) to: (env at: 'MK_OUT' ifAbsent: [ 'out/audio_reactive.mp4' ]).
Stdio stdout nextPutAll: 'DONE'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1500); lf; flush ].
Smalltalk snapshot: false andQuit: true.
