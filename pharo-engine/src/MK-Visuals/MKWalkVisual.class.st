"
gold ring that hops along the node ids (state machine / flow execution)
Fluent builder for the walk visual (the former class-side method MKDiagrams class>>walk:). Setters: nodes, info, from, gap.
"
Class {
	#name : 'MKWalkVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKWalkVisual class >> home [
	^ MKDiagrams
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

{ #category : 'operations' }
MKWalkVisual >> build [
	^ self walk: (self param: #tl) nodes: (self param: #nodes) info: (self param: #info) from: (self param: #from) gap: (self param: #gap)
]

{ #category : 'private' }
MKWalkVisual >> walk: tl nodes: path info: info from: t gap: gp [
	"gold ring that hops along the node ids (state machine / flow execution)"
	path doWithIndex: [:v :i | | f r |
		f := info at: v. r := MKDevVisuals box: (f at: 2) + 14 h: (f at: 3) + 14 at: f first stroke: (Color r: 1 g: 0.82 b: 0.25) fill: (Color r: 1 g: 0.82 b: 0.25 alpha: 0.18). r width: 6. tl add: r.
		MKDevVisuals fade: r tl: tl from: t + ((i - 1) * gp) to: t + (i * gp) ].
	^ t + (path size * gp)
]
