"
mermaid/dagre-style flowchart, top to bottom. nodes {id. label. kind(#box #round #diamond)}, edges {from. to. label}. Ranks = dagre longest path, order = barycenter sweeps, orthogonal rounded edges (back edges go around the right side). pos = top-centre. Returns Dictionary id -> {centre. w. h}
Fluent builder for the flow visual (the former class-side method MKDiagrams class>>flow:). Setters: nodes, edges, at, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKFlowVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKFlowVisual class >> home [
	^ MKDiagrams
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
MKFlowVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKFlowVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKFlowVisual >> build [
	^ self flow: (self param: #tl) nodes: (self param: #nodes) edges: (self param: #edges) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKFlowVisual >> flow: tl nodes: ns edges: es at: pos size: px start: t gap: gp [
	"mermaid/dagre-style flowchart, top to bottom. nodes {id. label. kind(#box #round #diamond)}, edges {from. to. label}. Ranks = dagre longest path, order = barycenter sweeps, orthogonal rounded edges (back edges go around the right side). pos = top-centre. Returns Dictionary id -> {centre. w. h}"
	| ids rr rk back fwd layers info nodesep ranksep maxH res maxX k |
	ids := ns collect: [:n | n first ]. rr := self rankOf: ids edges: es. rk := rr first. back := rr at: 2. fwd := rr at: 3.
	nodesep := 50. ranksep := 90. maxH := px * 2.4.
	layers := Dictionary new. ids do: [:i | (layers at: (rk at: i) ifAbsentPut: [ OrderedCollection new ]) add: i ].
	"barycenter ordering: sweep down then up twice (dagre order/barycenter.js)"
	1 to: 4 do: [:sweep | | rs down |
		down := sweep odd. rs := (layers keys asSortedCollection) asArray. down ifFalse: [ rs := rs reverse ].
		rs do: [:r | | nb idx |
			nb := Dictionary new. idx := Dictionary new. (layers at: r) doWithIndex: [:v :j | idx at: v put: j ].
			(layers at: r) do: [:v | | s c |
				s := 0. c := 0.
				fwd do: [:e | | other |
					other := down ifTrue: [ (e at: 2) = v ifTrue: [ e first ] ifFalse: [ nil ] ] ifFalse: [ e first = v ifTrue: [ e at: 2 ] ifFalse: [ nil ] ].
					(other notNil and: [ (rk at: other) = (down ifTrue: [ r - 1 ] ifFalse: [ r + 1 ]) ]) ifTrue: [ s := s + (((layers at: (rk at: other)) indexOf: other)). c := c + 1 ] ].
				nb at: v put: (c = 0 ifTrue: [ (idx at: v) ] ifFalse: [ s / c ]) ].
			(layers at: r) sort: [:a :b | ((nb at: a) < (nb at: b)) or: [ ((nb at: a) = (nb at: b)) and: [ (idx at: a) <= (idx at: b) ] ] ] ] ].
	info := Dictionary new.
	ns do: [:n | | w | w := ((n at: 2) size * px * 0.62) + 60. (n at: 3) = #diamond ifTrue: [ w := w * 1.5 ]. info at: n first put: { 0@0. w max: 130. (n at: 3) = #diamond ifTrue: [ maxH * 1.5 ] ifFalse: [ maxH ] } ].
	layers keys do: [:r | | tot x |
		tot := ((layers at: r) inject: 0 into: [:a :v | a + (info at: v) at: 2 ]) + (((layers at: r) size - 1) * nodesep). x := pos x - (tot / 2).
		(layers at: r) do: [:v | | f | f := info at: v. x := x + ((f at: 2) / 2). f at: 1 put: x@(pos y + (r * (maxH * 1.5 + ranksep))). x := x + ((f at: 2) / 2) + nodesep ] ].
	maxX := (info values inject: 0 into: [:a :f | a max: (f first x + ((f at: 2) / 2)) ]).
	ns do: [:n | | f c b lb tt |
		f := info at: n first. c := f first. tt := t + ((rk at: n first) * gp).
		b := (n at: 3) = #diamond
			ifTrue: [ | d | d := MKMob polyline: { c x@(c y - ((f at: 3) / 2)). (c x + ((f at: 2) / 2))@c y. c x@(c y + ((f at: 3) / 2)). (c x - ((f at: 2) / 2))@c y. c x@(c y - ((f at: 3) / 2)) }. d stroke: (Color r: 0.95 g: 0.78 b: 0.3). d width: 3. d ]
			ifFalse: [ | r | r := MKDevVisuals box: (f at: 2) h: (f at: 3) at: c stroke: ((n at: 3) = #round ifTrue: [ Color r: 0.5 g: 0.9 b: 0.6 ] ifFalse: [ Color r: 0.4 g: 0.8 b: 1 ]) fill: (Color r: 0.07 g: 0.09 b: 0.15). r ].
		tl add: b. MKDevVisuals fade: b tl: tl from: tt to: nil.
		lb := MKDevVisuals label: (n at: 2) size: px color: Color white at: c. tl add: lb. MKDevVisuals fade: lb tl: tl from: tt to: nil ].
	k := 0.
	fwd do: [:e | | a b fa fb sx sy tx ty my pts tt |
		fa := info at: e first. fb := info at: (e at: 2). sx := fa first x. sy := fa first y + ((fa at: 3) / 2). tx := fb first x. ty := fb first y - ((fb at: 3) / 2).
		tt := t + (((rk at: (e at: 2))) * gp) + 0.2.
		my := ty - (ranksep / 2) - (((rk at: (e at: 2)) - (rk at: e first)) - 1 * 0).
		pts := (((rk at: (e at: 2)) - (rk at: e first)) > 1)
			ifTrue: [ | lo hi lane mids y1 |
				mids := ids select: [:i | ((rk at: i) > (rk at: e first)) and: [ (rk at: i) < (rk at: (e at: 2)) ] ].
				hi := (mids inject: sx into: [:a2 :i | a2 max: ((info at: i) first x + (((info at: i) at: 2) / 2)) ]) + 45.
				lo := (mids inject: sx into: [:a2 :i | a2 min: ((info at: i) first x - (((info at: i) at: 2) / 2)) ]) - 45.
				lane := (hi - sx) <= (sx - lo) ifTrue: [ hi ] ifFalse: [ lo ]. y1 := sy + (ranksep / 2).
				self rounded: { sx@sy. sx@y1. lane@y1. lane@my. tx@my. tx@ty } radius: 20 ]
			ifFalse: [ sx = tx ifTrue: [ { sx@sy. tx@ty } ] ifFalse: [ self rounded: { sx@sy. sx@my. tx@my. tx@ty } radius: 20 ] ].
		self path: tl pts: pts color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: true from: tt.
		(e size > 2 and: [ (e at: 3) notEmpty ]) ifTrue: [ | l | l := MKDevVisuals label: (e at: 3) size: px * 0.75 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (sx + ((tx - sx) * 0.5) + (sx = tx ifTrue: [ 40 ] ifFalse: [ 0 ]))@(my - (px * 0.55)). tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ] ].
	back do: [:e | | fa fb x pts tt |
		k := k + 1. fa := info at: e first. fb := info at: (e at: 2). x := maxX + 60 + (k * 26).
		tt := t + (((rk at: e first)) * gp) + 0.5.
		pts := self rounded: { (fa first x + ((fa at: 2) / 2))@fa first y. x@fa first y. x@fb first y. (fb first x + ((fb at: 2) / 2))@fb first y } radius: 20.
		self path: tl pts: pts color: (Color r: 1 g: 0.5 b: 0.55) width: 3 head: true from: tt.
		(e size > 2 and: [ (e at: 3) notEmpty ]) ifTrue: [ | l | l := MKDevVisuals label: (e at: 3) size: px * 0.75 color: (Color r: 1 g: 0.6 b: 0.6) at: (x + 70)@((fa first y + fb first y) / 2). tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ] ].
	^ info
]
