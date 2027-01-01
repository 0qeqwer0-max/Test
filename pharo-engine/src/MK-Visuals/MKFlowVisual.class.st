"
mermaid/dagre-style flowchart, top to bottom. nodes {id. label. kind(#box #round #diamond)}, edges {from. to. label}. Ranks = dagre longest path, order = barycenter sweeps, orthogonal rounded edges (back edges go around the right side). at = top-centre. build answers a Dictionary id -> {centre. w. h}.
Explicit placement: when positions is a Dictionary id -> point, the ranks are taken from the y order and every node is placed at its given point, so a small diagram can be laid out by hand instead of by dagre; an edge may then carry a lane (4th element, a number = the x of its vertical run, or #left / #right) so a return arrow or a skip arrow runs in its own lane. Fluent builder (the former class-side method MKDiagrams class>>flow:). Setters: nodes, edges, at (alias position), size (alias fontSize), start, gap (alias stagger). Defaults: at 960@200, size 30, start 0, gap 0.5. Round 3: the layout is split into small steps (computeRanks, orderLayers, sizeNodes, placeNodes, drawNodes, drawForwardEdges, drawBackEdges) and edge labels that would overlap are moved sideways.
"
Class {
	#name : 'MKFlowVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'ids',
		'rank',
		'backEdges',
		'forwardEdges',
		'layers',
		'info',
		'maxH',
		'placedLabels',
		'edgePaths'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKFlowVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKFlowVisual >> nodes: aValue [
	args at: #nodes put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> edges: aValue [
	args at: #edges put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKFlowVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> fontSize: aNumber [
	self size: aNumber
]

{ #category : 'parameters' }
MKFlowVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> stagger: seconds [
	self gap: seconds
]

{ #category : 'accessing' }
MKFlowVisual >> nodes [
	^ self param: #nodes
]

{ #category : 'accessing' }
MKFlowVisual >> edges [
	^ self param: #edges
]

{ #category : 'accessing' }
MKFlowVisual >> position [
	^ self param: #at default: 960 @ 200
]

{ #category : 'accessing' }
MKFlowVisual >> fontSize [
	^ self param: #size default: 30
]

{ #category : 'accessing' }
MKFlowVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKFlowVisual >> stepSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'accessing' }
MKFlowVisual >> timeline [
	^ self param: #tl
]

{ #category : 'operations' }
MKFlowVisual >> build [
	self positions
		ifNil: [ self computeRanks. self orderLayers ]
		ifNotNil: [ self computeRanksFromPositions ].
	self sizeNodes.
	self placeNodes.
	self drawFrames.
	self drawNodes.
	placedLabels := OrderedCollection new.
	self positions
		ifNil: [ self drawForwardEdges. self drawBackEdges ]
		ifNotNil: [ self drawPlacedEdges ].
	^ info
]

{ #category : 'parameters' }
MKFlowVisual >> positions: aValue [
	"Dictionary id -> point: place every node there instead of laying the diagram out"
	args at: #positions put: aValue
]

{ #category : 'accessing' }
MKFlowVisual >> positions [
	^ self param: #positions default: nil
]

{ #category : 'layout' }
MKFlowVisual >> computeRanksFromPositions [
	"hand placement: the rank of a node is its row in the y order, so fades and timings still run top to bottom"
	| ys |
	ids := self nodes collect: [:n | n first ].
	rank := Dictionary new. backEdges := OrderedCollection new. forwardEdges := OrderedCollection new.
	ys := ((self nodes collect: [:n | (self positionOf: n first) y ]) asSortedCollection: [:a :b | a <= b ]) asArray.
	self nodes do: [:n | rank at: n first put: ((ys indexOf: (self positionOf: n first) y) - 1) ].
	self edges do: [:e |
		((self positionOf: (e at: 2)) y > (self positionOf: e first) y)
			ifTrue: [ forwardEdges add: e ]
			ifFalse: [ backEdges add: e ] ].
	maxH := self fontSize * 2.4.
	layers := Dictionary new
]

{ #category : 'layout' }
MKFlowVisual >> computeRanks [
	| rr |
	ids := self nodes collect: [:n | n first ].
	rr := self rankOf: ids edges: self edges.
	rank := rr first. backEdges := rr at: 2. forwardEdges := rr at: 3.
	maxH := self fontSize * 2.4.
	layers := Dictionary new.
	ids do: [:i | (layers at: (rank at: i) ifAbsentPut: [ OrderedCollection new ]) add: i ]
]

{ #category : 'layout' }
MKFlowVisual >> orderLayers [
	"barycenter ordering: sweep down then up twice (dagre order/barycenter.js)"
	1 to: 4 do: [:sweep | | rs down |
		down := sweep odd. rs := (layers keys asSortedCollection) asArray. down ifFalse: [ rs := rs reverse ].
		rs do: [:r | self orderLayer: r down: down ] ]
]

{ #category : 'layout' }
MKFlowVisual >> orderLayer: r down: down [
	| nb idx |
	nb := Dictionary new. idx := Dictionary new. (layers at: r) doWithIndex: [:v :j | idx at: v put: j ].
	(layers at: r) do: [:v | nb at: v put: (self barycenterOf: v inLayer: r down: down default: (idx at: v)) ].
	(layers at: r) sort: [:a :b | ((nb at: a) < (nb at: b)) or: [ ((nb at: a) = (nb at: b)) and: [ (idx at: a) <= (idx at: b) ] ] ]
]

{ #category : 'layout' }
MKFlowVisual >> barycenterOf: v inLayer: r down: down default: d [
	| s c |
	s := 0. c := 0.
	forwardEdges do: [:e | | other |
		other := down ifTrue: [ (e at: 2) = v ifTrue: [ e first ] ifFalse: [ nil ] ] ifFalse: [ e first = v ifTrue: [ e at: 2 ] ifFalse: [ nil ] ].
		(other notNil and: [ (rank at: other) = (down ifTrue: [ r - 1 ] ifFalse: [ r + 1 ]) ]) ifTrue: [ s := s + ((layers at: (rank at: other)) indexOf: other). c := c + 1 ] ].
	^ c = 0 ifTrue: [ d ] ifFalse: [ s / c ]
]

{ #category : 'layout' }
MKFlowVisual >> sizeNodes [
	| px |
	px := self fontSize. info := Dictionary new.
	self nodes do: [:n | | w |
		w := ((n at: 2) size * px * 0.62) + 60. (n at: 3) = #diamond ifTrue: [ w := w * 1.5 ].
		info at: n first put: { 0 @ 0. w max: 130. (n at: 3) = #diamond ifTrue: [ maxH * 1.5 ] ifFalse: [ maxH ] } ]
]

{ #category : 'layout' }
MKFlowVisual >> placeNodes [
	| nodesep ranksep pos |
	self positions ifNotNil: [
		self nodes do: [:n | | f |
			f := info at: n first.
			f at: 1 put: (self positionOf: n first) ].
		^ self ].
	nodesep := 50. ranksep := self rankSeparation. pos := self position.
	layers keys do: [:r | | tot x |
		tot := ((layers at: r) inject: 0 into: [:a :v | a + (info at: v) at: 2 ]) + (((layers at: r) size - 1) * nodesep). x := pos x - (tot / 2).
		(layers at: r) do: [:v | | f | f := info at: v. x := x + ((f at: 2) / 2). f at: 1 put: x @ (pos y + (r * (maxH * 1.5 + ranksep))). x := x + ((f at: 2) / 2) + nodesep ] ]
]

{ #category : 'layout' }
MKFlowVisual >> rankSeparation [
	"distance between ranks; a diagram with many ranks shrinks it so the whole graph still fits the frame"
	^ self param: #rankSep default: 90
]

{ #category : 'layout' }
MKFlowVisual >> maxX [
	^ info values inject: 0 into: [:a :f | a max: f first x + ((f at: 2) / 2) ]
]

{ #category : 'drawing' }
MKFlowVisual >> drawNodes [
	| tl px t gp |
	tl := self timeline. px := self fontSize. t := self startTime. gp := self stepSeconds.
	self nodes do: [:n | | f c b lb tt |
		f := info at: n first. c := f first. tt := t + ((rank at: n first) * gp).
		b := self shapeFor: n in: f.
		tl add: b. MKToolkit fade: b tl: tl from: tt to: nil.
		lb := MKToolkit label: (n at: 2) size: px color: Color white at: c. tl add: lb. MKToolkit fade: lb tl: tl from: tt to: nil ]
]

{ #category : 'drawing' }
MKFlowVisual >> shapeFor: n in: f [
	| c |
	c := f first.
	(n at: 3) = #diamond ifTrue: [ | d |
		d := MKMob polyline: { c x @ (c y - ((f at: 3) / 2)). (c x + ((f at: 2) / 2)) @ c y. c x @ (c y + ((f at: 3) / 2)). (c x - ((f at: 2) / 2)) @ c y. c x @ (c y - ((f at: 3) / 2)) }.
		d stroke: (Color r: 0.95 g: 0.78 b: 0.3). d width: 3. ^ d ].
	^ MKToolkit box: (f at: 2) h: (f at: 3) at: c stroke: ((n at: 3) = #round ifTrue: [ Color r: 0.5 g: 0.9 b: 0.6 ] ifFalse: [ Color r: 0.4 g: 0.8 b: 1 ]) fill: (Color r: 0.07 g: 0.09 b: 0.15)
]

{ #category : 'drawing' }
MKFlowVisual >> drawForwardEdges [
	forwardEdges do: [:e | self drawForwardEdge: e ]
]

{ #category : 'drawing' }
MKFlowVisual >> drawForwardEdge: e [
	| fa fb sx sy tx ty my tt pts ranksep |
	ranksep := self rankSeparation.
	fa := info at: e first. fb := info at: (e at: 2). sx := fa first x. sy := fa first y + ((fa at: 3) / 2). tx := fb first x. ty := fb first y - ((fb at: 3) / 2).
	tt := self startTime + ((rank at: (e at: 2)) * self stepSeconds) + 0.2.
	my := ty - (ranksep / 2).
	pts := ((rank at: (e at: 2)) - (rank at: e first)) > 1
		ifTrue: [ self longEdgePointsFrom: e sx: sx sy: sy tx: tx ty: ty my: my ]
		ifFalse: [ sx = tx ifTrue: [ { sx @ sy. tx @ ty } ] ifFalse: [ self rounded: { sx @ sy. sx @ my. tx @ my. tx @ ty } radius: 20 ] ].
	self edgePaths at: (e first asString, '>', (e at: 2) asString) put: pts.
	self path: self timeline pts: pts color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: true from: tt.
	(e size > 2 and: [ (e at: 3) notEmpty ]) ifTrue: [
		"left of the arrow, so a yes/no label never sits on the line, a node border or a frame border"
		self placeLabel: (e at: 3) color: (Color r: 0.95 g: 0.78 b: 0.3) at: ((sx + ((tx - sx) * 0.5)) - (self fontSize * 1.9)) @ my from: tt ]
]

{ #category : 'drawing' }
MKFlowVisual >> longEdgePointsFrom: e sx: sx sy: sy tx: tx ty: ty my: my [
	"an edge that skips ranks goes around the nodes in between, on the nearer side"
	| lo hi lane mids y1 |
	mids := ids select: [:i | ((rank at: i) > (rank at: e first)) and: [ (rank at: i) < (rank at: (e at: 2)) ] ].
	hi := (mids inject: sx into: [:a2 :i | a2 max: (info at: i) first x + (((info at: i) at: 2) / 2) ]) + 45.
	lo := (mids inject: sx into: [:a2 :i | a2 min: (info at: i) first x - (((info at: i) at: 2) / 2) ]) - 45.
	lane := (hi - sx) <= (sx - lo) ifTrue: [ hi ] ifFalse: [ lo ]. y1 := sy + (self rankSeparation / 2).
	^ self rounded: { sx @ sy. sx @ y1. lane @ y1. lane @ my. tx @ my. tx @ ty } radius: 20
]

{ #category : 'drawing' }
MKFlowVisual >> drawBackEdges [
	| k |
	k := 0.
	backEdges do: [:e | | fa fb x pts tt |
		k := k + 1. fa := info at: e first. fb := info at: (e at: 2). x := self maxX + 70 + (k * 44).
		tt := self startTime + ((rank at: e first) * self stepSeconds) + 0.5.
		pts := self rounded: { (fa first x + ((fa at: 2) / 2)) @ fa first y. x @ fa first y. x @ fb first y. (fb first x + ((fb at: 2) / 2)) @ fb first y } radius: 20.
		self edgePaths at: (e first asString, '>', (e at: 2) asString) put: pts.
		self path: self timeline pts: pts color: (Color r: 1 g: 0.5 b: 0.55) width: 3 head: true from: tt.
		(e size > 2 and: [ (e at: 3) notEmpty ]) ifTrue: [
			"just right of its own lane, so two return arrows keep two separate labels"
			self placeLabel: (e at: 3) color: (Color r: 1 g: 0.6 b: 0.6) at: (x + 52) @ ((fa first y + fb first y) / 2) from: tt ] ]
]

{ #category : 'drawing' }
MKFlowVisual >> placeLabel: text color: aColor at: aPoint from: tt [
	"edge label; when its box would overlap a label already placed, it moves right until it is clear (a label with the same text is left where it is)"
	| sz w p l tl |
	tl := self timeline. sz := self fontSize * 0.75. w := (MKMob text: text size: sz) textWidth. p := aPoint.
	[ placedLabels anySatisfy: [:r | ((r at: 3) ~= text) and: [ ((r first x - p x) abs < ((r at: 2) + w / 2 + 6)) and: [ (r first y - p y) abs < (sz * 1.1) ] ] ] ] whileTrue: [ p := (p x + 12) @ p y ].
	placedLabels add: { p. w. text }.
	l := MKToolkit label: text size: sz color: aColor at: p.
	tl add: l. MKToolkit fade: l tl: tl from: tt to: nil
]

{ #category : 'parameters' }
MKFlowVisual >> frames: aValue [
	args at: #frames put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> rankSep: aValue [
	args at: #rankSep put: aValue
]

{ #category : 'accessing' }
MKFlowVisual >> frames [
	^ self param: #frames default: #()
]

{ #category : 'accessing' }
MKFlowVisual >> edgePaths [
	"edge key 'from>to' -> the points of that edge, so a walk can travel along the arrow it just used"
	^ edgePaths ifNil: [ edgePaths := Dictionary new ]
]

{ #category : 'accessing' }
MKFlowVisual >> edgePathFrom: a to: b [
	^ self edgePaths at: (a asString, '>', b asString) ifAbsent: [ nil ]
]

{ #category : 'drawing' }
MKFlowVisual >> drawFrames [
	"a rounded frame behind a group of nodes (the inner loop inside the outer one), with a small label in its top padding"
	| tl t |
	tl := self timeline. t := self startTime.
	self frames do: [:f | | ids pad col x0 y0 x1 y1 cx cy w h b lb |
		ids := (f at: 'nodes') collect: [:i | i asString ].
		pad := f at: 'pad' ifAbsent: [ 34 ].
		col := self frameColour: (f at: 'color' ifAbsent: [ #(0.35 0.75 1) ]).
		x0 := nil. y0 := nil. x1 := nil. y1 := nil.
		ids do: [:i | (info includesKey: i) ifTrue: [
			| ff c |
			ff := info at: i.
			c := ff first.
			x0 := x0 isNil ifTrue: [ c x - ((ff at: 2) / 2) ] ifFalse: [ x0 min: (c x - ((ff at: 2) / 2)) ].
			x1 := x1 isNil ifTrue: [ c x + ((ff at: 2) / 2) ] ifFalse: [ x1 max: (c x + ((ff at: 2) / 2)) ].
			y0 := y0 isNil ifTrue: [ c y - ((ff at: 3) / 2) ] ifFalse: [ y0 min: (c y - ((ff at: 3) / 2)) ].
			y1 := y1 isNil ifTrue: [ c y + ((ff at: 3) / 2) ] ifFalse: [ y1 max: (c y + ((ff at: 3) / 2)) ] ] ].
		x0 isNil ifFalse: [
			x0 := x0 - pad. y0 := y0 - pad. x1 := x1 + pad. y1 := y1 + (f at: 'padBottom' ifAbsent: [ pad ]).
			cx := (x0 + x1) / 2. cy := (y0 + y1) / 2. w := x1 - x0. h := y1 - y0.
			b := MKMob roundRect: w h: h r: 18. b at: cx @ cy. b stroke: col. b fill: (col alpha: 0.06). b width: 2.
			tl add: b.
			MKToolkit fade: b tl: tl from: t + 0.1 to: nil.
			(f at: 'label' ifAbsent: [ nil ]) ifNotNil: [:s2 | | sz ly tab tw |
				sz := f at: 'size' ifAbsent: [ 26 ].
				"left of centre and clear of the arrows: above the top edge, or inside the bottom padding (labelSide bottom)"
				ly := (f at: 'labelSide' ifAbsent: [ 'top' ]) = 'bottom'
					ifTrue: [ y1 - (pad / 2) ]
					ifFalse: [ y0 - (sz * 0.6) ].
				lb := MKToolkit label: s2 size: sz color: col at: cx @ ly.
				"a tab behind the label, so the frame border (and any arrow) does not run through the text"
				tw := ((w * 0.42) max: 220) min: 460.
				tab := MKMob roundRect: tw h: (sz * 1.45) r: 10. tab at: cx @ ly. tab stroke: (col alpha: 0.55). tab fill: (Color r: 0.07 g: 0.09 b: 0.15). tab width: 2.
				tl add: tab.
				MKToolkit fade: tab tl: tl from: t + 0.3 to: nil.
				tl add: lb.
				MKToolkit fade: lb tl: tl from: t + 0.3 to: nil ] ] ]
]

{ #category : 'drawing' }
MKFlowVisual >> frameColour: v [
	v isString ifTrue: [
		v = 'gold' ifTrue: [ ^ Color r: 0.95 g: 0.78 b: 0.3 ].
		v = 'green' ifTrue: [ ^ Color r: 0.3 g: 0.8 b: 0.5 ].
		v = 'red' ifTrue: [ ^ Color r: 1.0 g: 0.38 b: 0.35 ].
		v = 'grey' ifTrue: [ ^ Color r: 0.6 g: 0.65 b: 0.75 ].
		v = 'white' ifTrue: [ ^ Color white ].
		^ Color r: 0.4 g: 0.8 b: 1 ].
	^ Color r: (v at: 1) g: (v at: 2) b: (v at: 3)
]

{ #category : 'drawing' }
MKFlowVisual >> drawPlacedEdges [
	self edges do: [:e | self drawPlacedEdge: e ]
]

{ #category : 'drawing' }
MKFlowVisual >> drawPlacedEdge: e [
	"hand placed layout: straight down when both ends share a column, otherwise out of the side into the edge's lane and into the other end; the arrowhead always points into the target"
	| fa fb lane side tt pts |
	fa := info at: e first. fb := info at: (e at: 2).
	lane := e size > 3 ifTrue: [ e at: 4 ] ifFalse: [ nil ].
	lane isString ifTrue: [
		lane := lane = 'left' ifTrue: [ self minNodeLeft - 40 ] ifFalse: [ self maxNodeRight + 80 ] ].
	lane notNil ifTrue: [ lane := lane asNumber ].
	tt := self startTime + ((rank at: (e at: 2)) * self stepSeconds) + 0.2.
	lane isNil
		ifTrue: [
			"two ends on one row are joined side to side at the shared y; only a real vertical step
			 leaves the bottom edge and enters the top edge"
			(fa first y - fb first y) abs < 2
				ifTrue: [ | side |
					side := (fb first x - fa first x) sign.
					pts := { (fa first x + (side * (fa at: 2) / 2)) @ (fa first y).
					         (fb first x - (side * (fb at: 2) / 2)) @ (fb first y) } ]
				ifFalse: [ pts := { fa first x @ (fa first y + ((fa at: 3) / 2)). fb first x @ (fb first y - ((fa at: 3) / 2)) } ] ]
		ifFalse: [ | ex ey |
			side := lane < fa first x ifTrue: [ -1 ] ifFalse: [ 1 ].
			ex := (fa first x + ((side * (fa at: 2)) / 2)) @ fa first y.
			ey := (fb first x + ((side * (fb at: 2)) / 2)) @ fb first y.
			pts := self rounded: { ex. lane @ ex y. lane @ ey y. ey } radius: 18 ].
	self edgePaths at: (e first asString, '>', (e at: 2) asString) put: pts.
	self path: self timeline pts: pts color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: true from: tt.
	(e size > 3 and: [ (e at: 3) notEmpty ]) ifTrue: [ | lp |
		lp := lane isNil
			ifTrue: [ ((fa first x + fb first x) / 2) - (self fontSize * 1.9) @ ((fa first y + fb first y) / 2) ]
			ifFalse: [ (lane + (side * (self fontSize * 1.7))) @ ((fa first y + fb first y) / 2) ].
		self placeLabel: (e at: 3) color: (Color r: 0.95 g: 0.78 b: 0.3) at: lp from: tt ]
]

{ #category : 'drawing' }
MKFlowVisual >> minNodeLeft [
	^ info values inject: 99999 into: [:a :f | a min: (f first x - ((f at: 2) / 2)) ]
]

{ #category : 'drawing' }
MKFlowVisual >> maxNodeRight [
	^ info values inject: 0 into: [:a :f | a max: (f first x + ((f at: 2) / 2)) ]
]

{ #category : 'layout' }
MKFlowVisual >> positionOf: anId [
	"a point, or a {x. y} pair"
	| v |
	v := self positions at: anId.
	^ v isPoint ifTrue: [ v ] ifFalse: [ (v at: 1) @ (v at: 2) ]
]
