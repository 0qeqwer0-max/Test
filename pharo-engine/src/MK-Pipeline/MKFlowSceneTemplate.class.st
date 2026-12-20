"
Spec scene kind flow: one or more flow diagrams, optionally walked through as the path of execution. Parameters: flows (list of {nodes: [[id, label, shape]], edges: [[from, to, label, lane]], at, size, start, gap, rankSep, positions (id -> [x, y]: hand placement instead of the dagre layout; an edge's lane is the x of its vertical run, or left / right), frames: [{label, nodes, color, pad, size, labelSide}], walk: [id or {node, say, badge, hold}], walkFrom, walkGap, badgeAt, badgeSize}), heading, texts, captions, chips, caption, seconds.

The walk lights each node in turn with a gold ring, lights the arrow it came along and sends a dot along that arrow, so the viewer sees the loop cycling. A step's say shows as a caption for that step; its badge shows as a chip at badgeAt, so counter values stay readable while the path moves. captionLog answers {start. end. text} for every caption the walk shows, for narration timing.
"
Class {
	#name : 'MKFlowSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [
		'planned',
		'log'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKFlowSceneTemplate class >> kind [
	^ #flow
]

{ #category : 'accessing' }
MKFlowSceneTemplate >> captionLog [
	"one {start. end. text} per caption the walk shows, for narration and subtitles"
	^ log ifNil: [ #() ]
]

{ #category : 'timing' }
MKFlowSceneTemplate >> autoSeconds [
	planned isNil ifTrue: [ self buildTimeline ].
	^ planned
]

{ #category : 'building' }
MKFlowSceneTemplate >> build [
	| tl |
	tl := self buildTimeline.
	^ tl sceneSeconds: (scene at: 'seconds' ifAbsent: [ planned ])
]

{ #category : 'building' }
MKFlowSceneTemplate >> buildTimeline [
	| tl D last |
	tl := MKTimeline new.
	log := OrderedCollection new.
	self decorate: tl.
	D := Smalltalk at: #MKDiagrams.
	last := 0.
	(scene at: 'flows') doWithIndex: [:f :j | | p size start gap vis info ids walk |
		p := f at: 'at' ifAbsent: [ { 960. 400 } ].
		size := f at: 'size' ifAbsent: [ 36 ].
		start := f at: 'start' ifAbsent: [ 0.6 ].
		gap := f at: 'gap' ifAbsent: [ 0.8 ].
		vis := D flowVisual: tl
			nodes: ((f at: 'nodes') collect: [:n | { n at: 1. n at: 2. (n at: 3 ifAbsent: [ 'box' ]) asSymbol } ]) asArray
			edges: ((f at: 'edges') collect: [:e | e asArray ]) asArray
			at: (p at: 1) @ (p at: 2)
			size: size
			start: start
			gap: gap
			frames: (f at: 'frames' ifAbsent: [ #() ])
			rankSep: (f at: 'rankSep' ifAbsent: [ 90 ]).
		(f at: 'positions' ifAbsent: [ nil ]) ifNotNil: [:ps |
			vis positions: (ps collect: [:v | (v at: 1) @ (v at: 2)]) ].
		info := vis build.
		walk := f at: 'walk' ifAbsent: [ #() ].
		ids := walk collect: [:s | (s isString ifTrue: [ s ] ifFalse: [ s at: 'node' ]) asString ].
		ids isEmpty
			ifTrue: [ last := last max: (start + (gap * ((f at: 'nodes') size)) + 0.4) ]
			ifFalse: [ | t0 ds e wg |
				wg := f at: 'walkGap' ifAbsent: [ 0.85 ].
				t0 := f at: 'walkFrom' ifAbsent: [ start + (gap * ((f at: 'nodes') size)) ].
				ds := walk collect: [:s | s isString ifTrue: [ wg ] ifFalse: [ s at: 'hold' ifAbsent: [ wg ] ] ].
				e := D walk: tl nodes: ids info: info from: t0 durations: ds paths: vis edgePaths.
				self steps: walk from: t0 durations: ds flow: f to: tl.
				last := last max: e ] ].
	planned := (last + 0.8) max: 2.
	^ tl
]

{ #category : 'building' }
MKFlowSceneTemplate >> steps: walk from: t0 durations: ds flow: f to: tl [
	"per step: say -> a caption for that step, badge -> a chip with the counter values; both logged for narration timing"
	| t badgeAt badgeSize |
	t := t0.
	badgeAt := f at: 'badgeAt' ifAbsent: [ { 1560. 150 } ].
	badgeSize := f at: 'badgeSize' ifAbsent: [ 30 ].
	walk doWithIndex: [:s :i | | d say badge |
		d := ds at: i.
		say := s isString ifTrue: [ nil ] ifFalse: [ s at: 'say' ifAbsent: [ nil ] ].
		badge := s isString ifTrue: [ nil ] ifFalse: [ s at: 'badge' ifAbsent: [ nil ] ].
		say ifNotNil: [ self stepCaption: say to: tl from: t to: t + d. log add: { t. t + d. say } ].
		badge ifNotNil: [
			(Smalltalk at: #MKDiagrams) chip: tl text: badge size: badgeSize color: Color white stroke: self gold fill: (Color r: 0.07 g: 0.09 b: 0.15) at: (badgeAt at: 1) @ (badgeAt at: 2) from: t to: t + d + 0.12.
			log add: { t. t + d. badge } ].
		t := t + d ]
]

{ #category : 'building' }
MKFlowSceneTemplate >> stepCaption: aString to: tl from: t0 to: t1 [
	| l |
	l := self addLabel: aString size: 34 color: self grey at: 960 @ 1040 to: tl from: t0 to: t1.
	l fitScale: 1800.
	^ l
]
