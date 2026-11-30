"
Spec scene kind codeTour: code typed in, then steps that highlight line ranges, say a sentence, mark tokens or show values, plus squiggles with a message and an error panel. Parameters: file (relative to the spec) or code (list of lines), from / until (cut the file), size, at, yOffset, view, cps, steps (list), seconds, heading, caption, texts. A step is {lines, say, hold, marks: [[line, token]], note, values: [[line, text]]}, or {squiggle: {line, token, message, for}}, or {panel: [text lines], gap}. lines is a list of numbers, {block: table name}, {find: text} or {from: text, toEnd: true}; a line given as text means the first line holding that text.
"
Class {
	#name : 'MKCodeTourTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [
		'planned'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKCodeTourTemplate class >> kind [
	^ #codeTour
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
	| tl S tour end secs |
	tl := MKTimeline new.
	self decorate: tl.
	S := self sourceLines.
	tour := (Smalltalk at: #MKCodeTour) on: tl lines: S size: (scene at: 'size' ifAbsent: [ 30 ]) at: (self pointAt: 'at' default: 160 @ 200).
	(scene at: 'yOffset' ifAbsent: [ nil ]) ifNotNil: [:y | tour yOffset: y ].
	(scene at: 'view' ifAbsent: [ nil ]) ifNotNil: [:v | tour view: v ].
	end := tour typeAt: 0.5 cps: (scene at: 'cps' ifAbsent: [ 80 ]).
	tour cursorTo: end + 0.4.
	(scene at: 'steps' ifAbsent: [ #() ]) do: [:st | self doStep: st on: tour lines: S ].
	secs := tour finish.
	planned := secs + 1.
	^ tl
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
	tour step: d
]

{ #category : 'timing' }
MKCodeTourTemplate >> tourPlannedSeconds [
	"length the steps need (built length plus 1 s), whatever the scene's own seconds says"
	self tourTimeline.
	^ planned
]
