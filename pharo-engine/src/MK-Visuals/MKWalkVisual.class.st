"
gold ring that hops along the node ids (state machine / flow execution)
Fluent builder for the walk visual (the former class-side method MKDiagrams class>>walk:). Setters: nodes, info, from, gap.
Round 5: split into drawRing:index: with defaults (from 0, gap 0.6) and aliases startTime:, stagger:.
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
	self nodes doWithIndex: [:v :i | self drawRing: v index: i ].
	^ self startTime + (self nodes size * self stepSeconds)
]

{ #category : 'private' }
MKWalkVisual >> drawRing: v index: i [
	| f r t gp |
	t := self startTime. gp := self stepSeconds.
	f := self info at: v. r := self dev box: (f at: 2) + 14 h: (f at: 3) + 14 at: f first stroke: (Color r: 1 g: 0.82 b: 0.25) fill: (Color r: 1 g: 0.82 b: 0.25 alpha: 0.18). r width: 6. self timeline add: r.
	self dev fade: r tl: self timeline from: t + ((i - 1) * gp) to: t + (i * gp)
]
