"
array / memory cells with indices; returns an Array of the cell boxes
Fluent builder for the cells visual (the former class-side method MKDevVisuals class>>cells:). Setters: values, at, cell, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKCellsVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKCellsVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKCellsVisual >> values: aValue [
	args at: #values put: aValue
]

{ #category : 'parameters' }
MKCellsVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKCellsVisual >> cell: aValue [
	args at: #cell put: aValue
]

{ #category : 'parameters' }
MKCellsVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKCellsVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKCellsVisual >> build [
	^ self cells: (self param: #tl) values: (self param: #values) at: (self param: #at) cell: (self param: #cell) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKCellsVisual >> cells: tl values: vs at: pos cell: cs start: t gap: gp [
	"array / memory cells with indices; returns an Array of the cell boxes"
	| out |
	out := OrderedCollection new.
	vs doWithIndex: [:v :i | | b l ix tt p |
		p := (pos x + ((i - 1) * cs))@pos y. tt := t + ((i - 1) * gp).
		b := self box: cs - 6 h: cs - 6 at: p stroke: (Color r: 0.45 g: 0.65 b: 1) fill: (Color r: 0.1 g: 0.16 b: 0.3). tl add: b. self fade: b tl: tl from: tt to: nil.
		l := self label: v printString size: cs * 0.42 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil.
		ix := self label: (i - 1) printString size: cs * 0.28 color: (Color r: 0.55 g: 0.6 b: 0.7) at: p x@(p y + (cs * 0.72)). tl add: ix. self fade: ix tl: tl from: tt to: nil.
		out add: b ].
	^ out asArray
]
