"
draw a tree with treeLayout:; answers node -> screen point.
Fluent builder for the tree visual (the former class-side method MKDevVisuals class>>tree:). Setters: children, root, at, dx, dy, start, gap. Defaults: at 960@200, dx 120, dy 120, start 0, gap 0.5. Aliases: position:, horizontalSpacing:, verticalSpacing:, stagger:. Round 3: the drawing is split into small steps (layoutPoints, revealOrder, drawEdgesFrom:at:, drawNode:at:).
"
Class {
	#name : 'MKTreeVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'points'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTreeVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKTreeVisual >> children: aValue [
	args at: #children put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> root: aValue [
	args at: #root put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKTreeVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> horizontalSpacing: aNumber [
	self dx: aNumber
]

{ #category : 'parameters' }
MKTreeVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> verticalSpacing: aNumber [
	self dy: aNumber
]

{ #category : 'parameters' }
MKTreeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> stagger: seconds [
	self gap: seconds
]

{ #category : 'accessing' }
MKTreeVisual >> childrenMap [
	^ self param: #children
]

{ #category : 'accessing' }
MKTreeVisual >> rootNode [
	^ self param: #root
]

{ #category : 'accessing' }
MKTreeVisual >> position [
	^ self param: #at default: 960 @ 200
]

{ #category : 'accessing' }
MKTreeVisual >> horizontalSpacing [
	^ self param: #dx default: 120
]

{ #category : 'accessing' }
MKTreeVisual >> verticalSpacing [
	^ self param: #dy default: 120
]

{ #category : 'accessing' }
MKTreeVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKTreeVisual >> stepSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'operations' }
MKTreeVisual >> build [
	"draws the tree; answers node -> screen point"
	self layoutPoints.
	self revealOrder doWithIndex: [:v :i | | tt |
		tt := self startTime + ((i - 1) * self stepSeconds).
		self drawEdgesFrom: v at: tt.
		self drawNode: v at: tt ].
	^ points
]

{ #category : 'layout' }
MKTreeVisual >> layoutPoints [
	| lay pos |
	lay := self treeLayout: self childrenMap root: self rootNode. points := Dictionary new. pos := self position.
	lay keysAndValuesDo: [:k :v | points at: k put: (pos x + (v x * self horizontalSpacing)) @ (pos y + (v y * self verticalSpacing)) ]
]

{ #category : 'layout' }
MKTreeVisual >> revealOrder [
	"breadth first from the root, at most 100 nodes"
	| order ch |
	ch := self childrenMap. order := OrderedCollection new. order add: self rootNode.
	1 to: 100 do: [:k | k <= order size ifTrue: [ order addAll: (ch at: (order at: k) ifAbsent: [ #() ]) ] ].
	^ order
]

{ #category : 'drawing' }
MKTreeVisual >> drawEdgesFrom: v at: tt [
	| tl p |
	tl := self timeline. p := points at: v.
	(self childrenMap at: v ifAbsent: [ #() ]) do: [:c2 | | ln |
		ln := MKMob line: p to: (points at: c2). ln stroke: (Color r: 0.5 g: 0.55 b: 0.7). ln width: 3.
		tl add: ln. self fade: ln tl: tl from: tt + self stepSeconds to: nil ]
]

{ #category : 'drawing' }
MKTreeVisual >> drawNode: v at: tt [
	| tl p c l |
	tl := self timeline. p := points at: v.
	c := MKMob circle: 30. c at: p. c stroke: (Color r: 0.95 g: 0.78 b: 0.3). c fill: (Color r: 0.2 g: 0.17 b: 0.08). c width: 3.
	tl add: c. self fade: c tl: tl from: tt to: nil.
	l := self label: v printString size: 28 color: Color white at: p.
	tl add: l. self fade: l tl: tl from: tt to: nil
]

{ #category : 'accessing' }
MKTreeVisual >> timeline [
	^ self param: #tl
]
