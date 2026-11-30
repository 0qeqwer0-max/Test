"
Entity-relationship diagram builder (Chen notation) with positions from the layout layer. entities: and relationships: describe the model (see the setters); layout: picks the engine (#sfdp default; Graphviz, or the native fallback when Graphviz is missing); canvas: is the frame rectangle the layout is fitted into; positions: takes a positions file (MKPositionsFile or path) whose coordinates win, so a layout edited in MKLayoutEditor or numerically is drawn as saved; savePositionsTo: writes the final positions. Strong entity: box. Weak entity: double box. Attribute: ellipse; id: underlined; derived: dashed; multi-valued: double; composite: children hang on the parent attribute. Relationship: diamond, double when identifying. Cardinality labels sit next to the entity end. Shape and layout ideas follow the user's ERDEntity / ERDGraph classes (see NOTICE); this class does not contain their code.
"
Class {
	#name : 'MKErdVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'nodes',
		'edges',
		'usedIds',
		'entityIds',
		'layoutRes'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKErdVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKErdVisual >> entities: aValue [
	args at: #entities put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> relationships: aValue [
	args at: #relationships put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> canvas: aValue [
	args at: #canvas put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> layout: aValue [
	args at: #layout put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> positions: aValue [
	args at: #positions put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> savePositionsTo: aValue [
	args at: #savePositionsTo put: aValue
]

{ #category : 'parameters' }
MKErdVisual >> position: aPoint [
	"alias: centre of the fit rectangle is not moved by this; use canvas:"
	self canvas: (aPoint extent: self canvas extent)
]

{ #category : 'parameters' }
MKErdVisual >> fontSize: aNumber [
	self size: aNumber
]

{ #category : 'parameters' }
MKErdVisual >> stagger: aNumber [
	self gap: aNumber
]

{ #category : 'defaults' }
MKErdVisual >> entities [
	^ self param: #entities default: #()
]

{ #category : 'defaults' }
MKErdVisual >> relationships [
	^ self param: #relationships default: #()
]

{ #category : 'defaults' }
MKErdVisual >> canvas [
	^ self param: #canvas default: (60 @ 90 corner: 1860 @ 1020)
]

{ #category : 'defaults' }
MKErdVisual >> fontSize [
	^ self param: #size default: 24
]

{ #category : 'defaults' }
MKErdVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'defaults' }
MKErdVisual >> stepSeconds [
	^ self param: #gap default: 0.12
]

{ #category : 'defaults' }
MKErdVisual >> layoutEngine [
	| l |
	l := self param: #layout default: #sfdp.
	^ (l isKindOf: MKLayoutEngine) ifTrue: [ l ] ifFalse: [ MKLayoutEngine strategy: l ]
]

{ #category : 'defaults' }
MKErdVisual >> timeline [
	^ self param: #tl
]

{ #category : 'results' }
MKErdVisual >> nodes [
	"ordered nodes of the last build"
	^ nodes
]

{ #category : 'results' }
MKErdVisual >> edgeList [
	"{fromId. toId. label} of the last build"
	^ edges
]

{ #category : 'results' }
MKErdVisual >> layoutResult [
	"the MKLayoutResult that was drawn (fitted to the canvas, positions file applied)"
	^ layoutRes
]

{ #category : 'results' }
MKErdVisual >> idOfEntity: aName [
	^ entityIds at: aName
]

{ #category : 'results' }
MKErdVisual >> positionsFile [
	"MKPositionsFile of the drawn layout; edit it with move:to: and pass it back through positions:"
	^ MKPositionsFile fromResult: layoutRes canvas: self canvas
]

{ #category : 'results' }
MKErdVisual >> nodeIdsOf: aLabel withOwned: aBoolean [
	"ids of the entity or relationship labelled aLabel, and with aBoolean true also the attributes (and sub-attributes) that hang on it; empty when no node has that label. Available after collectNodes or build."
	| root out |
	root := nodes detect: [:n | n label = aLabel and: [ n isAttribute not ] ] ifNone: [ ^ #() ].
	out := OrderedCollection with: root id.
	aBoolean ifTrue: [ | i | i := 1. [ i <= out size ] whileTrue: [ | id | id := out at: i. nodes do: [:n | n owner = id ifTrue: [ out add: n id ] ]. i := i + 1 ] ].
	^ out asArray
]

{ #category : 'parameters' }
MKErdVisual >> model: anErdModel [
	"an MKErdModel (MK-Pipeline): sets entities: and relationships: from it"
	self entities: anErdModel entities. self relationships: anErdModel relationships
]

{ #category : 'model' }
MKErdVisual >> safeIdFor: aString prefix: p [
	| base id |
	base := p, (aString collect: [:c | c isAlphaNumeric ifTrue: [ c ] ifFalse: [ $_ ] ]).
	id := base.
	[ usedIds includes: id ] whileTrue: [ id := id, '_' ].
	usedIds add: id. ^ id
]

{ #category : 'model' }
MKErdVisual >> addNode: aNode [
	nodes add: aNode. ^ aNode
]

{ #category : 'model' }
MKErdVisual >> springLengthBetween: a and: b [
	"wanted distance in pixels between two node centres: both half sizes plus a gap"
	^ (a size x max: a size y) / 2 + ((b size x max: b size y) / 2) + 50
]

{ #category : 'model' }
MKErdVisual >> estimatedWidthOf: aString [
	^ aString size * self fontSize * 0.58
]

{ #category : 'model' }
MKErdVisual >> addAttributes: attrs owner: ownerNode [
	attrs do: [:a | | nm kd n |
		(a isString)
			ifTrue: [ nm := a. kd := #single ]
			ifFalse: [ nm := a first. kd := a size > 1 ifTrue: [ a at: 2 ] ifFalse: [ #single ] ].
		n := self addNode: (MKErdNode id: (self safeIdFor: ownerNode label, '_', nm prefix: 'A_') label: nm kind: #attribute).
		n owner: ownerNode id. n style: (kd = #composite ifTrue: [ #single ] ifFalse: [ kd ]).
		n size: ((self estimatedWidthOf: nm) + (self fontSize * 1.8)) @ (self fontSize * 1.9).
		edges add: { ownerNode id. n id. nil. self springLengthBetween: ownerNode and: n }.
		(kd = #composite and: [ a size > 2 ]) ifTrue: [
			(a at: 3) do: [:c | | cn |
				cn := self addNode: (MKErdNode id: (self safeIdFor: ownerNode label, '_', nm, '_', c prefix: 'A_') label: c kind: #attribute).
				cn owner: n id. cn style: #single.
				cn size: ((self estimatedWidthOf: c) + (self fontSize * 1.8)) @ (self fontSize * 1.9).
				edges add: { n id. cn id. nil. self springLengthBetween: n and: cn } ] ] ]
]

{ #category : 'model' }
MKErdVisual >> collectNodes [
	"entities (with their attributes) first, then relationships; a relationship that names an unknown entity is an error with its name"
	| attrsOf |
	nodes := OrderedCollection new. edges := OrderedCollection new. usedIds := Set new. entityIds := Dictionary new.
	self entities do: [:e | | n w |
		w := (e size > 2 and: [ (e at: 3) = #weak ]) .
		n := self addNode: (MKErdNode id: (self safeIdFor: e first prefix: 'E_') label: e first kind: (w ifTrue: [ #weakEntity ] ifFalse: [ #entity ])).
		entityIds at: e first put: n id.
		n size: (((self estimatedWidthOf: e first) + 50 max: 150) + (w ifTrue: [ 16 ] ifFalse: [ 0 ])) @ ((self fontSize * 2.6) + (w ifTrue: [ 16 ] ifFalse: [ 0 ])).
		self addAttributes: (e size > 1 ifTrue: [ e at: 2 ] ifFalse: [ #() ]) owner: n ].
	self relationships do: [:r | | n ids cards |
		ids := (r at: 2) collect: [:en | entityIds at: en ifAbsent: [ self error: 'relationship ', r first printString, ' names unknown entity ', en printString ] ].
		cards := r size > 2 ifTrue: [ r at: 3 ] ifFalse: [ #() ].
		n := self addNode: (MKErdNode id: (self safeIdFor: r first prefix: 'R_') label: r first kind: #relationship).
		n style: ((r size > 3 and: [ (r at: 4) == true ]) ifTrue: [ #identifying ] ifFalse: [ #plain ]).
		n size: (((self estimatedWidthOf: r first) * 1.7 + 70) + (n style = #identifying ifTrue: [ 14 ] ifFalse: [ 0 ])) @ ((self fontSize * 3) + (n style = #identifying ifTrue: [ 12 ] ifFalse: [ 0 ])).
		ids doWithIndex: [:eid :i | edges add: { n id. eid. (i <= cards size ifTrue: [ cards at: i ] ifFalse: [ nil ]). (self springLengthBetween: n and: (nodes detect: [:x | x id = eid ])) + 70 } ].
		self addAttributes: (r size > 4 ifTrue: [ r at: 5 ] ifFalse: [ #() ]) owner: n ]
]

{ #category : 'layout' }
MKErdVisual >> computeLayout [
	"auto layout (engine from layout:), fitted to canvas; a positions file (positions:) wins for the nodes it holds"
	| ids sizes auto file ps |
	ids := nodes collect: [:n | n id ].
	sizes := Dictionary new. nodes do: [:n | sizes at: n id put: n size ].
	ps := self param: #positions default: nil.
	file := ps isString ifTrue: [ MKPositionsFile readFrom: ps ] ifFalse: [ ps ].
	(file notNil and: [ (file missingFrom: ids) isEmpty ])
		ifTrue: [ layoutRes := file result copyResult. nodes do: [:n | layoutRes at: n id put: (layoutRes at: n id) size: n size ]. layoutRes name: file layoutName ]
		ifFalse: [
			auto := (self layoutEngine layoutIds: ids edges: (edges collect: [:e | { e first. e at: 2. e at: 4 } ]) sizes: sizes) fittedTo: self canvas.
			auto spreadApartBy: 30.
			layoutRes := file isNil ifTrue: [ auto ] ifFalse: [ (file mergedWith: auto ids: ids) ] ].
	(self param: #savePositionsTo default: nil) ifNotNil: [:path | self positionsFile writeTo: path ]
]

{ #category : 'drawing' }
MKErdVisual >> bg [
	^ Color r: 0.07 g: 0.09 b: 0.15
]

{ #category : 'drawing' }
MKErdVisual >> ellipseAt: c w: w h: h [
	| pts |
	pts := (0 to: 63) collect: [:i | | a | a := i * Float pi / 32. (w / 2 * a cos) @ (h / 2 * a sin) ].
	^ (MKMob new addPoly: pts closed: true; yourself) at: c; yourself
]

{ #category : 'drawing' }
MKErdVisual >> dashedEllipseAt: c w: w h: h color: col [
	| m |
	m := MKMob new.
	0 to: 11 do: [:k | m addPoly: ((0 to: 8) collect: [:j | | a | a := (k * 30 + (j * 2.0)) degreesToRadians. (c x + (w / 2 * a cos)) @ (c y + (h / 2 * a sin)) ]) closed: false ].
	m stroke: col. m width: 3. ^ m
]

{ #category : 'drawing' }
MKErdVisual >> diamondPointsAt: c w: w h: h [
	^ { c x @ (c y - (h / 2)). (c x + (w / 2)) @ c y. c x @ (c y + (h / 2)). (c x - (w / 2)) @ c y }
]

{ #category : 'drawing' }
MKErdVisual >> addShape: m at: t [
	self timeline add: m. (Smalltalk at: #MKDevVisuals) fade: m tl: self timeline from: t to: nil. ^ m
]

{ #category : 'drawing' }
MKErdVisual >> drawEntity: n at: c time: t [
	| s o |
	s := n size. n isWeak ifTrue: [ s := s - (16 @ 16) ].
	self addShape: ((Smalltalk at: #MKDevVisuals) box: s x h: s y at: c stroke: (Color r: 0.4 g: 0.8 b: 1) fill: self bg) at: t.
	n isWeak ifTrue: [ o := MKMob roundRect: s x + 16 h: s y + 16 r: 14. o at: c. o stroke: (Color r: 0.4 g: 0.8 b: 1). o width: 2. self addShape: o at: t ]
]

{ #category : 'drawing' }
MKErdVisual >> drawAttribute: n at: c time: t [
	| s col m |
	s := n size. col := Color r: 0.5 g: 0.9 b: 0.6.
	n style = #derived
		ifTrue: [ m := self ellipseAt: c w: s x h: s y. m stroke: self bg. m fill: self bg. m width: 1. self addShape: m at: t. self addShape: (self dashedEllipseAt: c w: s x h: s y color: col) at: t ]
		ifFalse: [
			m := self ellipseAt: c w: s x h: s y. m stroke: col. m fill: self bg. m width: 3. self addShape: m at: t.
			n style = #multi ifTrue: [ m := self ellipseAt: c w: s x + 14 h: s y + 14. m stroke: col. m width: 3. self addShape: m at: t ] ]
]

{ #category : 'drawing' }
MKErdVisual >> drawRelationship: n at: c time: t [
	| s col m |
	s := n size. col := Color r: 0.95 g: 0.78 b: 0.3.
	n style = #identifying ifTrue: [ s := s - (14 @ 12) ].
	m := MKMob new addPoly: (self diamondPointsAt: 0 @ 0 w: s x h: s y) closed: true; yourself. m at: c. m stroke: col. m fill: self bg. m width: 3. self addShape: m at: t.
	n style = #identifying ifTrue: [ m := MKMob new addPoly: (self diamondPointsAt: 0 @ 0 w: s x + 14 h: s y + 12) closed: true; yourself. m at: c. m stroke: col. m width: 3. self addShape: m at: t ]
]

{ #category : 'drawing' }
MKErdVisual >> drawLabelOf: n at: c time: t [
	| lb col |
	col := (n isAttribute and: [ n style = #derived ]) ifTrue: [ Color r: 0.75 g: 0.8 b: 0.9 ] ifFalse: [ Color white ].
	lb := (Smalltalk at: #MKDevVisuals) label: n label size: self fontSize color: col at: c.
	self addShape: lb at: t.
	(n isAttribute and: [ n style = #id ]) ifTrue: [ | w y |
		w := self estimatedWidthOf: n label. y := c y + (self fontSize * 0.62).
		self addShape: (((MKMob line: (c x - (w / 2)) @ y to: (c x + (w / 2)) @ y) stroke: col; width: 2; yourself)) at: t ]
]

{ #category : 'drawing' }
MKErdVisual >> drawEdge: e times: times [
	| pa pb t m |
	pa := layoutRes at: e first. pb := layoutRes at: (e at: 2).
	t := ((times at: e first) max: (times at: (e at: 2))) + 0.05.
	m := MKMob line: pa to: pb. m stroke: (Color r: 0.7 g: 0.75 b: 0.9). m width: 2.5.
	self addShape: m at: t
]

{ #category : 'drawing' }
MKErdVisual >> drawEdgeLabel: e times: times [
	| pa pb t |
	pa := layoutRes at: e first. pb := layoutRes at: (e at: 2).
	t := ((times at: e first) max: (times at: (e at: 2))) + 0.05.
	(e at: 3) ifNotNil: [:txt | | d perp q |
		"label sits 30% from the entity end, pushed to one side of the line"
		d := pa - pb.
		d r > 0 ifTrue: [ | u sz tb |
			u := d / d r. sz := layoutRes sizeOf: (e at: 2).
			tb := ((u x abs > 0.001 ifTrue: [ sz x / 2 / u x abs ] ifFalse: [ 99999 ]) min: (u y abs > 0.001 ifTrue: [ sz y / 2 / u y abs ] ifFalse: [ 99999 ])).
			q := pb + (u * (tb + (self fontSize * 1.1))).
			perp := (u y negated) @ u x.
			self addShape: ((Smalltalk at: #MKDevVisuals) label: txt asString size: self fontSize color: (Color r: 0.95 g: 0.78 b: 0.3) at: q + (perp * (self fontSize * 0.7))) at: t ] ]
]

{ #category : 'drawing' }
MKErdVisual >> drawAll [
	| times k |
	times := Dictionary new. k := 0.
	nodes do: [:n | times at: n id put: self startTime + (k * self stepSeconds). k := k + 1 ].
	edges do: [:e | self drawEdge: e times: times ].
	nodes do: [:n | | c t |
		c := layoutRes at: n id. t := times at: n id.
		n isEntity ifTrue: [ self drawEntity: n at: c time: t ].
		n isAttribute ifTrue: [ self drawAttribute: n at: c time: t ].
		n isRelationship ifTrue: [ self drawRelationship: n at: c time: t ].
		self drawLabelOf: n at: c time: t ].
	edges do: [:e | self drawEdgeLabel: e times: times ]
]

{ #category : 'operations' }
MKErdVisual >> build [
	"answers a Dictionary id -> {centre. width. height} (same shape as MKFlowVisual build). Afterwards nodes, edgeList, layoutResult and positionsFile describe what was drawn."
	| info |
	self collectNodes.
	self computeLayout.
	self drawAll.
	info := Dictionary new.
	nodes do: [:n | info at: n id put: { layoutRes at: n id. n size x. n size y } ].
	^ info
]
