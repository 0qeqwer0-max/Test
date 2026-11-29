"
Developer visuals: terminal, file tree, call stack, array cells, pointers, linked lists, sequence diagram v1, git graph, diff view, sorting bars, tidy tree layout. Layout of the tree follows Manim graph.py.
"
Class {
	#name : 'MKDevVisuals',
	#superclass : 'MKToolkit',
	#category : 'MK-Tech',
	#package : 'MK-Tech'
}

{ #category : 'building' }
MKDevVisuals class >> bars: tl values: vs at: pos width: bw maxH: mh [
	"sorting bars standing on a baseline at pos; returns the Array of bar mobs"
	| mx out |
	mx := (vs inject: 1 into: [:a :b | a max: b ]). out := OrderedCollection new.
	vs doWithIndex: [:v :i | | h b |
		h := v / mx * mh. b := MKMob roundRect: bw - 8 h: h r: 6. b at: (pos x + ((i - 1) * bw))@(pos y - (h / 2)). b stroke: (Color r: 0.45 g: 0.65 b: 1). b fill: (Color r: 0.45 g: 0.65 b: 1 alpha: 0.85). tl add: b. out add: b ].
	^ out asArray
]

{ #category : 'building' }
MKDevVisuals class >> cells: tl values: vs at: pos cell: cs start: t gap: gp [
	"array / memory cells with indices; returns an Array of the cell boxes"
	| out |
	out := OrderedCollection new.
	vs doWithIndex: [:v :i | | b l ix tt p |
		p := (pos x + ((i - 1) * cs))@pos y. tt := t + ((i - 1) * gp).
		b := self box: cs - 6 h: cs - 6 at: p stroke: (Color r: 0.45 g: 0.65 b: 1) fill: (Color r: 0.1 g: 0.16 b: 0.3). tl add: b. self fade: b tl: tl from: tt to: nil.
		l := self label: v printString size: cs * 0.42 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil.
		ix := self label: (i - 1) printString size: cs * 0.28 color: (Color r: 0.55 g: 0.6 b: 0.7) at: p x@(p y + (cs * 0.72)). tl add: ix. self fade: ix tl: tl from: tt to: nil.
		out add: b ].
	^ out asArray
]

{ #category : 'building' }
MKDevVisuals class >> diff: tl old: o new: n at: pos size: px start: t gap: gp [
	"unified line diff view (LCS): common lines grey, removed red with bar, added green with bar"
	| dp rows i j w now y |
	dp := (0 to: o size) collect: [:k | Array new: n size + 1 withAll: 0 ].
	o size to: 1 by: -1 do: [:a | n size to: 1 by: -1 do: [:b | (dp at: a) at: b put: ((o at: a) = (n at: b) ifTrue: [ ((dp at: a + 1) at: b + 1) + 1 ] ifFalse: [ (((dp at: a + 1) at: b) max: ((dp at: a) at: b + 1)) ]) ] ].
	rows := OrderedCollection new. i := 1. j := 1.
	[ i <= o size or: [ j <= n size ] ] whileTrue: [
		(i <= o size and: [ j <= n size and: [ (o at: i) = (n at: j) ] ]) ifTrue: [ rows add: { $ . o at: i }. i := i + 1. j := j + 1 ]
		ifFalse: [ (j > n size or: [ i <= o size and: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ] ]) ifTrue: [ rows add: { $-. o at: i }. i := i + 1 ] ifFalse: [ rows add: { $+. n at: j }. j := j + 1 ] ] ].
	w := (rows inject: 0 into: [:a :r | a max: r last size ]) * px * 0.602 + 80. now := t.
	rows doWithIndex: [:r :k | | c bar m |
		y := pos y + ((k - 1) * px * 1.5).
		c := r first = $- ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ r first = $+ ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ Color r: 0.7 g: 0.74 b: 0.84 ] ].
		r first = $  ifFalse: [ bar := MKMob rect: w h: px * 1.45. bar at: (pos x + (w / 2) - 20)@y. bar stroke: (c alpha: 0.0). bar fill: (c alpha: 0.16). tl add: bar. self fade: bar tl: tl from: now to: nil ].
		m := self mono: (String with: r first), ' ', r last size: px color: c at: pos x@y. tl add: m. self fade: m tl: tl from: now to: nil.
		now := now + gp ].
	^ now
]

{ #category : 'building' }
MKDevVisuals class >> fileTree: tl entries: es at: pos size: px start: t gap: gp [
	"file tree: entries {depth. name. #dir or #file}; returns a Dictionary name -> row centre y"
	| ys |
	ys := Dictionary new.
	es doWithIndex: [:e :i | | y x ic m tt |
		y := pos y + ((i - 1) * px * 1.6). x := pos x + ((e first) * px * 1.2). ys at: (e at: 2) put: y.
		tt := t + ((i - 1) * gp).
		ic := (e at: 3) = #dir ifTrue: [ MKMob roundRect: px * 0.8 h: px * 0.55 r: 4 ] ifFalse: [ MKMob rect: px * 0.5 h: px * 0.65 ].
		ic at: x@(y + (px * 0.25)). ic stroke: ((e at: 3) = #dir ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color r: 0.6 g: 0.65 b: 0.75 ]). ic fill: (((e at: 3) = #dir) ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.5 ] ifFalse: [ Color r: 0.2 g: 0.24 b: 0.34 ]). tl add: ic. self fade: ic tl: tl from: tt to: nil.
		m := self mono: (e at: 2) size: px color: Color white at: (x + (px * 0.8))@y. tl add: m. self fade: m tl: tl from: tt to: nil ].
	^ ys
]

{ #category : 'building' }
MKDevVisuals class >> git: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	"git graph: commits {id. lane. col. parents(ids)}; lanes get their own colour; returns Dictionary id -> point"
	| pts pal |
	pts := Dictionary new. pal := { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55 }.
	cs do: [:c | pts at: c first put: (pos x + ((c at: 3) * dx))@(pos y + ((c at: 2) * dy)) ].
	cs doWithIndex: [:c :i | | tt p col d lb |
		tt := t + ((i - 1) * gp). p := pts at: c first. col := pal at: ((c at: 2) \\ pal size) + 1.
		(c at: 4) do: [:par | | ln | ln := MKMob line: (pts at: par) to: p. ln stroke: col. ln width: 5. tl add: ln. self fade: ln tl: tl from: tt to: nil ].
		d := MKMob dot: 16. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. self fade: d tl: tl from: tt to: nil.
		lb := self mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: (p x - 24)@(p y - 40). tl add: lb. self fade: lb tl: tl from: tt to: nil ].
	^ pts
]

{ #category : 'building' }
MKDevVisuals class >> linked: tl values: vs at: pos cell: cs start: t gap: gp [
	"linked list: value boxes joined by arrows, ends in null"
	| out |
	out := OrderedCollection new.
	vs doWithIndex: [:v :i | | b l tt p |
		p := (pos x + ((i - 1) * cs * 1.9))@pos y. tt := t + ((i - 1) * gp).
		b := self box: cs h: cs * 0.8 at: p stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.2 g: 0.17 b: 0.08). tl add: b. self fade: b tl: tl from: tt to: nil.
		l := self label: v printString size: cs * 0.4 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil.
		i < vs size ifTrue: [ | ar | ar := MKMob arrow: (p x + (cs / 2) + 4)@p y to: (p x + (cs * 1.9) - (cs / 2) - 6)@p y. ar stroke: (Color r: 0.8 g: 0.85 b: 0.95). ar width: 3. tl add: ar. self fade: ar tl: tl from: tt + (gp * 0.5) to: nil ]
		ifFalse: [ | nl | nl := self label: 'null' size: cs * 0.32 color: (Color r: 0.55 g: 0.6 b: 0.7) at: (p x + (cs * 1.3))@p y. tl add: nl. self fade: nl tl: tl from: tt to: nil ].
		out add: b ].
	^ out asArray
]

{ #category : 'building' }
MKDevVisuals class >> pointer: tl label: s at: p color: c [
	"pointer marker: arrow pointing up at the cell plus its name; a group, move it with MKShift"
	| g a l |
	g := MKMob new. a := MKMob arrow: p x@(p y + 56) to: p x@(p y + 6). a stroke: c. a width: 4. g add: a.
	l := self label: s size: 26 color: c at: p x@(p y + 80). g add: l. tl add: g. ^ g
]

{ #category : 'building' }
MKDevVisuals class >> rowBar: tl at: pos width: w height: h from: t0 to: t1 color: c [
	| b |
	b := self box: w h: h at: pos stroke: c fill: (c alpha: 0.15). tl add: b. self fade: b tl: tl from: t0 to: t1. ^ b
]

{ #category : 'building' }
MKDevVisuals class >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	"sequence / request-response diagram: actor boxes, lifelines, arrows with labels, a packet dot travels each arrow. messages {from. to. label}. Returns the end time"
	| n xs now |
	n := as size. xs := (1 to: n) collect: [:i | pos x + ((i - 0.5) * w / n) ].
	as doWithIndex: [:a :i | | b l ll |
		b := self box: 220 h: 60 at: (xs at: i)@pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. self fade: b tl: tl from: t to: nil.
		l := self label: a size: 28 color: Color white at: (xs at: i)@pos y. tl add: l. self fade: l tl: tl from: t to: nil.
		ll := MKMob line: (xs at: i)@(pos y + 34) to: (xs at: i)@(pos y + h). ll stroke: (Color r: 0.4 g: 0.45 b: 0.58). ll width: 2. tl add: ll. self fade: ll tl: tl from: t to: nil ].
	now := t + 0.6.
	ms doWithIndex: [:m :k | | y x1 x2 ar lb pk |
		y := pos y + 100 + ((k - 1) * ((h - 120) / (ms size max: 1))). x1 := xs at: m first. x2 := xs at: (m at: 2).
		ar := MKMob arrow: x1@y to: x2@y. ar stroke: ((m at: 2) > m first ifTrue: [ Color r: 0.4 g: 0.85 b: 1 ] ifFalse: [ Color r: 0.5 g: 0.9 b: 0.6 ]). ar width: 4. tl add: ar. self fade: ar tl: tl from: now to: nil.
		lb := self label: (m at: 3) size: 26 color: Color white at: ((x1 + x2) / 2)@(y - 24). tl add: lb. self fade: lb tl: tl from: now to: nil.
		pk := MKMob dot: 10. pk at: x1@y. pk fill: Color white. pk stroke: Color white. tl add: pk. self fade: pk tl: tl from: now to: now + gp.
		tl play: ((MKFollowPath on: pk) path: { x1@y. x2@y } closed: false; dur: gp; rate: #smooth:; yourself) at: now.
		now := now + gp ].
	^ now
]

{ #category : 'building' }
MKDevVisuals class >> stack: tl frames: names at: pos width: w size: px push: pushTimes pop: popTimes [
	"call stack drawn bottom up; push/pop times per frame (pop nil = stays)"
	names doWithIndex: [:nm :i | | b l y |
		y := pos y - ((i - 1) * px * 2.3).
		b := self box: w h: px * 1.6 at: pos x@y stroke: (Color r: 0.45 g: 0.65 b: 1) fill: (Color r: 0.1 g: 0.16 b: 0.3). tl add: b.
		l := self label: nm size: px color: Color white at: pos x@y. tl add: l.
		self fade: b tl: tl from: (pushTimes at: i) to: (popTimes at: i). self fade: l tl: tl from: (pushTimes at: i) to: (popTimes at: i) ]
]

{ #category : 'building' }
MKDevVisuals class >> terminal: tl lines: ls at: pos size: px start: t cps: cps gap: gp [
	"terminal window; lines starting with '$ ' are typed word by word at cps chars/s, the others (output) appear one by one. pos = top-left. Returns the end time."
	| cw w h bx now |
	cw := px * 0.602. w := ((ls inject: 0 into: [:a :l | a max: l size ]) * cw) + 90. h := (ls size * px * 1.5) + 100.
	bx := self box: w h: h at: (pos x + (w / 2))@(pos y + (h / 2)) stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.03 g: 0.04 b: 0.07). tl add: bx. self fade: bx tl: tl from: t to: nil.
	{ Color r: 1 g: 0.38 b: 0.35. Color r: 1 g: 0.78 b: 0.2. Color r: 0.3 g: 0.8 b: 0.5 } doWithIndex: [:cc :i | | d | d := MKMob dot: 8. d at: (pos x + 22 + (i * 24))@(pos y + 24). d fill: cc. d stroke: cc. tl add: d. self fade: d tl: tl from: t to: nil ].
	now := t + 0.4.
	ls doWithIndex: [:ln :i | | y |
		y := pos y + 62 + ((i - 1) * px * 1.5).
		(ln beginsWith: '$ ')
			ifTrue: [ | pm col |
				pm := self mono: '$' size: px color: (Color r: 0.4 g: 0.9 b: 0.55) at: (pos x + 30)@y. tl add: pm. self fade: pm tl: tl from: now to: nil.
				col := 2.
				(ln allButFirst: 2) substrings do: [:wd | | m |
					m := self mono: wd size: px color: Color white at: (pos x + 30 + (col * cw))@y. tl add: m. self fade: m tl: tl from: now to: nil.
					now := now + ((wd size + 1) / cps). col := col + wd size + 1 ].
				now := now + 0.3 ]
			ifFalse: [ | m c |
				c := (ln beginsWith: 'FAIL') ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ (ln beginsWith: 'PASS') ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ Color r: 0.72 g: 0.76 b: 0.85 ] ].
				m := self mono: ln size: px color: c at: (pos x + 30)@y. tl add: m. self fade: m tl: tl from: now to: nil. now := now + gp ] ].
	^ now
]

{ #category : 'building' }
MKDevVisuals class >> tree: tl children: ch root: r at: pos dx: dx dy: dy start: t gap: gp [
	"draw a tree with treeLayout:; returns node -> screen point"
	| lay pts order |
	lay := self treeLayout: ch root: r. pts := Dictionary new.
	lay keysAndValuesDo: [:k :v | pts at: k put: (pos x + (v x * dx))@(pos y + (v y * dy)) ].
	order := OrderedCollection new. order add: r.
	1 to: 100 do: [:k | k <= order size ifTrue: [ order addAll: (ch at: (order at: k) ifAbsent: [ #() ]) ] ].
	order doWithIndex: [:v :i | | tt p c l |
		tt := t + ((i - 1) * gp). p := pts at: v.
		(ch at: v ifAbsent: [ #() ]) do: [:c2 | | ln | ln := MKMob line: p to: (pts at: c2). ln stroke: (Color r: 0.5 g: 0.55 b: 0.7). ln width: 3. tl add: ln. self fade: ln tl: tl from: tt + gp to: nil ].
		c := MKMob circle: 30. c at: p. c stroke: (Color r: 0.95 g: 0.78 b: 0.3). c fill: (Color r: 0.2 g: 0.17 b: 0.08). c width: 3. tl add: c. self fade: c tl: tl from: tt to: nil.
		l := self label: v printString size: 28 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil ].
	^ pts
]

{ #category : 'building' }
MKDevVisuals class >> treeLayout: children root: r [
	^ (MKTreeLayout children: children root: r) compute
]
