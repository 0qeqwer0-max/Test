"
matrix with square brackets (Manim Matrix: bracket + entries on a grid; Manim default h_buff 1.3, v_buff 0.8 in text heights). cs = {cell w. cell h}; hl = {row. col} cells to ring or nil. Returns the point of each cell centre as Array of Arrays
Fluent builder for the matrix visual (the former class-side method MKMathVisuals class>>matrix:). Setters: rows, at, cell, size, start, gap, hl. start: defaults to 0.
"
Class {
	#name : 'MKMatrixVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKMatrixVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKMatrixVisual >> rows: aValue [
	args at: #rows put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> cell: aValue [
	args at: #cell put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKMatrixVisual >> hl: aValue [
	args at: #hl put: aValue
]

{ #category : 'operations' }
MKMatrixVisual >> build [
	^ self matrix: (self param: #tl) rows: (self param: #rows) at: (self param: #at) cell: (self param: #cell) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap) hl: (self param: #hl)
]

{ #category : 'private' }
MKMatrixVisual >> matrix: tl rows: rs at: p cell: cs size: px start: t gap: gp hl: hl [
	"matrix with square brackets (Manim Matrix: bracket + entries on a grid; Manim default h_buff 1.3, v_buff 0.8 in text heights). cs = {cell w. cell h}; hl = {row. col} cells to ring or nil. Returns the point of each cell centre as Array of Arrays"
	| nr nc w h x0 y0 pts |
	nr := rs size. nc := (rs collect: [:r | r size ]) max. w := nc * cs first. h := nr * (cs at: 2). x0 := p x - (w / 2). y0 := p y - (h / 2). pts := OrderedCollection new.
	{ -1. 1 } do: [:sd | | bx pl |
		bx := p x + (sd * ((w / 2) + 18)).
		pl := MKMob polyline: { (bx - (sd * 14))@(y0 - 8). bx@(y0 - 8). bx@(y0 + h + 8). (bx - (sd * 14))@(y0 + h + 8) }. pl stroke: Color white. pl width: 4. tl add: pl. (Smalltalk at: #MKDevVisuals) fade: pl tl: tl from: t to: nil ].
	rs doWithIndex: [:r :i | | row | row := OrderedCollection new.
		r doWithIndex: [:v :j | | c l tt |
			c := (x0 + ((j - 0.5) * cs first))@(y0 + ((i - 0.5) * (cs at: 2))). row add: c. tt := t + 0.2 + (((i - 1) * nc) + (j - 1) * gp).
			l := (Smalltalk at: #MKDevVisuals) label: v asString size: px color: Color white at: c. tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt to: nil ].
		pts add: row asArray ].
	hl notNil ifTrue: [ | c b | c := (pts at: hl first) at: hl last. b := (Smalltalk at: #MKDevVisuals) box: cs first - 10 h: (cs at: 2) - 10 at: c stroke: (Color r: 1 g: 0.45 b: 0.45) fill: (Color r: 1 g: 0.3 b: 0.3 alpha: 0.2). b width: 4. tl add: b. (Smalltalk at: #MKDevVisuals) fade: b tl: tl from: t + 0.4 + (nr * nc * gp) to: nil ].
	^ pts asArray
]
