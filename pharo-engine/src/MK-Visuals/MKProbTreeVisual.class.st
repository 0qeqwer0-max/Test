"
probability tree, 2 levels. bs = { {label. prob. { {label. prob}. ... } } ... }. Edges carry the probability, leaves show the product (probability of the path)
Fluent builder for the probTree visual (the former class-side method MKMathVisuals class>>probTree:). Setters: root, branches, at, dx, dy, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKProbTreeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKProbTreeVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKProbTreeVisual >> root: aValue [
	args at: #root put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> branches: aValue [
	args at: #branches put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKProbTreeVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKProbTreeVisual >> build [
	^ self probTree: (self param: #tl) root: (self param: #root) branches: (self param: #branches) at: (self param: #at) dx: (self param: #dx) dy: (self param: #dy) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKProbTreeVisual >> probTree: tl root: rt branches: bs at: p dx: dx dy: dy start: t gap: gp [
	"probability tree, 2 levels. bs = { {label. prob. { {label. prob}. ... } } ... }. Edges carry the probability, leaves show the product (probability of the path)"
	| r n y0 k |
	r := (Smalltalk at: #MKDevVisuals) box: 170 h: 60 at: p stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: r. (Smalltalk at: #MKDevVisuals) fade: r tl: tl from: t to: nil.
	((Smalltalk at: #MKDevVisuals) label: rt size: 28 color: Color white at: p) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil ].
	n := (bs inject: 0 into: [:a :b | a + b last size ]). k := 0. y0 := p y - ((n - 1) * dy / 2).
	bs doWithIndex: [:b :i | | kids mid cy bn tt |
		kids := b last. tt := t + (i * gp * 2).
		cy := y0 + ((k + ((kids size - 1) / 2)) * dy). mid := (p x + dx)@cy.
		bn := (Smalltalk at: #MKDevVisuals) box: 170 h: 60 at: mid stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.07 g: 0.12 b: 0.2). tl add: bn. (Smalltalk at: #MKDevVisuals) fade: bn tl: tl from: tt to: nil.
		((Smalltalk at: #MKDevVisuals) label: b first size: 26 color: Color white at: mid) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt to: nil ].
		(Smalltalk at: #MKDiagrams) path: tl pts: { (p x + 85)@p y. (mid x - 85)@mid y } color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: false from: tt.
		((Smalltalk at: #MKDevVisuals) label: (b at: 2) printString size: 24 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (self edgeLabelFrom: ((p x + 85)@p y) to: ((mid x - 85)@mid y))) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt to: nil ].
		kids doWithIndex: [:kd :j | | ly lp lf pr |
			ly := y0 + ((k + j - 1) * dy). lp := (p x + (dx * 2))@ly.
			(Smalltalk at: #MKDiagrams) path: tl pts: { (mid x + 85)@mid y. (lp x - 85)@ly } color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: false from: tt + gp.
			lf := (Smalltalk at: #MKDevVisuals) box: 170 h: 60 at: lp stroke: (Color r: 0.5 g: 0.9 b: 0.6) fill: (Color r: 0.07 g: 0.18 b: 0.12). tl add: lf. (Smalltalk at: #MKDevVisuals) fade: lf tl: tl from: tt + gp to: nil.
			((Smalltalk at: #MKDevVisuals) label: kd first size: 26 color: Color white at: lp) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt + gp to: nil ].
			((Smalltalk at: #MKDevVisuals) label: (kd at: 2) printString size: 24 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (self edgeLabelFrom: ((mid x + 85)@mid y) to: ((lp x - 85)@ly))) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt + gp to: nil ].
			pr := (b at: 2) * (kd at: 2).
			((Smalltalk at: #MKDevVisuals) label: '= ', ((pr * 100) roundTo: 0.01) printString, '%' size: 26 color: (Color r: 0.5 g: 0.9 b: 0.6) at: (lp x + 175)@ly) in: [:l | tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: tt + gp + 0.3 to: nil ] ].
		k := k + kids size ].
	^ t + (bs size * gp * 2) + 1

]
