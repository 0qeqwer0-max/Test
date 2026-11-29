"
brackets and centred entries of a plain grid (no highlight)
Fluent builder for the matrixBlock visual (the former class-side method MKMathVisuals class>>matrixBlock:). Setters: rows, at, cw, ch, start. start: defaults to 0.
"
Class {
	#name : 'MKMatrixBlockVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKMatrixBlockVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKMatrixBlockVisual >> rows: aValue [
	args at: #rows put: aValue
]

{ #category : 'parameters' }
MKMatrixBlockVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKMatrixBlockVisual >> cw: aValue [
	args at: #cw put: aValue
]

{ #category : 'parameters' }
MKMatrixBlockVisual >> ch: aValue [
	args at: #ch put: aValue
]

{ #category : 'parameters' }
MKMatrixBlockVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKMatrixBlockVisual >> build [
	^ self matrixBlock: (self param: #tl) rows: (self param: #rows) at: (self param: #at) cw: (self param: #cw) ch: (self param: #ch) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKMatrixBlockVisual >> matrixBlock: tl rows: rs at: p cw: cw ch: ch start: t [
	"brackets and centred entries of a plain grid (no highlight)"
	| nr nc x0 y0 |
	nr := rs size. nc := (rs collect: [:r | r size ]) max. x0 := p x - (nc * cw / 2). y0 := p y - (nr * ch / 2).
	self brackets: tl at: p w: nc * cw h: nr * ch start: t.
	rs doWithIndex: [:r :i | r doWithIndex: [:v :j | | l |
		l := (Smalltalk at: #MKDevVisuals) label: v printString size: 40 color: Color white at: (x0 + ((j - 0.5) * cw))@(y0 + ((i - 0.5) * ch)). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil ] ]
]
