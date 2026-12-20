"
gold ring that hops along the node ids (state machine / flow execution), and with paths (a flow's edge points, keyed 'from>to') the arrow it came along lights up and a dot travels along it, so the path of execution is visible. Per-step durations let the walk give a loop body more time than a jump. Setters: nodes, info, from, gap, durations, paths.
Round 23c: split into drawRing:from:to:, trailFrom:to:from:to: (lightPath: + dotAlong:) and pointOn:cum:at:, so a step can show the arrow as well as the node; durations answer per-step seconds; the old drawRing:index: and the fixed gap still work.
"
Class {
	#name : 'MKWalkVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKWalkVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKWalkVisual >> nodes: aValue [
	args at: #nodes put: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> info: aValue [
	args at: #info put: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> durations: aValue [
	"one seconds value per step; a step without one falls back to gap"
	args at: #durations put: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> paths: aValue [
	"Dictionary 'from>to' -> points of that edge (MKFlowVisual edgePaths), so the walk can travel along the arrow"
	args at: #paths put: aValue
]

{ #category : 'accessing' }
MKWalkVisual >> nodes [
	^ self param: #nodes
]

{ #category : 'accessing' }
MKWalkVisual >> info [
	^ self param: #info
]

{ #category : 'accessing' }
MKWalkVisual >> startTime [
	^ self param: #from default: 0
]

{ #category : 'accessing' }
MKWalkVisual >> stepSeconds [
	^ self param: #gap default: 0.6
]

{ #category : 'accessing' }
MKWalkVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKWalkVisual >> startTime: aValue [
	self from: aValue
]

{ #category : 'parameters' }
MKWalkVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKWalkVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'operations' }
MKWalkVisual >> build [
	| ds t |
	ds := self param: #durations default: nil.
	ds isNil ifTrue: [ ^ self buildEvenly ].
	t := self startTime.
	self nodes doWithIndex: [:v :i | | d |
		d := self durationAt: i.
		self drawRing: v from: t to: t + d.
		i > 1 ifTrue: [ self trailFrom: (self nodes at: i - 1) to: v from: t to: t + d ].
		t := t + d ].
	^ t
]

{ #category : 'operations' }
MKWalkVisual >> buildEvenly [
	"no per-step durations: every step takes gap and the end time is start + n * gap, the same numbers as before durations existed"
	| t gp |
	t := self startTime. gp := self stepSeconds.
	self nodes doWithIndex: [:v :i | | t0 |
		t0 := t + ((i - 1) * gp).
		self drawRing: v from: t0 to: t0 + gp.
		i > 1 ifTrue: [ self trailFrom: (self nodes at: i - 1) to: v from: t0 to: t0 + gp ] ].
	^ t + (self nodes size * gp)
]

{ #category : 'private' }
MKWalkVisual >> durationAt: i [
	| ds |
	ds := self param: #durations default: nil.
	(ds notNil and: [ i <= ds size ]) ifTrue: [ ^ ds at: i ].
	^ self stepSeconds
]

{ #category : 'private' }
MKWalkVisual >> drawRing: v index: i [
	| t gp |
	t := self startTime. gp := self stepSeconds.
	self drawRing: v from: t + ((i - 1) * gp) to: t + (i * gp)
]

{ #category : 'private' }
MKWalkVisual >> drawRing: v from: t0 to: t1 [
	| f r |
	f := self info at: v.
	r := self dev box: ((f at: 2) + 14) h: ((f at: 3) + 14) at: f first stroke: (Color r: 1 g: 0.82 b: 0.25) fill: (Color r: 1 g: 0.82 b: 0.25 alpha: 0.18).
	r width: 6. self timeline add: r.
	self dev fade: r tl: self timeline from: t0 to: t1
]

{ #category : 'private' }
MKWalkVisual >> trailFrom: a to: b from: t0 to: t1 [
	"the arrow the walk just used: lit for the step, with a dot running along it"
	| pts |
	pts := self pathFrom: a to: b.
	pts isNil ifTrue: [ ^ self ].
	self lightPath: pts from: t0 to: t1.
	self dotAlong: pts from: t0 to: t1
]

{ #category : 'private' }
MKWalkVisual >> pathFrom: a to: b [
	| ps |
	ps := self param: #paths default: nil.
	ps isNil ifTrue: [ ^ nil ].
	^ ps at: (a asString, '>', b asString) ifAbsent: [ nil ]
]

{ #category : 'private' }
MKWalkVisual >> lightPath: pts from: t0 to: t1 [
	| m |
	m := MKMob polyline: pts. m stroke: (Color r: 1 g: 0.82 b: 0.25). m width: 5.
	self timeline add: m.
	self dev fade: m tl: self timeline from: t0 to: t1 + 0.15
]

{ #category : 'private' }
MKWalkVisual >> dotAlong: pts from: t0 to: t1 [
	"a dot that runs from the tail of the arrow to its head during the step"
	| cum total n r |
	cum := OrderedCollection new. total := 0. cum add: 0.
	2 to: pts size do: [:k | total := total + ((pts at: k) - (pts at: (k - 1))) r. cum add: total ].
	total < 1 ifTrue: [ ^ self ].
	n := ((t1 - t0) * 24) rounded max: 8.
	r := 7.
	1 to: n do: [:k | | u p tt d |
		u := k / n.
		p := self pointOn: pts cum: cum at: total * u.
		tt := t0 + ((t1 - t0) * u).
		d := MKMob dot: r. d at: p. d stroke: (Color r: 1 g: 0.82 b: 0.25). d fill: (Color r: 1 g: 0.82 b: 0.25).
		self timeline add: d.
		self dev show: d tl: self timeline from: tt to: tt + 0.22 ]
]

{ #category : 'private' }
MKWalkVisual >> pointOn: pts cum: cum at: d [
	| i |
	d <= 0 ifTrue: [ ^ pts first ].
	i := 1.
	[ i < (cum size - 1) and: [ (cum at: (i + 1)) < d ] ] whileTrue: [ i := i + 1 ].
	i >= (cum size) ifTrue: [ ^ pts last ].
	^ (pts at: i) + (((pts at: (i + 1)) - (pts at: i)) * ((d - (cum at: i)) / ((cum at: (i + 1)) - (cum at: i))))
]
