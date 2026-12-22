"
A topic tree: boxed labels, a tidy layout (leaves take the horizontal slots in order, every parent sits centred over its children), elbow connectors and a staged reveal. Nodes are nested: {id. 'label'. {children}} or {id. 'label'}. Setters: nodes, at, size, dx, dy, start, gap, groups, focus.

groups (list of {ids: [...]. at: seconds}) gives explicit reveal times; without it the tree is revealed depth by depth (start + depth * gap). focus (a list of ids) accents those nodes and greys the rest, so a branch can be pointed at without moving the camera. build answers id -> centre point.
"
Class {
	#name : 'MKTopicTreeVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'points',
		'sizes',
		'parents',
		'depths',
		'order',
		'kids',
		'labels'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTopicTreeVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKTopicTreeVisual >> nodes: aValue [
	args at: #nodes put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKTopicTreeVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> groups: aValue [
	args at: #groups put: aValue
]

{ #category : 'parameters' }
MKTopicTreeVisual >> focus: aValue [
	args at: #focus put: aValue
]

{ #category : 'accessing' }
MKTopicTreeVisual >> nodes [
	^ self param: #nodes
]

{ #category : 'accessing' }
MKTopicTreeVisual >> position [
	^ self param: #at default: 960 @ 160
]

{ #category : 'accessing' }
MKTopicTreeVisual >> fontSize [
	^ self param: #size default: 24
]

{ #category : 'accessing' }
MKTopicTreeVisual >> horizontalGap [
	^ self param: #dx default: 30
]

{ #category : 'accessing' }
MKTopicTreeVisual >> verticalGap [
	^ self param: #dy default: 110
]

{ #category : 'accessing' }
MKTopicTreeVisual >> startTime [
	^ self param: #start default: 0.3
]

{ #category : 'accessing' }
MKTopicTreeVisual >> stepSeconds [
	^ self param: #gap default: 0.4
]

{ #category : 'accessing' }
MKTopicTreeVisual >> groups [
	^ self param: #groups default: nil
]

{ #category : 'accessing' }
MKTopicTreeVisual >> focus [
	^ self param: #focus default: #()
]

{ #category : 'accessing' }
MKTopicTreeVisual >> timeline [
	^ self param: #tl
]

{ #category : 'accessing' }
MKTopicTreeVisual >> points [
	^ points
]

{ #category : 'operations' }
MKTopicTreeVisual >> build [
	"lays the tree out, then reveals it; answers id -> centre point"
	self walk.
	self layout.
	self draw.
	^ points
]

{ #category : 'layout' }
MKTopicTreeVisual >> walk [
	"depth first: order, parents, depths and label sizes"
	points := Dictionary new. sizes := Dictionary new. parents := Dictionary new. depths := Dictionary new.
	kids := Dictionary new. labels := Dictionary new.
	order := OrderedCollection new.
	self nodes do: [:n | self walk: n depth: 0 parent: nil ]
]

{ #category : 'layout' }
MKTopicTreeVisual >> walk: aNode depth: d parent: p [
	| id label ks |
	id := aNode at: 1. label := (aNode at: 2) asString.
	(depths includesKey: id) ifTrue: [ self error: 'duplicate node id: ', id asString ].
	ks := aNode size > 2 ifTrue: [ aNode at: 3 ] ifFalse: [ #() ].
	order add: id. parents at: id put: p. depths at: id put: d. labels at: id put: label.
	kids at: id put: (ks collect: [:k | k at: 1 ]).
	sizes at: id put: ((MKMob text: label size: self fontSize) textWidth + (self fontSize * 1.4)) @ (self fontSize * 1.9).
	ks do: [:k | self walk: k depth: d + 1 parent: id ]
]

{ #category : 'layout' }
MKTopicTreeVisual >> layout [
	"leaves take the slots in order; a parent is centred over its first and last child. direction down (default) puts levels down the page and siblings across it; right puts levels to the right and siblings down the page, which turns a very wide tree into a tall poster"
	| cursor pos down |
	down := self direction ~= 'right'.
	cursor := 0.
	pos := self position.
	order do: [:id | | ks sz along |
		ks := self childrenOf: id.
		sz := sizes at: id.
		ks isEmpty ifTrue: [
			along := down ifTrue: [ sz x ] ifFalse: [ sz y ].
			points at: id put: (down
				ifTrue: [ (cursor + (along / 2)) @ (pos y + ((depths at: id) * self verticalGap)) ]
				ifFalse: [ (pos x + (self levelX: (depths at: id))) @ (cursor + (along / 2)) ]).
			cursor := cursor + along + self horizontalGap ] ].
	order reverse do: [:id | | ks mid |
		ks := self childrenOf: id.
		ks isEmpty ifFalse: [
			down
				ifTrue: [
					mid := (((points at: ks first) x) + ((points at: ks last) x)) / 2.
					points at: id put: mid @ (pos y + ((depths at: id) * self verticalGap)) ]
				ifFalse: [
					mid := (((points at: ks first) y) + ((points at: ks last) y)) / 2.
					points at: id put: (pos x + (self levelX: (depths at: id))) @ mid ] ] ].
	order isEmpty ifFalse: [
		down
			ifTrue: [ | minX maxX |
				minX := (points keys collect: [:k | (points at: k) x - ((sizes at: k) x / 2) ]) min.
				maxX := (points keys collect: [:k | (points at: k) x + ((sizes at: k) x / 2) ]) max.
				points keys do: [:k | points at: k put: ((points at: k) x - ((minX + maxX) / 2) + pos x) @ (points at: k) y ] ]
			ifFalse: [ | minY maxY |
				minY := (points keys collect: [:k | (points at: k) y - ((sizes at: k) y / 2) ]) min.
				maxY := (points keys collect: [:k | (points at: k) y + ((sizes at: k) y / 2) ]) max.
				points keys do: [:k | points at: k put: (points at: k) x @ ((points at: k) y - ((minY + maxY) / 2) + pos y) ] ] ]
]

{ #category : 'layout' }
MKTopicTreeVisual >> extent [
	"the box bounds of the whole tree, so a still can size its canvas to fit"
	| x0 y0 x1 y1 |
	x0 := (points keys collect: [:k | (points at: k) x - ((sizes at: k) x / 2) ]) min.
	x1 := (points keys collect: [:k | (points at: k) x + ((sizes at: k) x / 2) ]) max.
	y0 := (points keys collect: [:k | (points at: k) y - ((sizes at: k) y / 2) ]) min.
	y1 := (points keys collect: [:k | (points at: k) y + ((sizes at: k) y / 2) ]) max.
	^ Rectangle origin: x0 @ y0 corner: x1 @ y1
]

{ #category : 'accessing' }
MKTopicTreeVisual >> direction [
	^ self param: #direction default: 'down'
]

{ #category : 'parameters' }
MKTopicTreeVisual >> direction: aString [
	args at: #direction put: aString asString
]

{ #category : 'layout' }
MKTopicTreeVisual >> childrenOf: anId [
	^ kids at: anId ifAbsent: [ #() ]
]

{ #category : 'drawing' }
MKTopicTreeVisual >> draw [
	"connectors first, then every box and label, so no line is drawn over a box"
	| tl |
	tl := self timeline.
	order do: [:id | self drawEdgeTo: id to: tl ].
	order do: [:id | | t p sz dim f box lb |
		t := self timeOf: id.
		p := points at: id. sz := sizes at: id.
		dim := self focus notEmpty and: [ (self focus includes: id) not ].
		f := dim ifTrue: [ Color r: 0.16 g: 0.18 b: 0.24 ] ifFalse: [ Color r: 0.08 g: 0.1 b: 0.17 ].
		box := MKMob roundRect: sz x h: sz y r: 10. box at: p. box fill: f.
		box stroke: (dim ifTrue: [ Color r: 0.4 g: 0.44 b: 0.55 ] ifFalse: [ Color r: 0.4 g: 0.8 b: 1 ]).
		box width: 2. tl add: box.
		(Smalltalk at: #MKDevVisuals) fade: box tl: tl from: t to: nil.
		lb := (Smalltalk at: #MKDevVisuals) label: (self labelOf: id) size: self fontSize color: (dim ifTrue: [ Color r: 0.6 g: 0.64 b: 0.72 ] ifFalse: [ Color white ]) at: p.
		tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: t to: nil ]
]

{ #category : 'drawing' }
MKTopicTreeVisual >> drawEdgeTo: anId to: tl [
	| pa pp p sz ln dim t |
	pa := self parentOf: anId.
	pa ifNil: [ ^ self ].
	pp := points at: pa. p := points at: anId. sz := sizes at: anId.
	dim := self focus notEmpty and: [ (self focus includes: anId) not ].
	self direction = 'right'
		ifTrue: [ | midX |
			midX := ((pp x + ((self sizeOf: pa) x / 2)) + (p x - (sz x / 2))) / 2.
			ln := MKMob polyline: { (pp x + ((self sizeOf: pa) x / 2)) @ pp y. midX @ pp y. midX @ p y. (p x - (sz x / 2)) @ p y } ]
		ifFalse: [ | midY |
			midY := ((pp y + ((self sizeOf: pa) y / 2)) + (p y - (sz y / 2))) / 2.
			ln := MKMob polyline: { pp x @ (pp y + ((self sizeOf: pa) y / 2)). pp x @ midY. p x @ midY. p x @ (p y - (sz y / 2)) } ].
	ln stroke: (dim ifTrue: [ Color r: 0.35 g: 0.4 b: 0.5 ] ifFalse: [ Color r: 0.5 g: 0.55 b: 0.7 ]). ln width: 2.
	tl add: ln.
	t := self timeOf: anId.
	(Smalltalk at: #MKDevVisuals) fade: ln tl: tl from: t to: nil
]

{ #category : 'drawing' }
MKTopicTreeVisual >> sizeOf: anId [
	^ sizes at: anId
]

{ #category : 'drawing' }
MKTopicTreeVisual >> parentOf: anId [
	^ parents at: anId ifAbsent: [ nil ]
]

{ #category : 'drawing' }
MKTopicTreeVisual >> labelOf: anId [
	^ labels at: anId ifAbsent: [ anId asString ]
]

{ #category : 'timing' }
MKTopicTreeVisual >> timeOf: anId [
	"reveal time of a node: its group's time, or start + depth * gap"
	| g |
	depths ifNil: [ self walk ].
	g := self groups.
	g ifNotNil: [
		g do: [:grp | ((grp at: 'ids') includes: anId) ifTrue: [ ^ (grp at: 'at') asNumber ] ] ].
	^ self startTime + ((depths at: anId) * self stepSeconds)
]

{ #category : 'layout' }
MKTopicTreeVisual >> levelX: aDepth [
	"levels to the right: each level starts after the widest box of the level before it, so a long label never runs into the next column"
	| x d w |
	x := 0. d := 0.
	[ d < aDepth ] whileTrue: [
		w := order inject: 0 into: [:a :k | (depths at: k) = d ifTrue: [ a max: (sizes at: k) x ] ifFalse: [ a ] ].
		x := x + w + self horizontalGap.
		d := d + 1 ].
	^ x
]
