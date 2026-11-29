"
Maths visuals: equations with fractions and superscripts, matrices, matrix times vector, probability tree, algebra solving chain, number line, intervals, Venn diagrams.
"
Class {
	#name : 'MKMathVisuals',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKMathVisuals class >> brackets: tl at: p w: w h: h start: t [
	"square brackets around a w x h block centred at p"
	{ -1. 1 } do: [:sd | | bx pl |
		bx := p x + (sd * ((w / 2) + 18)).
		pl := MKMob polyline: { (bx - (sd * 14))@(p y - (h / 2) - 8). bx@(p y - (h / 2) - 8). bx@(p y + (h / 2) + 8). (bx - (sd * 14))@(p y + (h / 2) + 8) }. pl stroke: Color white. pl width: 4. tl add: pl. MKDevVisuals fade: pl tl: tl from: t to: nil ]
]

{ #category : 'building' }
MKMathVisuals class >> edgeLabelFrom: a to: b [
	"label anchor beside the middle of an edge: pushed 34px off the line along its upward normal, so text never sits on the stroke"
	| dx dy len |
	dx := b x - a x. dy := b y - a y. len := ((dx * dx) + (dy * dy)) sqrt max: 1.
	^ (((a x + b x) / 2) + (dy / len * 34)) @ (((a y + b y) / 2) - (dx abs / len * 34))
]

{ #category : 'building' }
MKMathVisuals class >> equation: tl parts: ps at: p size: px start: t gap: gp [
	"equation reveal. parts: strings (shown as text, sup/sub not supported) or {numerator. denominator} fractions (bar between). Laid out left to right from the measured width of every part, centred on p, revealed one by one. Returns the x centre of every part"
	| ws gapPx total x xs |
	gapPx := px * 0.35. ws := ps collect: [:q | q isString ifTrue: [ (MKMob text: q size: px) textWidth ] ifFalse: [ q size = 3 ifTrue: [ (MKMob text: q first size: px) textWidth + ((MKMob text: q last size: px * 0.6) textWidth) + 4 ] ifFalse: [ ((MKMob text: q first size: px) textWidth max: (MKMob text: q last size: px) textWidth) + 20 ] ] ].
	total := ws sum + ((ps size - 1) * gapPx). x := p x - (total / 2). xs := OrderedCollection new.
	ps doWithIndex: [:q :i | | w cx tt |
		w := ws at: i. cx := x + (w / 2). x := x + w + gapPx. xs add: cx. tt := t + ((i - 1) * gp).
		q isString
			ifTrue: [ | l | l := MKDevVisuals label: q size: px color: Color white at: cx@p y. tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ]
			ifFalse: [ q size = 3 ifTrue: [ | bw base sc sy | bw := (MKMob text: q first size: px) textWidth. base := MKDevVisuals label: q first size: px color: Color white at: (cx - (w / 2) + (bw / 2))@p y.
				sc := MKDevVisuals label: q last size: px * 0.6 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (cx + (w / 2) - ((MKMob text: q last size: px * 0.6) textWidth / 2))@(p y + ((q at: 2) = #sup ifTrue: [ px * -0.42 ] ifFalse: [ px * 0.32 ])).
				tl add: base. tl add: sc. MKDevVisuals fade: base tl: tl from: tt to: nil. MKDevVisuals fade: sc tl: tl from: tt to: nil ] ifFalse: [ | a b ln | a := MKDevVisuals label: q first size: px color: Color white at: cx@(p y - (px * 0.75)). b := MKDevVisuals label: q last size: px color: Color white at: cx@(p y + (px * 0.75)).
				ln := MKMob line: (cx - (w / 2))@p y to: (cx + (w / 2))@p y. ln stroke: Color white. ln width: 4. tl add: a. tl add: b. tl add: ln.
				MKDevVisuals fade: a tl: tl from: tt to: nil. MKDevVisuals fade: b tl: tl from: tt to: nil. MKDevVisuals fade: ln tl: tl from: tt to: nil ] ] ].
	^ xs asArray
]

{ #category : 'building' }
MKMathVisuals class >> interval: tl on: nl from: a to: b openLo: ol openHi: oh y: y color: c label: s start: t [
	"interval on a number line: thick segment, hollow end = open, filled end = closed. nl = result of numberLine:. label sits above the middle"
	| xa xb sg bg |
	xa := nl first + ((a - nl last) * (nl at: 2)). xb := nl first + ((b - nl last) * (nl at: 2)).
	bg := Color r: 0.03 g: 0.05 b: 0.1.
	sg := MKMob line: xa@y to: xb@y. sg stroke: c. sg width: 12. tl add: sg. MKDevVisuals fade: sg tl: tl from: t to: nil.
	{ xa -> ol. xb -> oh } do: [:as | | d |
		d := MKMob circle: 14. d at: as key@y. d stroke: c. d width: 5. d fill: (as value ifTrue: [ bg ] ifFalse: [ c ]). tl add: d. MKDevVisuals fade: d tl: tl from: t to: nil ].
	s notNil ifTrue: [ | l | l := MKDevVisuals label: s size: 30 color: c at: ((xa + xb) / 2)@(y - 40). tl add: l. MKDevVisuals fade: l tl: tl from: t + 0.3 to: nil ].
	^ { xa. xb }
]

{ #category : 'building' }
MKMathVisuals class >> matVec: tl rows: rs vec: vs at: p start: t gap: gp [
	"matrix times vector, step by step: for each row the row is boxed, the sum of products is written under the equation, and the result entry appears. A (nr x nc) times v (nc). Returns the end time"
	| nr nc cw ch ax vx rx hl res T4 |
	T4 := Smalltalk globals at: #MKWidgets.
	nr := rs size. nc := (rs at: 1) size. cw := 90. ch := 74.
	ax := p x - 330. vx := p x - 20. rx := p x + 250.
	self matrixBlock: tl rows: rs at: ax@(p y) cw: cw ch: ch start: t.
	self matrixBlock: tl rows: (vs collect: [:e | { e } ]) at: vx@(p y) cw: cw ch: ch start: t + 0.2.
	(MKDevVisuals label: '=' size: 56 color: Color white at: (p x + 115)@(p y)) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: t + 0.4 to: nil ].
	self brackets: tl at: rx@(p y) w: cw h: nr * ch start: t + 0.4.
	res := rs collect: [:r | | s | s := 0. r doWithIndex: [:e :j | s := s + (e * (vs at: j)) ]. s ].
	rs doWithIndex: [:r :i | | ti y row e txt |
		ti := t + 1 + ((i - 1) * gp). y := p y - ((nr * ch) / 2) + ((i - 0.5) * ch).
		row := MKDevVisuals box: (nc * cw) + 24 h: ch - 8 at: ax@y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.18). tl add: row. T4 show: row tl: tl from: ti to: ti + gp.
		txt := String streamContents: [:ws | r doWithIndex: [:v :j | j > 1 ifTrue: [ ws nextPutAll: ' + ' ]. ws nextPutAll: v printString; nextPutAll: '*'; nextPutAll: (vs at: j) printString ]. ws nextPutAll: ' = '; nextPutAll: (res at: i) printString ].
		(MKDevVisuals label: txt size: 36 color: (Color r: 0.95 g: 0.78 b: 0.3) at: p x@(p y + ((nr * ch) / 2) + 90)) in: [:l | tl add: l. T4 show: l tl: tl from: ti to: ti + gp ].
		e := MKDevVisuals label: (res at: i) printString size: 44 color: (Color r: 0.5 g: 0.9 b: 0.6) at: rx@y. tl add: e. MKDevVisuals fade: e tl: tl from: ti + (gp * 0.6) to: nil ].
	hl := MKDevVisuals box: cw - 6 h: (nr * ch) + 4 at: vx@(p y) stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.4 g: 0.8 b: 1 alpha: 0.12). tl add: hl. T4 show: hl tl: tl from: t + 1 to: t + 1 + (nr * gp).
	^ t + 1 + (nr * gp) + 0.8
]

{ #category : 'building' }
MKMathVisuals class >> matrix: tl rows: rs at: p cell: cs size: px start: t gap: gp hl: hl [
	"matrix with square brackets (Manim Matrix: bracket + entries on a grid; Manim default h_buff 1.3, v_buff 0.8 in text heights). cs = {cell w. cell h}; hl = {row. col} cells to ring or nil. Returns the point of each cell centre as Array of Arrays"
	| nr nc w h x0 y0 pts |
	nr := rs size. nc := (rs collect: [:r | r size ]) max. w := nc * cs first. h := nr * (cs at: 2). x0 := p x - (w / 2). y0 := p y - (h / 2). pts := OrderedCollection new.
	{ -1. 1 } do: [:sd | | bx pl |
		bx := p x + (sd * ((w / 2) + 18)).
		pl := MKMob polyline: { (bx - (sd * 14))@(y0 - 8). bx@(y0 - 8). bx@(y0 + h + 8). (bx - (sd * 14))@(y0 + h + 8) }. pl stroke: Color white. pl width: 4. tl add: pl. MKDevVisuals fade: pl tl: tl from: t to: nil ].
	rs doWithIndex: [:r :i | | row | row := OrderedCollection new.
		r doWithIndex: [:v :j | | c l tt |
			c := (x0 + ((j - 0.5) * cs first))@(y0 + ((i - 0.5) * (cs at: 2))). row add: c. tt := t + 0.2 + (((i - 1) * nc) + (j - 1) * gp).
			l := MKDevVisuals label: v asString size: px color: Color white at: c. tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ].
		pts add: row asArray ].
	hl notNil ifTrue: [ | c b | c := (pts at: hl first) at: hl last. b := MKDevVisuals box: cs first - 10 h: (cs at: 2) - 10 at: c stroke: (Color r: 1 g: 0.45 b: 0.45) fill: (Color r: 1 g: 0.3 b: 0.3 alpha: 0.2). b width: 4. tl add: b. MKDevVisuals fade: b tl: tl from: t + 0.4 + (nr * nc * gp) to: nil ].
	^ pts asArray
]

{ #category : 'building' }
MKMathVisuals class >> matrixBlock: tl rows: rs at: p cw: cw ch: ch start: t [
	"brackets and centred entries of a plain grid (no highlight)"
	| nr nc x0 y0 |
	nr := rs size. nc := (rs collect: [:r | r size ]) max. x0 := p x - (nc * cw / 2). y0 := p y - (nr * ch / 2).
	self brackets: tl at: p w: nc * cw h: nr * ch start: t.
	rs doWithIndex: [:r :i | r doWithIndex: [:v :j | | l |
		l := MKDevVisuals label: v printString size: 40 color: Color white at: (x0 + ((j - 0.5) * cw))@(y0 + ((i - 0.5) * ch)). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil ] ]
]

{ #category : 'building' }
MKMathVisuals class >> numberLine: tl lo: lo hi: hi at: p len: len step: st major: mj start: t [
	"number line (Manim NumberLine idea: ticks every st, longer ticks plus a label on multiples of mj, arrow tip at the right end). p = centre. Returns {x of lo. px per unit. lo}"
	| x0 u ln v |
	u := len / (hi - lo). x0 := p x - (len / 2).
	ln := MKMob line: (x0 - 20)@p y to: (x0 + len + 24)@p y. ln stroke: Color white. ln width: 4. tl add: ln. MKDevVisuals fade: ln tl: tl from: t to: nil.
	{ MKMob line: (x0 + len + 24)@p y to: (x0 + len + 4)@(p y - 10). MKMob line: (x0 + len + 24)@p y to: (x0 + len + 4)@(p y + 10) } do: [:h | h stroke: Color white. h width: 4. tl add: h. MKDevVisuals fade: h tl: tl from: t to: nil ].
	v := lo.
	[ v <= (hi + 0.0001) ] whileTrue: [ | r big x tk hh |
		r := (v - lo) / mj. big := (r - r rounded) abs < 0.0001. hh := big ifTrue: [ 18 ] ifFalse: [ 9 ].
		x := x0 + ((v - lo) * u).
		tk := MKMob line: x@(p y - hh) to: x@(p y + hh). tk stroke: Color white. tk width: 3. tl add: tk. MKDevVisuals fade: tk tl: tl from: t to: nil.
		big ifTrue: [ | l | l := MKDevVisuals label: (self numberText: v) size: 30 color: Color white at: x@(p y + 52). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil ].
		v := v + st ].
	^ { x0. u. lo }
]

{ #category : 'building' }
MKMathVisuals class >> numberText: v [
	^ (v isInteger or: [ (v - v rounded) abs < 0.0001 ]) ifTrue: [ v rounded printString ] ifFalse: [ v printString ]
]

{ #category : 'building' }
MKMathVisuals class >> probTree: tl root: rt branches: bs at: p dx: dx dy: dy start: t gap: gp [
	"probability tree, 2 levels. bs = { {label. prob. { {label. prob}. ... } } ... }. Edges carry the probability, leaves show the product (probability of the path)"
	| r n y0 k |
	r := MKDevVisuals box: 170 h: 60 at: p stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: r. MKDevVisuals fade: r tl: tl from: t to: nil.
	(MKDevVisuals label: rt size: 28 color: Color white at: p) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil ].
	n := (bs inject: 0 into: [:a :b | a + b last size ]). k := 0. y0 := p y - ((n - 1) * dy / 2).
	bs doWithIndex: [:b :i | | kids mid cy bn tt |
		kids := b last. tt := t + (i * gp * 2).
		cy := y0 + ((k + ((kids size - 1) / 2)) * dy). mid := (p x + dx)@cy.
		bn := MKDevVisuals box: 170 h: 60 at: mid stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.07 g: 0.12 b: 0.2). tl add: bn. MKDevVisuals fade: bn tl: tl from: tt to: nil.
		(MKDevVisuals label: b first size: 26 color: Color white at: mid) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ].
		MKDiagrams path: tl pts: { (p x + 85)@p y. (mid x - 85)@mid y } color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: false from: tt.
		(MKDevVisuals label: (b at: 2) printString size: 24 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (self edgeLabelFrom: ((p x + 85)@p y) to: ((mid x - 85)@mid y))) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ].
		kids doWithIndex: [:kd :j | | ly lp lf pr |
			ly := y0 + ((k + j - 1) * dy). lp := (p x + (dx * 2))@ly.
			MKDiagrams path: tl pts: { (mid x + 85)@mid y. (lp x - 85)@ly } color: (Color r: 0.7 g: 0.75 b: 0.9) width: 3 head: false from: tt + gp.
			lf := MKDevVisuals box: 170 h: 60 at: lp stroke: (Color r: 0.5 g: 0.9 b: 0.6) fill: (Color r: 0.07 g: 0.18 b: 0.12). tl add: lf. MKDevVisuals fade: lf tl: tl from: tt + gp to: nil.
			(MKDevVisuals label: kd first size: 26 color: Color white at: lp) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: tt + gp to: nil ].
			(MKDevVisuals label: (kd at: 2) printString size: 24 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (self edgeLabelFrom: ((mid x + 85)@mid y) to: ((lp x - 85)@ly))) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: tt + gp to: nil ].
			pr := (b at: 2) * (kd at: 2).
			(MKDevVisuals label: '= ', ((pr * 100) roundTo: 0.01) printString, '%' size: 26 color: (Color r: 0.5 g: 0.9 b: 0.6) at: (lp x + 175)@ly) in: [:l | tl add: l. MKDevVisuals fade: l tl: tl from: tt + gp + 0.3 to: nil ] ].
		k := k + kids size ].
	^ t + (bs size * gp * 2) + 1

]

{ #category : 'building' }
MKMathVisuals class >> solveChain: tl steps: ss at: p size: px start: t gap: gp [
	"algebra solving chain: each step = {equation text. note}. Equations stack downward, centred on p x, a short connector between them, the note (what was done) in gold to the right. Returns the end time"
	| step |
	step := px * 1.9.
	ss doWithIndex: [:s :i | | y tt l n |
		y := p y + ((i - 1) * step). tt := t + ((i - 1) * gp).
		l := MKDevVisuals label: s first size: px color: Color white at: p x@y. tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil.
		i > 1 ifTrue: [ | c | c := MKMob line: p x@(y - step + (px * 0.7)) to: p x@(y - (px * 0.7)). c stroke: (Color r: 0.5 g: 0.55 b: 0.7). c width: 3. tl add: c. MKDevVisuals fade: c tl: tl from: tt to: nil ].
		(s at: 2) notNil ifTrue: [ n := MKDevVisuals label: (s at: 2) size: px * 0.6 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (p x + 330)@(y - (step / 2)). tl add: n. MKDevVisuals fade: n tl: tl from: tt - 0.1 to: nil ] ].
	^ t + (ss size * gp) + 0.8
]

{ #category : 'building' }
MKMathVisuals class >> venn: tl sets: ss notes: ns start: t gap: gp [
	"Venn diagram. ss = { {name. color. centre. radius}. ... } (translucent discs, name outside the disc, away from the middle). ns = { {text. point. color}. ... } labels placed inside overlap regions, shown after the discs"
	| mean |
	mean := (ss inject: 0@0 into: [:a :s | a + (s at: 3) ]) / ss size.
	ss doWithIndex: [:s :i | | d l dir tt c |
		tt := t + ((i - 1) * gp). c := s at: 2.
		d := MKMob circle: (s at: 4). d at: (s at: 3). d stroke: c. d width: 4. d fill: (Color r: c red g: c green b: c blue alpha: 0.28). tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil.
		dir := (s at: 3) - mean. dir := dir = (0@0) ifTrue: [ 0@(-1) ] ifFalse: [ dir / (dir r max: 1) ].
		l := MKDevVisuals label: (s first) size: 34 color: c at: ((s at: 3) + (dir * ((s at: 4) + 30))). l fitAt: ((s at: 3) + (dir * ((s at: 4) + 30)) + ((dir x * ((l textWidth / 2) + 16))@0)). tl add: l. MKDevVisuals fade: l tl: tl from: tt + 0.2 to: nil ].
	ns doWithIndex: [:n :i | | l |
		l := MKDevVisuals label: n first size: 28 color: (n at: 3) at: (n at: 2). tl add: l. MKDevVisuals fade: l tl: tl from: t + (ss size * gp) + ((i - 1) * 0.4) to: nil ].
	^ t + (ss size * gp) + (ns size * 0.4) + 0.5
]
