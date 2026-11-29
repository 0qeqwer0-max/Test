"
algebra solving chain: each step = {equation text. note}. Equations stack downward, centred on p x, a short connector between them, the note (what was done) in gold to the right. Returns the end time
Fluent builder for the solveChain visual (the former class-side method MKMathVisuals class>>solveChain:). Setters: steps, at, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKSolveChainVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKSolveChainVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKSolveChainVisual >> steps: aValue [
	args at: #steps put: aValue
]

{ #category : 'parameters' }
MKSolveChainVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKSolveChainVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKSolveChainVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKSolveChainVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKSolveChainVisual >> build [
	^ self solveChain: (self param: #tl) steps: (self param: #steps) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKSolveChainVisual >> solveChain: tl steps: ss at: p size: px start: t gap: gp [
	"algebra solving chain: each step = {equation text. note}. Equations stack downward, centred on p x, a short connector between them, the note (what was done) in gold to the right. Returns the end time"
	| step |
	step := px * 1.9.
	ss doWithIndex: [:s :i | | y tt l n |
		y := p y + ((i - 1) * step). tt := t + ((i - 1) * gp).
		l := (Smalltalk at: #MKDevVisuals) label: s first size: px color: Color white at: p x@y. tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt to: nil.
		i > 1 ifTrue: [ | c | c := MKMob line: p x@(y - step + (px * 0.7)) to: p x@(y - (px * 0.7)). c stroke: (Color r: 0.5 g: 0.55 b: 0.7). c width: 3. tl add: c. (Smalltalk at: #MKDevVisuals) fade: c tl: tl from: tt to: nil ].
		(s at: 2) notNil ifTrue: [ n := (Smalltalk at: #MKDevVisuals) label: (s at: 2) size: px * 0.6 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (p x + 330)@(y - (step / 2)). tl add: n. (Smalltalk at: #MKDevVisuals) fade: n tl: tl from: tt - 0.1 to: nil ] ].
	^ t + (ss size * gp) + 0.8
]
