"
Diagrams: dagre-style flowchart, state-machine walk, table viewer, layers, timeline, sequence diagram v2 and auto git graph, rounded shapes, paths, chips.
"
Class {
	#name : 'MKDiagrams',
	#superclass : 'MKToolkit',
	#category : 'MK-Tech',
	#package : 'MK-Tech'
}

{ #category : 'building' }
MKDiagrams class >> chip: tl text: s size: px color: c stroke: sc fill: f at: p from: t0 to: t1 [
	"box that fits its text: width = real text width + 1.2*px padding, height = 1.55*px; text centred with real metrics. Returns {box. text}"
	| tx bx |
	tx := MKDevVisuals label: s size: px color: c at: p. bx := MKMob roundRect: tx textWidth + (px * 1.2) h: px * 1.55 r: px * 0.3. bx at: p. bx stroke: sc. bx fill: f. bx width: 2.
	tl add: bx. tl add: tx. MKDevVisuals fade: bx tl: tl from: t0 to: t1. MKDevVisuals fade: tx tl: tl from: t0 to: t1. ^ { bx. tx }
]

{ #category : 'building' }
MKDiagrams class >> flow: tl nodes: ns edges: es at: pos size: px start: t gap: gp [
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

{ #category : 'building' }
MKDiagrams class >> gitAuto: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	"git graph with automatic layout (mermaid gitGraph idea): commits {id. branch. parents} in commit order. column = commit order, lane = order in which the branch first appears. Branch-off edges leave the parent vertically with a rounded corner, merge edges run along the source lane then curve into the merge commit (radius 20, like gitGraphRenderer drawArrow). Branch name tags at the left. Returns Dictionary id -> point"
	| lanes pts pal |
	lanes := OrderedCollection new. pts := Dictionary new.
	pal := { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }.
	cs do: [:c | (lanes includes: (c at: 2)) ifFalse: [ lanes add: (c at: 2) ] ].
	cs doWithIndex: [:c :i | pts at: c first put: (pos x + ((i - 1) * dx))@(pos y + (((lanes indexOf: (c at: 2)) - 1) * dy)) ].
	lanes doWithIndex: [:b :i | | lb | lb := MKDevVisuals mono: b size: 26 color: (pal at: (i - 1) \\ pal size + 1) at: (pos x - 200)@(pos y + ((i - 1) * dy)). tl add: lb. MKDevVisuals fade: lb tl: tl from: t to: nil ].
	cs doWithIndex: [:c :i | | tt p col lb d |
		tt := t + ((i - 1) * gp). p := pts at: c first. col := pal at: ((lanes indexOf: (c at: 2)) - 1) \\ pal size + 1.
		(c at: 3) doWithIndex: [:par :pi | | q ec route |
			q := pts at: par. ec := pi = 1 ifTrue: [ col ] ifFalse: [ pal at: ((lanes indexOf: ((cs detect: [:x | x first = par ]) at: 2)) - 1) \\ pal size + 1 ].
			route := q y = p y ifTrue: [ { q. p } ]
				ifFalse: [ pi = 1 ifTrue: [ self rounded: { q. q x@p y. p } radius: 20 ] ifFalse: [ self rounded: { q. p x@q y. p } radius: 20 ] ].
			self path: tl pts: route color: ec width: 6 head: false from: tt ].
		d := MKMob dot: 17. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil.
		lb := MKDevVisuals mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x@(p y - 38). tl add: lb. MKDevVisuals fade: lb tl: tl from: tt to: nil ].
	^ pts
]

{ #category : 'building' }
MKDiagrams class >> layers: tl names: ns notes: nts at: pos width: w size: px start: t gap: gp [
	"network layer stack (top layer first): each layer is a bar, a packet dot travels down through all of them (encapsulation) then back up; notes are the header added by each layer, shown on the right. Returns end time"
	| h now dot dn |
	h := px * 2.6. now := t.
	ns doWithIndex: [:n :i | | b l nt y |
		y := pos y + ((i - 1) * (h + 12)) + (h / 2).
		b := MKDevVisuals box: w h: h at: (pos x + (w / 2))@y stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.07 g: 0.12 b: 0.2). tl add: b. MKDevVisuals fade: b tl: tl from: t + ((i - 1) * 0.3) to: nil.
		l := MKDevVisuals label: n size: px color: Color white at: (pos x + (w / 2))@y. tl add: l. MKDevVisuals fade: l tl: tl from: t + ((i - 1) * 0.3) to: nil.
		nt := MKDevVisuals label: (nts at: i) size: px * 0.8 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (pos x + w + 330)@y. tl add: nt. MKDevVisuals fade: nt tl: tl from: now + (ns size * 0.3) + ((i - 1) * gp) to: nil ].
	dot := MKMob dot: 16. dot fill: Color white. dot stroke: Color white. dot at: (pos x + (w / 2))@(pos y + (h / 2)). tl add: dot. MKDevVisuals fade: dot tl: tl from: now + (ns size * 0.3) to: now + (ns size * 0.3) + (ns size * gp * 2).
	dn := (1 to: ns size) collect: [:i | (pos x + (w / 2))@(pos y + ((i - 1) * (h + 12)) + (h / 2)) ].
	tl play: ((MKFollowPath on: dot) path: dn , dn reverse closed: false; dur: ns size * gp * 2; rate: #smooth:; yourself) at: now + (ns size * 0.3).
	^ now + (ns size * 0.3) + (ns size * gp * 2) + 0.5
]

{ #category : 'building' }
MKDiagrams class >> path: tl pts: pts color: c width: w head: hd from: t0 [
	"draws a (rounded) path with optional arrowhead, revealed at t0"
	| m h n d l |
	m := MKMob polyline: pts. m stroke: c. m width: w. tl add: m. MKDevVisuals fade: m tl: tl from: t0 to: nil.
	hd ifTrue: [ n := pts size. d := (pts at: n) - (pts at: n - 1). l := d r max: 0.001.
		h := MKMob arrow: (pts last - (d / l * 24)) to: pts last. h stroke: c. h width: w. tl add: h. MKDevVisuals fade: h tl: tl from: t0 to: nil ].
	^ m
]

{ #category : 'building' }
MKDiagrams class >> rankOf: ids edges: es [
	^ (MKRankLayout ids: ids edges: es) compute
]

{ #category : 'building' }
MKDiagrams class >> rounded: pts radius: rad [
	"mermaid gitGraphRenderer style: orthogonal path whose corners are rounded (quadratic arcs); returns points"
	| out |
	out := OrderedCollection new. out add: pts first.
	2 to: pts size - 1 do: [:i | | a p b da db la lb r s e |
		a := pts at: i - 1. p := pts at: i. b := pts at: i + 1.
		da := a - p. db := b - p. la := da r max: 0.001. lb := db r max: 0.001.
		r := (rad min: la / 2) min: lb / 2.
		s := p + (da / la * r). e := p + (db / lb * r).
		0 to: 6 do: [:k | | u v |
			u := k / 6.0. v := 1 - u.
			out add: ((s * (v * v)) + (p * (2 * u * v)) + (e * (u * u))) ] ].
	out add: pts last. ^ out asArray
]

{ #category : 'building' }
MKDiagrams class >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	"sequence diagram v2 (mermaid svgDraw ideas: activation rectangles on the lifeline, offset 10px per nesting level; self calls draw a loop to the right). messages {from. to. label. kind} kind = #call (opens an activation on the target), #return (dashed-look arrow, closes the sender's activation), #self (self call: loop, opens a nested activation). Returns end time"
	| n xs now acts rowH ys |
	n := as size. xs := (1 to: n) collect: [:i | pos x + ((i - 0.5) * w / n) ]. rowH := (h - 140) / (ms size max: 1).
	as doWithIndex: [:a :i | | b l ll |
		b := MKDevVisuals box: 230 h: 60 at: (xs at: i)@pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. MKDevVisuals fade: b tl: tl from: t to: nil.
		l := MKDevVisuals label: a size: 28 color: Color white at: (xs at: i)@pos y. tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil.
		ll := MKMob line: (xs at: i)@(pos y + 34) to: (xs at: i)@(pos y + h). ll stroke: (Color r: 0.35 g: 0.4 b: 0.52). ll width: 2. tl add: ll. MKDevVisuals fade: ll tl: tl from: t to: nil ].
	acts := Dictionary new. "actor index -> stack of {startTime. startY. level}"
	now := t + 0.6. ys := OrderedCollection new.
	ms doWithIndex: [:m :k | | y x1 x2 kind lb col act |
		y := pos y + 110 + ((k - 1) * rowH). kind := m size > 3 ifTrue: [ m at: 4 ] ifFalse: [ #call ].
		x1 := xs at: m first. x2 := xs at: (m at: 2). col := kind = #return ifTrue: [ Color r: 0.5 g: 0.9 b: 0.6 ] ifFalse: [ Color r: 0.4 g: 0.85 b: 1 ].
		kind = #self
			ifTrue: [ | lvl |
				lvl := (acts at: m first ifAbsent: [ #() ]) size. x1 := x1 + (10 * lvl).
				self path: tl pts: (self rounded: { x1@y. (x1 + 70)@y. (x1 + 70)@(y + 34). (x1 + 10)@(y + 34) } radius: 10) color: col width: 4 head: true from: now.
				lb := MKDevVisuals label: (m at: 3) size: 24 color: Color white at: (x1 + 190)@(y + 17 - 12) ]
			ifFalse: [ | a b |
				a := x1 + (kind = #return ifTrue: [ 10 * ((acts at: m first ifAbsent: [ #() ]) size) ] ifFalse: [ 0 ]). b := x2 + (kind = #return ifTrue: [ 0 ] ifFalse: [ 10 * ((acts at: (m at: 2) ifAbsent: [ #() ]) size) ]).
				self path: tl pts: { a@y. b@y } color: col width: 4 head: true from: now.
				lb := MKDevVisuals label: (m at: 3) size: 24 color: (kind = #return ifTrue: [ Color r: 0.7 g: 0.9 b: 0.75 ] ifFalse: [ Color white ]) at: ((x1 + x2) / 2)@(y - 22) ].
		tl add: lb. MKDevVisuals fade: lb tl: tl from: now to: nil.
		"activations"
		(kind = #call or: [ kind = #self ]) ifTrue: [ (acts at: (m at: 2) ifAbsentPut: [ OrderedCollection new ]) add: { now. y. (acts at: (m at: 2)) size } ].
		kind = #return ifTrue: [ | st |
			st := acts at: m first ifAbsent: [ nil ].
			(st notNil and: [ st notEmpty ]) ifTrue: [ | s r | s := st removeLast.
				r := MKMob rect: 18 h: y - (s at: 2). r at: ((xs at: m first) + (10 * (s at: 3)))@((y + (s at: 2)) / 2). r stroke: (Color r: 0.95 g: 0.78 b: 0.3). r fill: (Color r: 0.35 g: 0.3 b: 0.12). r width: 2. tl add: r. MKDevVisuals fade: r tl: tl from: (s first) to: nil ] ].
		now := now + gp ].
	^ now + 0.5
]

{ #category : 'building' }
MKDiagrams class >> table: tl rows: rows at: pos colW: cw size: px start: t gap: gp highlight: hl [
	"table / CSV viewer: first row is the header; hl = {row. column} cells to flash (1-based, header excluded) or nil. Returns end time"
	| nc rh w now |
	nc := (rows collect: [:r | r size ]) max. rh := px * 1.9. w := cw * nc. now := t.
	rows doWithIndex: [:r :i | | y bar |
		y := pos y + ((i - 1) * rh).
		bar := MKDevVisuals box: w h: rh - 4 at: (pos x + (w / 2))@(y + (rh / 2)) stroke: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color r: 0.25 g: 0.3 b: 0.42 ]) fill: (i = 1 ifTrue: [ Color r: 0.18 g: 0.15 b: 0.06 ] ifFalse: [ i even ifTrue: [ Color r: 0.07 g: 0.09 b: 0.14 ] ifFalse: [ Color r: 0.1 g: 0.12 b: 0.19 ] ]).
		tl add: bar. MKDevVisuals fade: bar tl: tl from: now to: nil.
		r doWithIndex: [:cell :j | | lb |
			lb := MKDevVisuals label: cell asString size: px color: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color white ]) at: (pos x + ((j - 0.5) * cw))@(y + (rh / 2)).
			tl add: lb. MKDevVisuals fade: lb tl: tl from: now to: nil ].
		now := now + gp ].
	hl notNil ifTrue: [ hl doWithIndex: [:h :i | | c |
		c := MKDevVisuals box: cw - 8 h: rh - 8 at: (pos x + (((h at: 2) - 0.5) * cw))@(pos y + (h first * rh) + (rh / 2)) stroke: (Color r: 1 g: 0.45 b: 0.45) fill: (Color r: 1 g: 0.3 b: 0.3 alpha: 0.2).
		c width: 5. tl add: c. MKDevVisuals fade: c tl: tl from: now + ((i - 1) * 0.6) to: now + (i * 0.6) ] ].
	^ now + (hl isNil ifTrue: [ 0 ] ifFalse: [ hl size * 0.6 ])
]

{ #category : 'building' }
MKDiagrams class >> timeline: tl milestones: ms at: pos width: w start: t gap: gp [
	"horizontal timeline; milestones {fraction 0..1. date. text}. Alternating above/below labels, line grows, markers pop in. Returns end time"
	| ln |
	ln := MKMob line: pos to: (pos x + w)@pos y. ln stroke: (Color r: 0.6 g: 0.65 b: 0.75). ln width: 5. tl add: ln. MKDevVisuals fade: ln tl: tl from: t to: nil.
	ms doWithIndex: [:m :i | | x d tt up l1 l2 st |
		x := pos x + (m first * w). tt := t + 0.4 + ((i - 1) * gp). up := i odd.
		d := MKMob circle: 18. d at: x@pos y. d stroke: Color white. d fill: (Color r: 0.95 g: 0.78 b: 0.3). tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil.
		st := MKMob line: x@(pos y + (up ifTrue: [ -20 ] ifFalse: [ 20 ])) to: x@(pos y + (up ifTrue: [ -90 ] ifFalse: [ 90 ])). st stroke: (Color r: 0.5 g: 0.55 b: 0.7). st width: 3. tl add: st. MKDevVisuals fade: st tl: tl from: tt to: nil.
		l1 := MKDevVisuals label: (m at: 2) size: 34 color: (Color r: 0.95 g: 0.78 b: 0.3) at: x@(pos y + (up ifTrue: [ -170 ] ifFalse: [ 170 ])). tl add: l1. MKDevVisuals fade: l1 tl: tl from: tt to: nil.
		l2 := MKDevVisuals label: (m at: 3) size: 28 color: Color white at: x@(pos y + (up ifTrue: [ -118 ] ifFalse: [ 118 ])). tl add: l2. MKDevVisuals fade: l2 tl: tl from: tt to: nil ].
	^ t + 0.4 + (ms size * gp) + 0.5
]

{ #category : 'building' }
MKDiagrams class >> walk: tl nodes: path info: info from: t gap: gp [
	"gold ring that hops along the node ids (state machine / flow execution)"
	path doWithIndex: [:v :i | | f r |
		f := info at: v. r := MKDevVisuals box: (f at: 2) + 14 h: (f at: 3) + 14 at: f first stroke: (Color r: 1 g: 0.82 b: 0.25) fill: (Color r: 1 g: 0.82 b: 0.25 alpha: 0.18). r width: 6. tl add: r.
		MKDevVisuals fade: r tl: tl from: t + ((i - 1) * gp) to: t + (i * gp) ].
	^ t + (path size * gp)
]
