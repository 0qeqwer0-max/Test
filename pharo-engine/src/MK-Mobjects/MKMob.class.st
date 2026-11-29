"
Mobject: a drawable node holding polylines or text, with stroke, fill, width, position, scale, rotation, opacity and children. Constructors are class-side (circle:, rect:h:, text:size:, arText:size:, group: ...). Animations never change a mobject directly; they write its MKState per frame.
"
Class {
	#name : 'MKMob',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'polys',
		'closed',
		'children',
		'px',
		'py',
		'sc',
		'rot',
		'strokeCol',
		'fillCol',
		'strokeW',
		'op',
		'str',
		'size',
		'arabic',
		'st',
		'introAt',
		'removeAt',
		'name',
		'bgCol',
		'ups',
		'fam',
		'pfont',
		'shadowSpec'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKMob class >> arText: s size: px [
	| m |
	m := self new. m kind: #text. m setText: s size: px arabic: true. ^ m
]

{ #category : 'instance creation' }
MKMob class >> arc: r from: a0 to: a1 [
	| m |
	m := self new. m addPoly: ((0 to: 40) collect: [:i | | a | a := a0 + ((a1 - a0) * (i / 40)). (r * a cos)@(r * a sin) ]) closed: false. ^ m
]

{ #category : 'instance creation' }
MKMob class >> arrow: p to: q [
	| m d l u n h |
	m := self new. d := q - p. l := d r max: 0.001. u := d / l. n := (u y negated)@(u x). h := 22.
	m addPoly: { p. q } closed: false.
	m addPoly: { q - (u * h) + (n * (h * 0.5)). q. q - (u * h) - (n * (h * 0.5)) } closed: false.
	^ m
]

{ #category : 'instance creation' }
MKMob class >> axes: xr y: yr w: w h: h [
	"returns a group: axes lines + ticks. use axes mapX:... through MKAxes"
	| m |
	m := self new.
	m addPoly: { (w / -2)@0. (w / 2)@0 } closed: false.
	m addPoly: { 0@(h / 2). 0@(h / -2) } closed: false.
	xr first to: xr last do: [:v | v = 0 ifFalse: [ | x | x := (w / -2) + (w * ((v - xr first) / (xr last - xr first))). m addPoly: { x@ -8. x@8 } closed: false ] ].
	yr first to: yr last do: [:v | v = 0 ifFalse: [ | y | y := (h / 2) - (h * ((v - yr first) / (yr last - yr first))). m addPoly: { -8@y. 8@y } closed: false ] ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> barChart: values labels: labels w: w h: h gap: g [
	"group of filled bars (children 1..n) with labels; bars grow from the baseline using MKGrow from: / MKScaleTo"
	| m n bw mx |
	m := self new. n := values size. bw := (w - (g * (n - 1))) / n. mx := values max.
	values doWithIndex: [:v :i | | bh r t cx |
		bh := h * (v / mx). cx := (w / -2) + ((i - 0.5) * bw) + ((i - 1) * g).
		r := self rect: bw h: bh. r at: cx@((h / 2) - (bh / 2)). r width: 0. r fill: (Color h: (i * 360 / (n + 1)) s: 0.55 v: 0.95). m add: r.
		t := self text: (labels at: i) size: 26. t at: cx@((h / 2) + 44). t width: 0. m add: t ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> brace: p to: q [
	"curly brace along p->q, bulging to the left normal"
	| m d l u n pts |
	m := self new. d := q - p. l := d r. u := d / l. n := (u y negated)@(u x).
	pts := OrderedCollection new.
	0 to: 40 do: [:i | | s |
		s := i / 40.
		pts add: p + (u * (l * s)) + (n * ((12 * (1 - (((s - 0.5) abs * 2) raisedTo: 3))) + (20 * (self braceTip: s)))) ].
	m addPoly: pts closed: false. ^ m
]

{ #category : 'building' }
MKMob class >> braceTip: s [
	"0 near the ends -> 1 at the middle point, sharp"
	^ (1 - (((s - 0.5) abs * 2) raisedTo: 0.35)) max: 0
]

{ #category : 'instance creation' }
MKMob class >> circle: r [
	| m |
	m := self new. m addPoly: ((0 to: 63) collect: [:i | (r * (i * 0.0981748) cos)@(r * (i * 0.0981748) sin) ]) closed: true. ^ m
]

{ #category : 'instance creation' }
MKMob class >> codeBlock: lines size: px [
	"Motion Canvas style Code component: syntax coloured tokens, monospace, one text mob per token (Write / reveal per token)"
	| g y pal cw |
	g := self new. y := 0. cw := px * 0.602.
	pal := Dictionary new.
	pal at: #keyword put: (Color r: 0.78 g: 0.55 b: 0.95); at: #string put: (Color r: 0.65 g: 0.85 b: 0.5); at: #number put: (Color r: 0.95 g: 0.65 b: 0.35); at: #comment put: (Color r: 0.45 g: 0.52 b: 0.6); at: #plain put: (Color r: 0.85 g: 0.88 b: 0.95); at: #call put: (Color r: 0.45 g: 0.7 b: 1.0); at: #space put: Color white.
	lines doWithIndex: [:ln :li | | col |
		col := 0.
		(self new tokens: ln) do: [:tk | | m |
			m := self text: tk last size: px. m mono. m stroke: (pal at: tk first).
			m at: ((col + (tk last size / 2)) * cw)@((li - 1) * px * 1.5). m width: 0. m name: li. g add: m. col := col + tk last size ] ].
	g allMobs do: [:m | m isText ifTrue: [ m st reveal: 1 ] ].
	^ g
]

{ #category : 'building' }
MKMob class >> column: kids gap: g [
	^ self flex: kids horizontal: false gap: g align: #center
]

{ #category : 'building' }
MKMob class >> dot: r [
	^ (self circle: r) fill: Color white; width: 0; yourself
]

{ #category : 'instance creation' }
MKMob class >> flex: kids horizontal: h gap: g align: al [
	"Motion Canvas Layout (flex): direction, gap, alignItems (#start #center #end). Children centred on the group origin."
	| grp sizes total pos |
	grp := self new. kids do: [:k | grp add: k ].
	sizes := kids collect: [:k | h ifTrue: [ k bounds width ] ifFalse: [ k bounds height ] ].
	total := sizes sum + (g * (kids size - 1)). pos := total / -2.
	kids doWithIndex: [:k :i | | b main cross sz cmax |
		b := k bounds. sz := sizes at: i.
		cmax := (kids collect: [:q | h ifTrue: [ q bounds height ] ifFalse: [ q bounds width ] ]) max.
		cross := al = #start ifTrue: [ (cmax / -2) + ((h ifTrue: [ b height ] ifFalse: [ b width ]) / 2) ] ifFalse: [ al = #end ifTrue: [ (cmax / 2) - ((h ifTrue: [ b height ] ifFalse: [ b width ]) / 2) ] ifFalse: [ 0 ] ].
		main := pos + (sz / 2).
		h ifTrue: [ k at: (main - (b center x - k x))@(cross - (b center y - k y)) ] ifFalse: [ k at: (cross - (b center x - k x))@(main - (b center y - k y)) ].
		pos := pos + sz + g ].
	^ grp
]

{ #category : 'instance creation' }
MKMob class >> glyphText: s size: px [
	"one text mobject per character (so Write can lag glyph by glyph, like Manim's per-submobject Write)"
	| g total prefix |
	g := self new. total := (self text: s size: px) textWidth. prefix := 0.
	s do: [:ch | | one w |
		one := self text: (String with: ch) size: px. w := ch = Character space ifTrue: [ px * 0.27 ] ifFalse: [ one textWidth ].
		one at: ((total / -2) + prefix + (w / 2))@0. one width: 0. g add: one. prefix := prefix + w ].
	^ g
]

{ #category : 'instance creation' }
MKMob class >> graph: aBlock x: xr y: yr w: w h: h [
	| m pts |
	m := self new. pts := OrderedCollection new.
	0 to: 80 do: [:i | | xv yv | xv := xr first + ((xr last - xr first) * (i / 80)). yv := aBlock value: xv.
		pts add: ((w / -2) + (w * (i / 80)))@((h / 2) - (h * ((yv - yr first) / (yr last - yr first)))) ].
	m addPoly: pts closed: false. ^ m
]

{ #category : 'instance creation' }
MKMob class >> group: arr [
	| m |
	m := self new. arr do: [:a | m add: a ]. ^ m
]

{ #category : 'building' }
MKMob class >> labeledAxes: xr y: yr w: w h: h size: px [
	| m |
	m := self axes: xr y: yr w: w h: h.
	xr first to: xr last do: [:v | v = 0 ifFalse: [ | t | t := self text: v printString size: px. t at: ((w / -2) + (w * ((v - xr first) / (xr last - xr first))))@(px * 1.1 + 16). t width: 0. m add: t ] ].
	yr first to: yr last do: [:v | v = 0 ifFalse: [ | t | t := self text: v printString size: px. t at: (px * -0.8 - 20)@(((h / 2) - (h * ((v - yr first) / (yr last - yr first)))) + (px * 0.35)). t width: 0. m add: t ] ].
	^ m
]

{ #category : 'building' }
MKMob class >> labeledNumberLine: from to: to len: len step: st size: px [
	"number line with a label under every st-th tick"
	| m v |
	m := self numberLine: from to: to len: len.
	v := from.
	[ v <= to ] whileTrue: [ | t |
		t := self text: v printString size: px.
		t at: ((len / -2) + (len * ((v - from) / (to - from))))@(px * 1.4 + 18). t width: 0. m add: t. v := v + st ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> line: p to: q [
	| m |
	m := self new. m addPoly: { p. q } closed: false. ^ m
]

{ #category : 'instance creation' }
MKMob class >> matrix: rows size: px gap: gx by: gy [
	"Manim Matrix mobject: entries on a grid with square brackets"
	| g nr nc cw ch |
	g := self new. nr := rows size. nc := rows first size. cw := px * 1.1 + gx. ch := px + gy.
	rows doWithIndex: [:row :r | row doWithIndex: [:v :k | | t | t := self text: v printString size: px. t at: ((k - (nc + 1 / 2)) * cw)@(((r - (nr + 1 / 2)) * ch) + (px * 0.7)). t width: 0. g add: t ] ].
	g addBracketsW: nc * cw h: nr * ch.
	^ g
]

{ #category : 'instance creation' }
MKMob class >> new [
	^ super new initMob
]

{ #category : 'instance creation' }
MKMob class >> numberLine: from to: to len: len [
	| m ticks |
	m := self new.
	m addPoly: { (len / -2)@0. (len / 2)@0 } closed: false.
	from to: to do: [:v | | x | x := (len / -2) + (len * ((v - from) / (to - from))). m addPoly: { x@ -10. x@10 } closed: false ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> pieChart: values r: r [
	"filled sectors, one child per value"
	| m total ang |
	m := self new. total := values sum. ang := Float pi / -2.
	values doWithIndex: [:v :i | | a1 pts s |
		a1 := ang + (2 * Float pi * (v / total)).
		pts := OrderedCollection with: 0@0.
		0 to: 24 do: [:k | | a | a := ang + ((a1 - ang) * (k / 24)). pts add: (r * a cos)@(r * a sin) ].
		s := self polygon: pts asArray. s fill: (Color h: (i * 360 / (values size + 1)) s: 0.55 v: 0.95). s stroke: (Color r: 0.04 g: 0.07 b: 0.14). s width: 4. m add: s. ang := a1 ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> polygon: pts [
	| m |
	m := self new. m addPoly: pts closed: true. ^ m
]

{ #category : 'instance creation' }
MKMob class >> polyline: pts [
	| m |
	m := self new. m addPoly: pts closed: false. ^ m
]

{ #category : 'instance creation' }
MKMob class >> rect: w h: h [
	| m |
	m := self new. m addPoly: { (w / -2)@(h / -2). (w / 2)@(h / -2). (w / 2)@(h / 2). (w / -2)@(h / 2) } closed: true. ^ m
]

{ #category : 'building' }
MKMob class >> regular: n r: r [
	^ self polygon: ((0 to: n - 1) collect: [:i | (r * ((i * 2 * Float pi / n) - 1.5708) cos)@(r * ((i * 2 * Float pi / n) - 1.5708) sin) ])
]

{ #category : 'instance creation' }
MKMob class >> roundRect: w h: h r: r [
	| m pts corners |
	m := self new. pts := OrderedCollection new.
	corners := { (w / 2 - r)@(h / -2 + r). (w / 2 - r)@(h / 2 - r). (w / -2 + r)@(h / 2 - r). (w / -2 + r)@(h / -2 + r) }.
	corners doWithIndex: [:cn :k | 0 to: 8 do: [:i | | a | a := ((k - 2) * 1.5708) + (i * 0.19635). pts add: (cn x + (r * a cos))@(cn y + (r * a sin)) ] ].
	m addPoly: pts closed: true. ^ m
]

{ #category : 'building' }
MKMob class >> row: kids gap: g [
	^ self flex: kids horizontal: true gap: g align: #center
]

{ #category : 'building' }
MKMob class >> star: n r: r inner: ri [
	^ self polygon: ((0 to: (2 * n) - 1) collect: [:i | | rr a | rr := i even ifTrue: [ r ] ifFalse: [ ri ]. a := (i * Float pi / n) - 1.5708. (rr * a cos)@(rr * a sin) ])
]

{ #category : 'instance creation' }
MKMob class >> table: rows cellW: cw cellH: ch [
	"rows = array of arrays of strings; returns a group with grid lines and text"
	| m nr nc w h |
	m := self new. nr := rows size. nc := rows first size. w := cw * nc. h := ch * nr.
	0 to: nr do: [:r | m addPoly: { (w / -2)@((h / -2) + (r * ch)). (w / 2)@((h / -2) + (r * ch)) } closed: false ].
	0 to: nc do: [:k | m addPoly: { ((w / -2) + (k * cw))@(h / -2). ((w / -2) + (k * cw))@(h / 2) } closed: false ].
	rows doWithIndex: [:row :r | row doWithIndex: [:s :k | | tx | tx := self text: s size: 30. tx at: ((w / -2) + ((k - 0.5) * cw))@((h / -2) + ((r - 0.5) * ch)). tx width: 0. m add: tx ] ].
	^ m
]

{ #category : 'instance creation' }
MKMob class >> text: s size: px [
	| m |
	m := self new. m kind: #text. m setText: s size: px arabic: false. ^ m
]

{ #category : 'instance creation' }
MKMob class >> textAlong: s size: px points: ps closed: cl from: f0 to: f1 [
	"Text along a path: each glyph is placed at its arc length position and rotated by the tangent (rotation added later by MKRotate anims returned in the 'angles' of the group name)"
	| g pts cum n angs |
	g := self new. pts := MKPathUtil sample: ps closed: cl per: 24. cum := MKPathUtil lengths: pts. n := s size. angs := OrderedCollection new.
	1 to: n do: [:i | | r m |
		r := MKPathUtil point: pts lengths: cum at: f0 + ((f1 - f0) * ((i - 0.5) / n)).
		m := self text: (String with: (s at: i)) size: px. m at: r first. m width: 0. g add: m. angs add: r last ].
	g name: angs asArray.
	^ g
]

{ #category : 'accessing' }
MKMob >> add: m [
	children add: m. ^ m
]

{ #category : 'operations' }
MKMob >> addBracketsW: w h: h [
	| xl xr y0 y1 |
	xl := (w / -2) - 8. xr := (w / 2) + 8. y0 := (h / -2) - 4. y1 := (h / 2) + 4.
	self addPoly: { (xl + 14)@y0. xl@y0. xl@y1. (xl + 14)@y1 } closed: false.
	self addPoly: { (xr - 14)@y0. xr@y0. xr@y1. (xr - 14)@y1 } closed: false
]

{ #category : 'operations' }
MKMob >> addPoly: pts closed: cl [
	polys add: pts asArray. closed add: cl
]

{ #category : 'accessing' }
MKMob >> allMobs [
	^ { self }, (children inject: #() into: [:acc :ch | acc, ch allMobs ])
]

{ #category : 'operations' }
MKMob >> arForm: col [
	^ (Smalltalk globals at: #MKTkTextCache ifAbsentPut: [ Dictionary new ]) at: { str. size. pfont. col red roundTo: 0.05. col green roundTo: 0.05. col blue roundTo: 0.05 } ifAbsentPut: [ (Smalltalk globals at: #MKPango) form: str font: (pfont ifNil: [ 'Noto Kufi Arabic Medium' ]), ' ', size printString, 'px' rgb: { col red. col green. col blue } width: 1700 ]
]

{ #category : 'operations' }
MKMob >> arrangeDown: buff [
	| y heights total |
	heights := children collect: [:ch | ch bounds height ].
	total := heights sum + (buff * (children size - 1)). y := total / -2.
	children doWithIndex: [:ch :i | | b | b := ch bounds. ch at: (ch x)@(y + ((heights at: i) / 2) - (b center y - ch y)). y := y + (heights at: i) + buff ]
]

{ #category : 'operations' }
MKMob >> arrangeGrid: cols cellW: cw cellH: chh [
	children doWithIndex: [:ch :i | ch at: ((((i - 1) \\ cols) - ((cols - 1) / 2)) * cw)@((((i - 1) // cols) - 0) * chh) ]
]

{ #category : 'operations' }
MKMob >> arrangeRight: buff [
	"VGroup/HGroup layout: place children left to right, centred on the group origin"
	| x widths total |
	widths := children collect: [:ch | ch bounds width ].
	total := widths sum + (buff * (children size - 1)). x := total / -2.
	children doWithIndex: [:ch :i | | b | b := ch bounds. ch at: (x + ((widths at: i) / 2) - (b center x - ch x))@(ch y). x := x + (widths at: i) + buff ]
]

{ #category : 'accessing' }
MKMob >> at: p [
	px := p x. py := p y
]

{ #category : 'accessing' }
MKMob >> bg: c [
	bgCol := c
]

{ #category : 'operations' }
MKMob >> bounds [
	"local bounds of own polys and children (in this mob's parent space, ignoring rot)"
	| xs ys |
	xs := OrderedCollection new. ys := OrderedCollection new.
	polys do: [:pl | pl do: [:p | xs add: (p x * sc) + px. ys add: (p y * sc) + py ] ].
	children do: [:ch | | b | b := ch bounds. xs add: (b left * sc) + px; add: (b right * sc) + px. ys add: (b top * sc) + py; add: (b bottom * sc) + py ].
	kind = #text ifTrue: [ | w | w := self textWidth * sc / 2. xs add: px - w; add: px + w. ys add: py - (size * sc * 0.6); add: py + (size * sc * 0.6) ].
	xs isEmpty ifTrue: [ ^ (px@py) corner: (px@py) ].
	^ (xs min @ ys min) corner: (xs max @ ys max)
]

{ #category : 'accessing' }
MKMob >> center [
	^ self bounds center
]

{ #category : 'accessing' }
MKMob >> children [
	^ children
]

{ #category : 'accessing' }
MKMob >> closed [
	^ closed
]

{ #category : 'drawing' }
MKMob >> drawOn: c at: t ctx: x [
	"x = { ox. oy. cos. sin. scale. opacity }"
	| s a ca sa ox oy wx wy cx |
	(self visibleAt: t) ifFalse: [ ^ self ].
	a := rot + st drot. ca := a cos. sa := a sin.
	s := (x at: 5) * sc * st ds.
	wx := (px + st dx). wy := (py + st dy).
	ox := (x at: 1) + ((x at: 5) * (((x at: 3) * wx) - ((x at: 4) * wy))).
	oy := (x at: 2) + ((x at: 5) * (((x at: 4) * wx) + ((x at: 3) * wy))).
	cx := { ox. oy. ((x at: 3) * ca) - ((x at: 4) * sa). ((x at: 4) * ca) + ((x at: 3) * sa). s. (x at: 6) * op * st dop. (x at: 7) + a }.
	(cx at: 6) <= 0.003 ifTrue: [ ^ self ].
	self drawShadow: c ctx: cx.
	polys isEmpty ifFalse: [ self drawPolys: c ctx: cx ].
	kind = #text ifTrue: [ self drawText: c ctx: cx ].
	children do: [:ch | ch drawOn: c at: t ctx: cx ]
]

{ #category : 'drawing' }
MKMob >> drawPolys: c ctx: cx [
	| use scol fcol al total acc lo hi fk |
	use := st morph ifNil: [ polys ].
	scol := st col ifNil: [ strokeCol ].
	al := cx at: 6.
	fk := st fillK.
	(fillCol notNil and: [ fk > 0.003 ]) ifTrue: [
		fcol := fillCol alpha: fillCol alpha * al * fk.
		use doWithIndex: [:pl :i | ((closed at: i ifAbsent: [ true ]) and: [ pl size > 2 ]) ifTrue: [ MKGfx poly: (pl collect: [:p | self wpt: p ctx: cx ]) col: fcol on: c ] ] ].
	(strokeW > 0 and: [ st draw > 0.003 ]) ifFalse: [ ^ self ].
	scol := scol alpha: scol alpha * al.
	lo := 0. hi := st draw.
	st passing ifNotNil: [:w | lo := w first. hi := w last ].
	total := 0.
	use doWithIndex: [:pl :i | total := total + (self lengthOf: pl closed: (closed at: i ifAbsent: [ true ])) ].
	total < 0.0001 ifTrue: [ ^ self ].
	acc := 0.
	use doWithIndex: [:pl :i | | n cl |
		cl := closed at: i ifAbsent: [ true ].
		n := cl ifTrue: [ pl size ] ifFalse: [ pl size - 1 ].
		1 to: n do: [:k | | p q l f0 f1 a0 a1 |
			p := pl at: k. q := pl at: (k \\ pl size) + 1.
			l := (p distanceTo: q).
			a0 := acc / total. a1 := (acc + l) / total.
			acc := acc + l.
			(a1 > lo and: [ a0 < hi ]) ifTrue: [ | pp qq |
				f0 := l > 0 ifTrue: [ ((lo - a0) / (a1 - a0)) max: 0 ] ifFalse: [ 0 ]. f1 := l > 0 ifTrue: [ ((hi - a0) / (a1 - a0)) min: 1 ] ifFalse: [ 1 ].
				pp := p + ((q - p) * f0). qq := p + ((q - p) * f1).
				MKGfx seg: (self wpt: pp ctx: cx) to: (self wpt: qq ctx: cx) w: strokeW * (cx at: 5) col: scol on: c ] ] ]
]

{ #category : 'drawing' }
MKMob >> drawShadow: c ctx: cx [
	| off b col cen |
	shadowSpec ifNil: [ ^ self ].
	polys isEmpty ifTrue: [ ^ self ].
	off := shadowSpec at: 1. b := shadowSpec at: 2. col := shadowSpec at: 3.
	polys doWithIndex: [:pl :ix | (closed at: ix ifAbsent: [ true ]) ifTrue: [ | pts cx0 cy0 |
		cx0 := (pl inject: 0 into: [:a :p | a + p x ]) / pl size. cy0 := (pl inject: 0 into: [:a :p | a + p y ]) / pl size.
		0 to: 5 do: [:i | | grow |
			grow := 1 + (b * (i / 5) / 80).
			pts := pl collect: [:p | | q | q := (cx0 + ((p x - cx0) * grow))@(cy0 + ((p y - cy0) * grow)). (self wpt: q ctx: cx) + (off * (cx at: 5)) ].
			MKGfx poly: pts col: (col alpha: (col alpha * (cx at: 6)) / 6 * 1.4) on: c ] ] ]
]

{ #category : 'drawing' }
MKMob >> drawText: c ctx: cx [
	| col a rv f w form k |
	col := (st col ifNil: [ strokeCol ]).
	a := cx at: 6. rv := st reveal.
	rv <= 0.003 ifTrue: [ ^ self ].
	arabic ifTrue: [
		col := MKGfx mix: bgCol with: col k: a.
		form := self arForm: col. w := form width - 20.
		c pathTransform restoreAfter: [
			c pathTransform translateX: (cx at: 1) Y: (cx at: 2).
			c pathTransform rotateByRadians: (cx at: 7).
			c pathTransform scaleBy: (cx at: 5).
			c pathTransform translateX: w / -2 Y: form height / -2.
			c clipBy: ((w - (w * rv) - 10)@0 corner: (w + 20)@(form height + 4)) during: [
				c setPaint: (form asAthensPaintOn: c).
				c drawShape: (0@0 corner: form extent) ] ].
		^ self ].
	f := LogicalFont familyName: fam pointSize: size.
	k := (str size * rv) ceiling max: 1.
	w := f widthOfString: str.
	c pathTransform restoreAfter: [
		c pathTransform translateX: (cx at: 1) Y: (cx at: 2).
		c pathTransform rotateByRadians: (cx at: 7).
		c pathTransform scaleBy: (cx at: 5).
		c pathTransform translateX: w / -2 Y: f getPreciseAscent / 2 negated.
		c setFont: f.
		c setPaint: (col alpha: col alpha * a).
		c drawString: str from: 1 to: (k min: str size) ]
]

{ #category : 'accessing' }
MKMob >> family: f [
	fam := f
]

{ #category : 'accessing' }
MKMob >> fill: c [
	fillCol := c
]

{ #category : 'accessing' }
MKMob >> fillCol [
	^ fillCol
]

{ #category : 'operations' }
MKMob >> fitAt: p [
	"put the INK CENTRE of this text at p (measured with real glyph ink: Latin text via Athens drawString is drawn 1.10*size above its anchor; Pango text (Arabic, mono) is centred in its layout but 10px right of centre)"
	| q |
	q := arabic ifTrue: [ (p x - 10)@p y ] ifFalse: [ p x@(p y + (size * 1.10)) ].
	self at: q
]

{ #category : 'accessing' }
MKMob >> fitScale: maxW [
	"shrink a too wide text so it fits maxW px"
	| w |
	w := self textWidth. w > maxW ifTrue: [ self scale: maxW / w ]
]

{ #category : 'accessing' }
MKMob >> fontSize [
	^ size
]

{ #category : 'initialization' }
MKMob >> initMob [
	kind := #shape. polys := OrderedCollection new. closed := OrderedCollection new. children := OrderedCollection new.
	px := 0. py := 0. sc := 1. rot := 0. strokeCol := Color white. fillCol := nil. strokeW := 5. op := 1.
	fam := 'Source Sans Pro'. ups := OrderedCollection new. st := MKState new. st reset. size := 40. arabic := false. bgCol := Color r: 0.04 g: 0.07 b: 0.14
]

{ #category : 'accessing' }
MKMob >> introAt [
	^ introAt
]

{ #category : 'accessing' }
MKMob >> introAt: t [
	introAt := t
]

{ #category : 'testing' }
MKMob >> isGroup [
	^ children notEmpty
]

{ #category : 'testing' }
MKMob >> isText [
	^ kind = #text
]

{ #category : 'accessing' }
MKMob >> kind: k [
	kind := k
]

{ #category : 'operations' }
MKMob >> leaves [
	children isEmpty ifTrue: [ ^ { self } ].
	^ ((polys notEmpty or: [ kind = #text ]) ifTrue: [ { self } ] ifFalse: [ #() ]), (children inject: #() into: [:acc :ch | acc, ch leaves ])
]

{ #category : 'operations' }
MKMob >> lengthOf: pl closed: cl [
	| t n |
	t := 0. n := cl ifTrue: [ pl size ] ifFalse: [ pl size - 1 ].
	1 to: n do: [:k | t := t + ((pl at: k) distanceTo: (pl at: (k \\ pl size) + 1)) ].
	^ t
]

{ #category : 'accessing' }
MKMob >> lineNo [
	^ name
]

{ #category : 'accessing' }
MKMob >> mono [
	fam := 'DejaVu Sans Mono'. pfont := 'DejaVu Sans Mono'. arabic := true
]

{ #category : 'accessing' }
MKMob >> name: n [
	name := n
]

{ #category : 'accessing' }
MKMob >> opacity: o [
	op := o
]

{ #category : 'accessing' }
MKMob >> polys [
	^ polys
]

{ #category : 'accessing' }
MKMob >> pos [
	^ px @ py
]

{ #category : 'accessing' }
MKMob >> removeAt [
	^ removeAt
]

{ #category : 'accessing' }
MKMob >> removeAt: t [
	removeAt := t
]

{ #category : 'accessing' }
MKMob >> resetTree [
	st reset. children do: [:ch | ch resetTree ]
]

{ #category : 'accessing' }
MKMob >> rot [
	^ rot
]

{ #category : 'accessing' }
MKMob >> rotate: r [
	rot := r
]

{ #category : 'accessing' }
MKMob >> runUpdatersAt: t [
	ups do: [:u | u value: self value: t ]. children do: [:ch | ch runUpdatersAt: t ]
]

{ #category : 'accessing' }
MKMob >> sc [
	^ sc
]

{ #category : 'accessing' }
MKMob >> scale: s [
	sc := s
]

{ #category : 'initialization' }
MKMob >> setRect: w h: h [
	polys := OrderedCollection new. closed := OrderedCollection new.
	self addPoly: { 0@(h / -2). w@(h / -2). w@(h / 2). 0@(h / 2) } closed: true
]

{ #category : 'initialization' }
MKMob >> setText: s size: px arabic: ar [
	str := s. size := px. arabic := ar. strokeW := 0
]

{ #category : 'operations' }
MKMob >> shadow: off blur: b color: col [
	"Motion Canvas shadowOffset / shadowBlur (approximation: stacked grown copies)"
	shadowSpec := { off. b. col }
]

{ #category : 'operations' }
MKMob >> shapeKey [
	"TransformMatchingShapes key: points centred, scaled to height 1, rounded to 3 decimals"
	| all xs ys cx cy h |
	all := polys inject: #() into: [:acc :pl | acc, pl ].
	all isEmpty ifTrue: [ ^ str printString ].
	xs := all collect: [:p | p x ]. ys := all collect: [:p | p y ].
	cx := (xs min + xs max) / 2. cy := (ys min + ys max) / 2. h := ((ys max - ys min) max: 0.001).
	^ (all collect: [:p | ((((p x - cx) / h) * 1000) rounded)@((((p y - cy) / h) * 1000) rounded) ]) asArray printString hash printString
]

{ #category : 'accessing' }
MKMob >> st [
	^ st
]

{ #category : 'accessing' }
MKMob >> stroke: c [
	strokeCol := c
]

{ #category : 'accessing' }
MKMob >> strokeCol [
	^ strokeCol
]

{ #category : 'accessing' }
MKMob >> textString [
	^ str ifNil: [ '' ]
]

{ #category : 'accessing' }
MKMob >> textWidth [
	| f |
	arabic ifTrue: [ ^ (self arForm: Color white) width - 20 ].
	f := LogicalFont familyName: fam pointSize: size.
	^ f widthOfString: str
]

{ #category : 'operations' }
MKMob >> tokens: line [
	"tiny code tokenizer: kind per token (keyword, string, number, comment, plain, space)"
	| out i n kw w |
	kw := #('function' 'const' 'let' 'var' 'return' 'if' 'else' 'for' 'while' 'class' 'def' 'import' 'from' 'yield' 'new' 'in' 'of' 'true' 'false' 'await' 'async').
	out := OrderedCollection new. i := 1. n := line size.
	[ i <= n ] whileTrue: [ | ch j |
		ch := line at: i.
		(ch = $/ and: [ i < n and: [ (line at: i + 1) = $/ ] ]) ifTrue: [ out add: { #comment. line copyFrom: i to: n }. i := n + 1 ]
		ifFalse: [ (ch = $# ) ifTrue: [ out add: { #comment. line copyFrom: i to: n }. i := n + 1 ]
		ifFalse: [ ((ch = $') or: [ ch = $" ]) ifTrue: [ j := i + 1. [ j <= n and: [ (line at: j) ~= ch ] ] whileTrue: [ j := j + 1 ]. j := j min: n. out add: { #string. line copyFrom: i to: j }. i := j + 1 ]
		ifFalse: [ ch isLetter ifTrue: [ j := i. [ j <= n and: [ (line at: j) isAlphaNumeric or: [ (line at: j) = $_ ] ] ] whileTrue: [ j := j + 1 ]. w := line copyFrom: i to: j - 1. out add: { (kw includes: w) ifTrue: [ #keyword ] ifFalse: [ ((j <= n and: [ (line at: j) = $( ]) ifTrue: [ #call ] ifFalse: [ #plain ]) ]. w }. i := j ]
		ifFalse: [ ch isDigit ifTrue: [ j := i. [ j <= n and: [ (line at: j) isDigit or: [ (line at: j) = $. ] ] ] whileTrue: [ j := j + 1 ]. out add: { #number. line copyFrom: i to: j - 1 }. i := j ]
		ifFalse: [ out add: { ch = Character space ifTrue: [ #space ] ifFalse: [ #plain ]. String with: ch }. i := i + 1 ] ] ] ] ] ].
	^ out
]

{ #category : 'accessing' }
MKMob >> updater: aBlock [
	ups add: aBlock
]

{ #category : 'accessing' }
MKMob >> visibleAt: t [
	^ (introAt isNil or: [ t >= introAt ]) and: [ removeAt isNil or: [ t < removeAt ] ]
]

{ #category : 'operations' }
MKMob >> waveBump: lx wave: wv [
	"wv = { centre x. half width. amplitude }, amplitude already envelope scaled"
	| d |
	d := (lx - (wv at: 1)) / (wv at: 2).
	^ (d abs < 1) ifTrue: [ (d * Float pi * 2) cos * (1 - d abs) ] ifFalse: [ 0 ]
]

{ #category : 'operations' }
MKMob >> waveDisp: wx wave: wv [
	"Manim ApplyWave homotopy: wv = { xmin. xmax. amplitude(px). alpha. time_width. ripples }"
	| upper lower rel phase |
	upper := (wv at: 4) * (1 + (wv at: 5)). lower := upper - (wv at: 5).
	rel := (wx - (wv at: 1)) / ((wv at: 2) - (wv at: 1)).
	phase := (rel - lower) / (upper - lower).
	^ MKRate wave: phase ripples: (wv at: 6)
]

{ #category : 'accessing' }
MKMob >> width: w [
	strokeW := w
]

{ #category : 'operations' }
MKMob >> wpt: p ctx: cx [
	| lx ly wx wy |
	lx := p x. ly := p y.
	wx := (cx at: 1) + ((cx at: 5) * (((cx at: 3) * lx) - ((cx at: 4) * ly))).
	wy := (cx at: 2) + ((cx at: 5) * (((cx at: 4) * lx) + ((cx at: 3) * ly))).
	st wave ifNotNil: [:wv | wy := wy - ((wv at: 3) * (self waveDisp: wx wave: wv)) ].
	^ wx @ wy
]

{ #category : 'operations' }
MKMob >> wrapped: s width: wd size: px align: al [
	"text wrapping: greedy word wrap using measured widths; returns a group of line mobs"
	| words lines cur g y lineH arabicFlag |
	arabicFlag := false.
	words := s substrings: ' '. lines := OrderedCollection new. cur := ''.
	words do: [:w | | try m |
		try := cur isEmpty ifTrue: [ w ] ifFalse: [ cur, ' ', w ].
		m := (try anySatisfy: [:ch | ch asInteger > 1535]) ifTrue: [ MKMob arText: try size: px ] ifFalse: [ MKMob text: try size: px ].
		(m textWidth > wd and: [ cur notEmpty ]) ifTrue: [ lines add: cur. cur := w ] ifFalse: [ cur := try ] ].
	cur isEmpty ifFalse: [ lines add: cur ].
	g := MKMob new. lineH := px * 1.35.
	lines doWithIndex: [:ln :i | | m xx |
		m := (ln anySatisfy: [:ch | ch asInteger > 1535]) ifTrue: [ MKMob arText: ln size: px ] ifFalse: [ MKMob text: ln size: px ]. xx := al = #left ifTrue: [ (wd / -2) + (m textWidth / 2) ] ifFalse: [ al = #right ifTrue: [ (wd / 2) - (m textWidth / 2) ] ifFalse: [ 0 ] ].
		m at: xx@((i - 1) * lineH). m width: 0. g add: m ].
	^ g
]

{ #category : 'accessing' }
MKMob >> x [
	^ px
]

{ #category : 'accessing' }
MKMob >> y [
	^ py
]
