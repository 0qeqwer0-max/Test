"
UI-style widgets: grid and flex positions, cards, counters, progress bars, donut charts and line trackers.
"
Class {
	#name : 'MKWidgets',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKWidgets class >> card: tl title: ti body: bd at: p size: sz start: t [
	"card: rounded box, gold title, grey body line. sz = {w. h}"
	| b l1 l2 |
	b := MKDevVisuals box: sz first h: (sz at: 2) at: p stroke: (Color r: 0.35 g: 0.45 b: 0.7) fill: (Color r: 0.09 g: 0.12 b: 0.2). tl add: b. MKDevVisuals fade: b tl: tl from: t to: nil.
	l1 := MKDevVisuals label: ti size: 34 color: (Color r: 0.95 g: 0.78 b: 0.3) at: p x@(p y - 26). tl add: l1. MKDevVisuals fade: l1 tl: tl from: t to: nil.
	l2 := MKDevVisuals label: bd size: 26 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x@(p y + 30). tl add: l2. MKDevVisuals fade: l2 tl: tl from: t to: nil.
	l2 fitScale: sz first - 40. ^ b
]

{ #category : 'building' }
MKWidgets class >> counter: tl to: v at: p size: px color: c start: t dur: d suffix: sf [
	"number counting up with ease-out; every shown value is its own label with a hard cut window (about 20 steps per second)"
	| n prev |
	n := (d * 20) ceiling max: 2. prev := nil.
	1 to: n do: [:i | | k val l a b |
		k := i / n. val := (v * (1 - ((1 - k) raisedTo: 3))) rounded.
		l := MKDevVisuals label: val printString, sf size: px color: c at: p. tl add: l.
		a := t + ((i - 1) * d / n). b := i = n ifTrue: [ nil ] ifFalse: [ t + (i * d / n) ].
		self show: l tl: tl from: a to: b ].
	^ t + d
]

{ #category : 'building' }
MKWidgets class >> donut: tl values: vs labels: ls at: c outer: ro inner: ri start: t gap: gp [
	"donut chart. Angles follow d3-shape pie(): k = (2 pi - n*pad) / sum, each arc a0..a1 in data order. Slices appear one by one, percentage labels outside"
	| tot a0 pal k pad |
	pal := { Color r: 0.4 g: 0.7 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }.
	tot := vs sum. pad := 0.04. k := ((2 * Float pi) - (vs size * pad)) / tot. a0 := Float pi / -2.
	vs doWithIndex: [:v :i | | a1 pts sl mid lb col tt |
		a1 := a0 + (v * k). col := pal at: (i - 1) \\ pal size + 1. tt := t + ((i - 1) * gp).
		pts := OrderedCollection new.
		0 to: 24 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ro * a cos)@(ro * a sin)) ].
		24 to: 0 by: -1 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ri * a cos)@(ri * a sin)) ].
		sl := MKMob polygon: pts asArray. sl fill: col. sl stroke: col. sl width: 2. tl add: sl. MKDevVisuals fade: sl tl: tl from: tt to: nil.
		mid := (a0 + a1) / 2.
		lb := MKDevVisuals label: (ls at: i), ' ', (v / tot * 100) rounded printString, '%' size: 28 color: Color white at: c + (((ro + 110) * mid cos)@((ro + 50) * mid sin)). tl add: lb. MKDevVisuals fade: lb tl: tl from: tt + 0.2 to: nil.
		a0 := a1 + pad ].
	^ t + (vs size * gp) + 0.5
]

{ #category : 'building' }
MKWidgets class >> flexXs: widths in: total gap: g justify: j at: x0 [
	^ (MKFlexLayout widths: widths total: total gap: g justify: j origin: x0) compute
]

{ #category : 'building' }
MKWidgets class >> gridPoints: n cols: c0 cell: cs gap: gp at: org [
	^ (MKGridLayout count: n cols: c0 cell: cs gap: gp origin: org) compute
]

{ #category : 'building' }
MKWidgets class >> lineTracker: tl map: map fn: f x: xr color: c start: t dur: d [
	"line plot plus a tracker dot that rides the curve, with a vertical guide line that follows it (guide is drawn as segments, hard cut)"
	| pts dot n |
	pts := (0 to: 120) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 120.0). map value: x value: (f value: x) ].
	dot := MKMob dot: 14. dot at: pts first. dot fill: Color white. dot stroke: c. dot width: 3. tl add: dot. MKDevVisuals fade: dot tl: tl from: t to: nil.
	tl play: ((MKFollowPath on: dot) path: pts closed: false; dur: d; rate: #linear:; yourself) at: t.
	^ dot
]

{ #category : 'building' }
MKWidgets class >> progress: tl at: p width: w value: v start: t dur: d [
	"progress bar: track + fill that grows from the left, with a counting percentage on the right"
	| tr fl |
	tr := MKDevVisuals box: w h: 30 at: p stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.06 g: 0.08 b: 0.14). tl add: tr. MKDevVisuals fade: tr tl: tl from: t to: nil.
	fl := MKMob roundRect: w * v h: 20 r: 10. fl at: (p x - (w / 2) + (w * v / 2))@p y. fl stroke: (Color r: 0.4 g: 0.85 b: 0.6). fl fill: (Color r: 0.4 g: 0.85 b: 0.6). fl width: 1. tl add: fl.
	tl play: ((MKGrow on: fl) from: (p x - (w / 2))@p y; dur: d; yourself) at: t.
	^ self counter: tl to: (v * 100) at: (p x + (w / 2) + 70)@p y size: 34 color: Color white start: t dur: d suffix: '%'
]
