"
Charts and graphs: nice ticks (d3 style), axes, function plot, brace, number badge, underline, bar chart, bullets, force layout and network.
"
Class {
	#name : 'MKCharts',
	#superclass : 'MKToolkit',
	#category : 'MK-Tech',
	#package : 'MK-Tech'
}

{ #category : 'building' }
MKCharts class >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t [
	^ self axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: true
]

{ #category : 'building' }
MKCharts class >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: sx [
	"axes with d3-style nice ticks and tick labels. org = bottom-left corner, sz = {w. h}, xr / yr = {min. max}. Returns a block [:x :y | screen point]"
	| w h map ax ay now |
	w := sz first. h := sz at: 2.
	map := [:x :y | (org x + (((x - xr first) / (xr last - xr first)) * w))@(org y - (((y - yr first) / (yr last - yr first)) * h)) ].
	ax := MKMob arrow: org to: (org x + w + 30)@org y. ax stroke: (Color r: 0.7 g: 0.75 b: 0.9). ax width: 3. tl add: ax. MKDevVisuals fade: ax tl: tl from: t to: nil.
	ay := MKMob arrow: org to: org x@(org y - h - 30). ay stroke: (Color r: 0.7 g: 0.75 b: 0.9). ay width: 3. tl add: ay. MKDevVisuals fade: ay tl: tl from: t to: nil.
	(sx ifTrue: [ self niceTicks: xr first to: xr last count: cnt ] ifFalse: [ #() ]) do: [:v | | p tk lb |
		p := map value: v value: yr first.
		tk := MKMob line: p to: p x@(p y + 10). tk stroke: (Color r: 0.7 g: 0.75 b: 0.9). tk width: 2. tl add: tk. MKDevVisuals fade: tk tl: tl from: t to: nil.
		lb := MKDevVisuals label: (self numStr: v) size: 24 color: (Color r: 0.65 g: 0.7 b: 0.82) at: p x@(p y + 36). tl add: lb. MKDevVisuals fade: lb tl: tl from: t to: nil ].
	(self niceTicks: yr first to: yr last count: cnt) do: [:v | | p tk lb gl |
		p := map value: xr first value: v.
		gl := MKMob line: p to: (p x + w)@p y. gl stroke: (Color r: 0.2 g: 0.24 b: 0.34). gl width: 1. tl add: gl. MKDevVisuals fade: gl tl: tl from: t to: nil.
		tk := MKMob line: p to: (p x - 10)@p y. tk stroke: (Color r: 0.7 g: 0.75 b: 0.9). tk width: 2. tl add: tk. MKDevVisuals fade: tk tl: tl from: t to: nil.
		lb := MKDevVisuals label: (self numStr: v) size: 24 color: (Color r: 0.65 g: 0.7 b: 0.82) at: (p x - 16 - ((self numStr: v) size * 7))@p y. tl add: lb. MKDevVisuals fade: lb tl: tl from: t to: nil ].
	^ map
]

{ #category : 'building' }
MKCharts class >> badge: tl number: k at: p color: c start: t [
	"numbered circle badge (1, 2, 3 ...) for step markers"
	| d l |
	d := MKMob circle: 24. d at: p. d stroke: c. d fill: (c alpha: 0.25). d width: 3. tl add: d. MKDevVisuals fade: d tl: tl from: t to: nil.
	l := MKDevVisuals label: k printString size: 28 color: Color white at: p. tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil. ^ d
]

{ #category : 'building' }
MKCharts class >> barChart: tl values: vs labels: ls at: org size: sz start: t [
	"bar chart with d3 nice y ticks, bars grow from the baseline one after another, value labels on top"
	| mx ticks yr map bw |
	mx := vs max. ticks := self niceTicks: 0 to: mx count: 5. yr := { 0. (ticks last max: mx) }.
	map := self axes: tl x: { 0. vs size } y: yr at: org size: sz count: 5 start: t showX: false.
	bw := sz first / vs size.
	vs doWithIndex: [:v :i | | b top lb tt |
		tt := t + 0.5 + ((i - 1) * 0.3). top := map value: i - 0.5 value: v.
		b := MKMob rect: bw * 0.62 h: org y - top y. b at: top x@((org y + top y) / 2). b stroke: (Color r: 0.45 g: 0.65 b: 1). b fill: (Color r: 0.4 g: 0.6 b: 0.95 alpha: 0.9). b width: 2. tl add: b.
		tl play: ((MKGrow on: b) from: top x@org y; dur: 0.5; yourself) at: tt.
		lb := MKDevVisuals label: (self numStr: v) size: 26 color: Color white at: top x@(top y - 28). tl add: lb. MKDevVisuals fade: lb tl: tl from: tt + 0.4 to: nil.
		lb := MKDevVisuals label: (ls at: i) size: 26 color: (Color r: 0.95 g: 0.78 b: 0.3) at: top x@(org y + 70). tl add: lb. MKDevVisuals fade: lb tl: tl from: t to: nil ].
	^ t + 0.8 + (vs size * 0.3)
]

{ #category : 'building' }
MKCharts class >> brace: tl from: p to: q depth: dp side: sd color: c label: s size: px start: t [
	"curly brace between p and q (Manim Brace idea: hooked ends, a straight run, and a tip in the middle; sd = +1 draws it on the left side of p->q, -1 right). Label sits beyond the tip."
	| u n len a pts tip lb m quad |
	len := (q - p) r. u := (q - p) / len. n := (u y negated)@(u x) * sd. a := (dp min: len / 4).
	quad := [:p0 :p1 :p2 | (0 to: 8) collect: [:k | | s2 v | s2 := k / 8.0. v := 1 - s2. (p0 * (v * v)) + (p1 * (2 * s2 * v)) + (p2 * (s2 * s2)) ] ].
	pts := OrderedCollection new.
	pts addAll: (quad value: p value: p + (n * (dp * 0.5)) value: p + (u * a) + (n * (dp * 0.5))).
	pts addAll: (quad value: p + (u * (len / 2 - a)) + (n * (dp * 0.5)) value: p + (u * (len / 2)) + (n * (dp * 0.5)) value: p + (u * (len / 2)) + (n * dp)).
	pts addAll: ((quad value: p + (u * (len / 2)) + (n * dp) value: p + (u * (len / 2)) + (n * (dp * 0.5)) value: p + (u * (len / 2 + a)) + (n * (dp * 0.5))) ).
	pts addAll: (quad value: p + (u * (len - a)) + (n * (dp * 0.5)) value: q + (n * (dp * 0.5)) value: q).
	m := MKMob polyline: pts asArray. m stroke: c. m width: 5. tl add: m. tl play: ((MKCreate on: m) dur: 0.7; yourself) at: t.
	tip := p + (u * (len / 2)) + (n * dp).
	lb := MKDevVisuals label: s size: px color: c at: tip. lb fitAt: tip + (n * (((n x abs > 0.7) ifTrue: [ (lb textWidth / 2) + 34 ] ifFalse: [ px * 1.4 ]))) + (0@0). tl add: lb. MKDevVisuals fade: lb tl: tl from: t + 0.5 to: nil. ^ m
]

{ #category : 'building' }
MKCharts class >> bullets: tl items: its at: pos width: w size: px start: t gap: gp [
	"bullet list reveal (slide style). Latin left aligned, Arabic right aligned in the same width. Returns end time"
	its doWithIndex: [:s :i | | m d tt y ar |
		tt := t + ((i - 1) * gp). y := pos y + ((i - 1) * px * 1.9). ar := s anySatisfy: [:ch | ch asInteger > 1535 ].
		m := ar ifTrue: [ MKMob arText: s size: px ] ifFalse: [ MKMob text: s size: px ]. m stroke: Color white.
		m fitAt: (ar ifTrue: [ (pos x + w - 40 - (m textWidth / 2))@y ] ifFalse: [ (pos x + 40 + (m textWidth / 2))@y ]). tl add: m. MKDevVisuals fade: m tl: tl from: tt to: nil.
		d := MKMob dot: px * 0.28. d at: (ar ifTrue: [ pos x + w ] ifFalse: [ pos x ])@y. d fill: (Color r: 0.95 g: 0.78 b: 0.3). d stroke: (Color r: 0.95 g: 0.78 b: 0.3). tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil ].
	^ t + (its size * gp) + 0.5
]

{ #category : 'building' }
MKCharts class >> forceLayout: n edges: es radius: r [
	^ self forceLayout: n edges: es radius: r every: 20
]

{ #category : 'building' }
MKCharts class >> forceLayout: n edges: es radius: r every: ev [
	^ (MKForceLayout nodes: n edges: es radius: r every: ev) compute
]

{ #category : 'building' }
MKCharts class >> network: tl labels: ls edges: es at: c radius: r start: t gap: gp [
	"network graph laid out by forceLayout:. Nodes slide through the simulation snapshots (gp seconds each), edges fade in once settled. Returns the end time"
	| snaps nodes now |
	snaps := self forceLayout: ls size edges: es radius: r every: 4. nodes := OrderedCollection new.
	ls doWithIndex: [:s :i | | d l g |
		d := MKMob circle: 34. d stroke: (Color r: 0.4 g: 0.8 b: 1). d fill: (Color r: 0.1 g: 0.2 b: 0.35). d width: 3. d at: c + ((snaps first) at: i). tl add: d. MKDevVisuals fade: d tl: tl from: t to: nil.
		l := MKDevVisuals label: s size: 26 color: Color white at: c + ((snaps first) at: i). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil. nodes add: { d. l } ].
	now := t + 0.6.
	2 to: snaps size do: [:k | nodes doWithIndex: [:nd :i | | dl |
		dl := ((snaps at: k) at: i) - ((snaps at: k - 1) at: i).
		nd do: [:m | tl play: ((MKShift on: m) by: dl; dur: gp; rate: #smooth:; yourself) at: now ] ]. now := now + gp ].
	"edges follow the nodes: one straight segment per snapshot, visible only while that snapshot holds (hard cut)"
	es do: [:e | 2 to: snaps size + 1 do: [:k | | sn a b ln t0 t1 u ks |
		sn := snaps at: (k min: snaps size). a := c + (sn at: e first). b := c + (sn at: (e at: 2)). u := (b - a) / ((b - a) r max: 0.01).
		ln := MKMob line: a + (u * 34) to: b - (u * 34). ln stroke: (Color r: 0.6 g: 0.7 b: 0.9). ln width: 3. tl add: ln.
		t0 := t + 0.6 + ((k - 2) * gp). t1 := k > snaps size ifTrue: [ t0 + 100 ] ifFalse: [ t0 + gp ].
		MKWidgets show: ln tl: tl from: (k = 2 ifTrue: [ t ] ifFalse: [ t0 ]) to: (k > snaps size ifTrue: [ nil ] ifFalse: [ t1 ]) ] ].
	^ now + 1
]

{ #category : 'building' }
MKCharts class >> niceTicks: a to: b count: n [
	"d3-array ticks() / tickSpec(): step = (stop-start)/count, power = floor(log10 step), error = step/10^power, factor = 10 if error >= sqrt(50), 5 if >= sqrt(10), 2 if >= sqrt(2) else 1; ticks are multiples of power*factor inside [a,b]"
	| step power err factor inc i1 i2 out |
	step := (b - a) / (n max: 1). power := step ln / 10 ln. power := power floor. err := step / (10 raisedTo: power).
	factor := err >= 50 sqrt ifTrue: [ 10 ] ifFalse: [ err >= 10 sqrt ifTrue: [ 5 ] ifFalse: [ err >= 2 sqrt ifTrue: [ 2 ] ifFalse: [ 1 ] ] ].
	inc := (10 raisedTo: power) * factor.
	i1 := (a / inc) rounded. i2 := (b / inc) rounded. (i1 * inc) < a ifTrue: [ i1 := i1 + 1 ]. (i2 * inc) > b ifTrue: [ i2 := i2 - 1 ].
	out := OrderedCollection new. i1 to: i2 do: [:i | out add: ((i * inc) roundTo: (inc / 100) ) ]. ^ out asArray
]

{ #category : 'building' }
MKCharts class >> numStr: v [
	^ v isInteger ifTrue: [ v printString ] ifFalse: [ (v isFloat and: [ (v - v rounded) abs < 0.0001 ]) ifTrue: [ v rounded printString ] ifFalse: [ (v roundTo: 0.01) printString ] ]
]

{ #category : 'building' }
MKCharts class >> plot: tl map: map fn: f x: xr color: c start: t dur: d [
	"function graph drawn on with MKCreate (Manim Create); 160 samples. Returns the mob"
	| pts m |
	pts := (0 to: 160) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 160.0). map value: x value: (f value: x) ].
	m := MKMob polyline: pts. m stroke: c. m width: 5. tl add: m.
	tl play: ((MKCreate on: m) dur: d; yourself) at: t. ^ m
]

{ #category : 'building' }
MKCharts class >> underline: tl from: p to: q color: c start: t [
	"hand-drawn style underline that draws on (wavy)"
	| pts m |
	pts := (0 to: 40) collect: [:i | | s | s := i / 40.0. (p + ((q - p) * s)) + (0@(5 * (s * 14) sin)) ].
	m := MKMob polyline: pts. m stroke: c. m width: 4. tl add: m. tl play: ((MKCreate on: m) dur: 0.6; yourself) at: t. ^ m
]
