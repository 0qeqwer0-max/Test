"
matrix times vector, step by step: for each row the row is boxed, the sum of products is written under the equation, and the result entry appears. A (nr x nc) times v (nc). Returns the end time
Fluent builder for the matVec visual (the former class-side method MKMathVisuals class>>matVec:). Setters: rows, vec, at, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKMatVecVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKMatVecVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKMatVecVisual >> rows: aValue [
	args at: #rows put: aValue
]

{ #category : 'parameters' }
MKMatVecVisual >> vec: aValue [
	args at: #vec put: aValue
]

{ #category : 'parameters' }
MKMatVecVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKMatVecVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKMatVecVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKMatVecVisual >> build [
	^ self matVec: (self param: #tl) rows: (self param: #rows) vec: (self param: #vec) at: (self param: #at) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKMatVecVisual >> matVec: tl rows: rs vec: vs at: p start: t gap: gp [
	"matrix times vector, step by step: for each row the row is boxed, the sum of products is written under the equation, and the result entry appears. A (nr x nc) times v (nc). Returns the end time"
	| nr nc cw ch ax vx rx hl res T4 |
	T4 := Smalltalk globals at: #MKWidgets.
	nr := rs size. nc := (rs at: 1) size. cw := 90. ch := 74.
	ax := p x - 330. vx := p x - 20. rx := p x + 250.
	self matrixBlock: tl rows: rs at: ax@(p y) cw: cw ch: ch start: t.
	self matrixBlock: tl rows: (vs collect: [:e | { e } ]) at: vx@(p y) cw: cw ch: ch start: t + 0.2.
	((Smalltalk at: #MKDevVisuals) label: '=' size: 56 color: Color white at: (p x + 115)@(p y)) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t + 0.4 to: nil ].
	self brackets: tl at: rx@(p y) w: cw h: nr * ch start: t + 0.4.
	res := rs collect: [:r | | s | s := 0. r doWithIndex: [:e :j | s := s + (e * (vs at: j)) ]. s ].
	rs doWithIndex: [:r :i | | ti y row e txt |
		ti := t + 1 + ((i - 1) * gp). y := p y - ((nr * ch) / 2) + ((i - 0.5) * ch).
		row := (Smalltalk at: #MKDevVisuals) box: (nc * cw) + 24 h: ch - 8 at: ax@y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.18). tl add: row. T4 show: row tl: tl from: ti to: ti + gp.
		txt := String streamContents: [:ws | r doWithIndex: [:v :j | j > 1 ifTrue: [ ws nextPutAll: ' + ' ]. ws nextPutAll: v printString; nextPutAll: '*'; nextPutAll: (vs at: j) printString ]. ws nextPutAll: ' = '; nextPutAll: (res at: i) printString ].
		((Smalltalk at: #MKDevVisuals) label: txt size: 36 color: (Color r: 0.95 g: 0.78 b: 0.3) at: p x@(p y + ((nr * ch) / 2) + 90)) in: [:l | tl add: l. T4 show: l tl: tl from: ti to: ti + gp ].
		e := (Smalltalk at: #MKDevVisuals) label: (res at: i) printString size: 44 color: (Color r: 0.5 g: 0.9 b: 0.6) at: rx@y. tl add: e. (Smalltalk at: #MKDevVisuals) fade: e tl: tl from: ti + (gp * 0.6) to: nil ].
	hl := (Smalltalk at: #MKDevVisuals) box: cw - 6 h: (nr * ch) + 4 at: vx@(p y) stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.4 g: 0.8 b: 1 alpha: 0.12). tl add: hl. T4 show: hl tl: tl from: t + 1 to: t + 1 + (nr * gp).
	^ t + 1 + (nr * gp) + 0.8
]
