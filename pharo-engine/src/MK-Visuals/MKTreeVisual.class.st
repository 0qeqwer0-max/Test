"
draw a tree with treeLayout:; returns node -> screen point
Fluent builder for the tree visual (the former class-side method MKDevVisuals class>>tree:). Setters: children, root, at, dx, dy, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKTreeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTreeVisual class >> home [
	^ MKDevVisuals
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
MKTreeVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTreeVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKTreeVisual >> build [
	^ self tree: (self param: #tl) children: (self param: #children) root: (self param: #root) at: (self param: #at) dx: (self param: #dx) dy: (self param: #dy) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKTreeVisual >> tree: tl children: ch root: r at: pos dx: dx dy: dy start: t gap: gp [
	"draw a tree with treeLayout:; returns node -> screen point"
	| lay pts order |
	lay := self treeLayout: ch root: r. pts := Dictionary new.
	lay keysAndValuesDo: [:k :v | pts at: k put: (pos x + (v x * dx))@(pos y + (v y * dy)) ].
	order := OrderedCollection new. order add: r.
	1 to: 100 do: [:k | k <= order size ifTrue: [ order addAll: (ch at: (order at: k) ifAbsent: [ #() ]) ] ].
	order doWithIndex: [:v :i | | tt p c l |
		tt := t + ((i - 1) * gp). p := pts at: v.
		(ch at: v ifAbsent: [ #() ]) do: [:c2 | | ln | ln := MKMob line: p to: (pts at: c2). ln stroke: (Color r: 0.5 g: 0.55 b: 0.7). ln width: 3. tl add: ln. self fade: ln tl: tl from: tt + gp to: nil ].
		c := MKMob circle: 30. c at: p. c stroke: (Color r: 0.95 g: 0.78 b: 0.3). c fill: (Color r: 0.2 g: 0.17 b: 0.08). c width: 3. tl add: c. self fade: c tl: tl from: tt to: nil.
		l := self label: v printString size: 28 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil ].
	^ pts
]
