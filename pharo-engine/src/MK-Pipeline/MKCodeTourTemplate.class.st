"
Spec scene kind codeTour: code typed in, then steps that highlight line ranges, say a sentence, mark tokens or show values, plus squiggles with a message and an error panel. Parameters: file (relative to the spec) or code (list of lines), from / until (cut the file), size, at, yOffset, view, cps, steps (list), seconds, heading, caption, texts. A step is {lines, say, hold, marks: [[line, token]], note, values: [[line, text]]}, or {squiggle: {line, token, message, for}}, or {panel: [text lines], gap}. Scene keys array (values), arraySize, arrayAt, arrayFrom, arrayLimit, arrayFrozen turn on an MKArrayTrack under the code; a step's array key drives it: {limit: n, bound: text, compare: [i, j], swap: true, set: [values], freeze: i or [i, ...]} (0-based indices). Scene key ref {names, boxes, values, size, refAt, refFrom, tagAt, note, noteAt} turns on an MKRefTrack under the code (which variable names point at the same memory box); a step's ref key drives it: {tag: name, value: n, box: b, flash: b, note: text}. lines is a list of numbers, {block: table name}, {find: text} or {from: text, toEnd: true}; a line given as text means the first line holding that text.
"
Class {
	#name : 'MKCodeTourTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [
		'planned',
		'tour'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKCodeTourTemplate class >> kind [
	^ #codeTour
]

{ #category : 'accessing' }
MKCodeTourTemplate >> tour [
	"the built tour (nil before build): its log has one {start. end. say} per step"
	^ tour
]

{ #category : 'timing' }
MKCodeTourTemplate >> autoSeconds [
	planned isNil ifTrue: [ self tourTimeline ].
	^ planned
]

{ #category : 'building' }
MKCodeTourTemplate >> build [
	| tl |
	tl := self tourTimeline.
	^ tl sceneSeconds: (scene at: 'seconds' ifAbsent: [ planned ])
]

{ #category : 'building' }
MKCodeTourTemplate >> tourTimeline [
	| tl S end secs |
	tl := MKTimeline new.
	self decorate: tl.
	S := self sourceLines.
	tour := (Smalltalk at: #MKCodeTour) on: tl lines: S size: (scene at: 'size' ifAbsent: [ 30 ]) at: (self pointAt: 'at' default: 160 @ 200).
	(scene at: 'yOffset' ifAbsent: [ nil ]) ifNotNil: [:y | tour yOffset: y ].
	(scene at: 'view' ifAbsent: [ nil ]) ifNotNil: [:v | tour view: v ].
	(scene at: 'speed' ifAbsent: [ nil ]) ifNotNil: [:sp | tour speed: sp ].
	end := tour typeAt: 0.5 cps: (scene at: 'cps' ifAbsent: [ 80 ]).
	tour cursorTo: end + 0.4.
	(scene at: 'array' ifAbsent: [ nil ]) ifNotNil: [:arr | self arrayTrackOn: tour timeline: tl values: arr ].
	(scene at: 'ref' ifAbsent: [ nil ]) ifNotNil: [:rf | self refTrackOn: tour timeline: tl spec: rf ].
	(scene at: 'steps' ifAbsent: [ #() ]) do: [:st | self doStep: st on: tour lines: S ].
	tour track ifNotNil: [:tr | tr finish ].
	secs := tour finish.
	planned := secs + 1.
	^ tl
]

{ #category : 'building' }
MKCodeTourTemplate >> refTrackOn: tour timeline: tl spec: rf [
	"scene 'ref' turns on the reference/copy track under the code: names and the box each one points at, the box values, size, refAt (position), refFrom (when it appears) and tagAt (when each name appears)"
	| track t0 tags |
	track := (Smalltalk at: #MKRefTrack)
		on: tl
		names: (rf at: 'names')
		boxes: (rf at: 'boxes' ifAbsent: [ (1 to: (rf at: 'names') size) asArray ])
		values: (rf at: 'values')
		size: (rf at: 'size' ifAbsent: [ 30 ])
		at: (self pointAt: 'refAt' default: 960 @ 760).
	t0 := rf at: 'from' ifAbsent: [ 0.9 ].
	track showAt: t0.
	tags := rf at: 'tagAt' ifAbsent: [ Dictionary new ].
	track names do: [:n | tags at: n ifPresent: [:t | track tag: n at: t ] ].
	(rf at: 'note' ifAbsent: [ nil ]) ifNotNil: [:s | track note: s at: (rf at: 'noteAt' ifAbsent: [ t0 + 0.6 ]) ].
	tour ref: track
]

{ #category : 'building' }
MKCodeTourTemplate >> arrayTrackOn: tour timeline: tl values: arr [
	"scene 'array' turns on the array state track under the code: values, size, at, from (when it appears), limit and frozen (its starting state)"
	| track t0 |
	track := MKArrayTrack on: tl values: arr size: (scene at: 'arraySize' ifAbsent: [ 26 ]) at: (self pointAt: 'arrayAt' default: 960 @ 820).
	t0 := scene at: 'arrayFrom' ifAbsent: [ 0.9 ].
	track showAt: t0.
	(scene at: 'arrayFrozen' ifAbsent: [ #() ]) do: [:i | track freeze: i at: t0 + 0.5 ].
	(scene at: 'arrayLimit' ifAbsent: [ nil ]) ifNotNil: [:n | track limit: n at: t0 + 0.5 dur: 0.05 ].
	tour track: track
]

{ #category : 'building' }
MKCodeTourTemplate >> doStep: st on: tour lines: S [
	| d |
	(st includesKey: 'squiggle') ifTrue: [ | q |
		q := st at: 'squiggle'.
		^ tour squiggle: (self lineRef: (q at: 'line') in: S) token: (q at: 'token') from: tour cursorValue + 0.3 to: tour cursorValue + (q at: 'for' ifAbsent: [ 6 ]) message: (q at: 'message') ].
	(st includesKey: 'panel') ifTrue: [
		^ tour panel: (st at: 'panel') asArray from: tour cursorValue - (st at: 'back' ifAbsent: [ 3 ]) gap: (st at: 'gap' ifAbsent: [ 0.8 ]) ].
	d := Dictionary new.
	(st at: 'lines' ifAbsent: [ nil ]) ifNotNil: [:l | d at: #lines put: (self selection: l in: S) ].
	(st at: 'say' ifAbsent: [ nil ]) ifNotNil: [:x | d at: #say put: x ].
	(st at: 'hold' ifAbsent: [ nil ]) ifNotNil: [:x | d at: #hold put: x ].
	(st at: 'note' ifAbsent: [ nil ]) ifNotNil: [:x | d at: #note put: x ].
	(st at: 'marks' ifAbsent: [ nil ]) ifNotNil: [:ms | d at: #marks put: (ms collect: [:m | { self lineRef: (m at: 1) in: S. m at: 2 } ]) asArray ].
	(st at: 'values' ifAbsent: [ nil ]) ifNotNil: [:vs | d at: #values put: (vs collect: [:v | | txt | txt := v at: 2. { self lineRef: (v at: 1) in: S. [ txt ] } ]) asArray ].
	(st at: 'array' ifAbsent: [ nil ]) ifNotNil: [:op | d at: #array put: op ].
	(st at: 'ref' ifAbsent: [ nil ]) ifNotNil: [:op | d at: #ref put: op ].
	tour step: d
]

{ #category : 'timing' }
MKCodeTourTemplate >> tourPlannedSeconds [
	"length the steps need (built length plus 1 s), whatever the scene's own seconds says"
	self tourTimeline.
	^ planned
]
