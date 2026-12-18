"
Array state track for code lessons: one cell per value, a highlighted compared pair with a comparison chip, animated swaps, a shrinking end marker for the active range with a bound badge, and a green overlay on the sorted tail. Driven from a timeline by a code tour; every time is timeline seconds.

	(MKArrayTrack on: tl values: #(100 80 10 30) size: 26 at: 960 @ 820)
		showAt: 1.0;
		limit: 3 at: 1.2 dur: 0.4;
		compare: 0 with: 1 from: 1.4 to: 2.4;
		swap: 0 with: 1 at: 1.6 dur: 0.6;
		freeze: 3 at: 4.0;
		finish
"
Class {
	#name : 'MKArrayTrack',
	#superclass : 'Object',
	#instVars : [
		'tl',
		'values',
		'px',
		'org',
		'cellW',
		'cellH',
		'gap',
		'cells',
		'labels',
		'idxs',
		'rings',
		'greens',
		'markerMobs',
		'lpos',
		'frozen',
		'keys',
		'pkeys',
		'skeys'
	],
	#category : 'MK-Toolkit-Code',
	#package : 'MK-Toolkit-Code'
}

{ #category : 'instance creation' }
MKArrayTrack class >> on: t values: v size: p at: o [
	^ self new setTl: t values: v size: p at: o
]

{ #category : 'initialization' }
MKArrayTrack >> setTl: t values: v size: p at: o [
	tl := t. values := v asOrderedCollection. px := p. org := o.
	cellW := p * 3.2. cellH := p * 1.9. gap := p * 0.42.
	cells := OrderedCollection new. labels := OrderedCollection new. idxs := OrderedCollection new.
	rings := OrderedCollection new. greens := OrderedCollection new. markerMobs := OrderedCollection new.
	frozen := Set new. lpos := Dictionary new.
	keys := Dictionary new. pkeys := Dictionary new. skeys := Dictionary new.
	self build
]

{ #category : 'colours' }
MKArrayTrack >> cellFill [
	^ Color r: 0.08 g: 0.11 b: 0.2
]

{ #category : 'colours' }
MKArrayTrack >> cellStroke [
	^ Color r: 0.32 g: 0.38 b: 0.52
]

{ #category : 'colours' }
MKArrayTrack >> cyan [
	^ Color r: 0.4 g: 0.85 b: 1
]

{ #category : 'colours' }
MKArrayTrack >> gold [
	^ Color r: 0.95 g: 0.78 b: 0.3
]

{ #category : 'colours' }
MKArrayTrack >> green [
	^ Color r: 0.3 g: 0.85 b: 0.55
]

{ #category : 'colours' }
MKArrayTrack >> red [
	^ Color r: 1 g: 0.42 b: 0.4
]

{ #category : 'geometry' }
MKArrayTrack >> cellX: i [
	"centre x of the 0-based cell i"
	^ org x + ((i - ((values size - 1) / 2)) * (cellW + gap))
]

{ #category : 'geometry' }
MKArrayTrack >> markerXFor: n [
	"x of the end marker when the active range is the first n cells"
	^ (self cellX: n - 1) + (cellW / 2) + (gap / 2)
]

{ #category : 'geometry' }
MKArrayTrack >> valueY [
	^ org y + (px * 0.06)
]

{ #category : 'building' }
MKArrayTrack >> build [
	| c l |
	values doWithIndex: [:v :i | | x |
		x := self cellX: i - 1.
		c := MKMob roundRect: cellW h: cellH r: (px * 0.26).
		c at: x @ (org y). c stroke: self cellStroke. c fill: self cellFill. c width: 2.
		tl add: c. cells add: c. self hide: c.
		labels add: (self valueLabel: v at: x).
		l := MKMob text: (i - 1) printString size: (px * 0.7).
		l mono. l stroke: (Color r: 0.45 g: 0.5 b: 0.62). l width: 0.
		l at: x @ (org y + (cellH / 2) + (px * 1.0)).
		tl add: l. idxs add: l. self hide: l.
		c := MKMob roundRect: cellW + (px * 0.3) h: cellH + (px * 0.3) r: (px * 0.3).
		c at: x @ (org y). c stroke: self cyan. c width: 4.
		tl add: c. rings add: c. self hide: c.
		c := MKMob roundRect: cellW h: cellH r: (px * 0.26).
		c at: x @ (org y). c stroke: self green. c width: 4.
		tl add: c. greens add: c. self hide: c ].
	self buildMarker
]

{ #category : 'building' }
MKArrayTrack >> buildMarker [
	"vertical end marker with a dot on top: the moving end of the active range"
	| line dot |
	line := MKMob polyline: { 0 @ (cellH / -2 - (px * 0.55)). 0 @ (cellH / 2 + (px * 0.55)) }.
	line stroke: self gold. line width: 5.
	line at: (self markerXFor: values size) @ (org y).
	lpos at: line put: (self markerXFor: values size) @ (org y).
	tl add: line. markerMobs add: line. self hide: line.
	dot := MKMob dot: (px * 0.2). dot fill: self gold. dot stroke: self gold. dot width: 0.
	dot at: (self markerXFor: values size) @ (org y - (cellH / 2) - (px * 0.55)).
	lpos at: dot put: (self markerXFor: values size) @ (org y - (cellH / 2) - (px * 0.55)).
	tl add: dot. markerMobs add: dot. self hide: dot
]

{ #category : 'building' }
MKArrayTrack >> valueLabel: v at: x [
	| l |
	l := MKMob text: v printString size: (px * 1.25).
	l mono. l stroke: Color white. l width: 0.
	l at: x @ (self valueY).
	lpos at: l put: x @ (self valueY).
	tl add: l. self hide: l. ^ l
]

{ #category : 'building' }
MKArrayTrack >> text: s size: sz color: c [
	| m |
	m := (s anySatisfy: [:ch | ch asInteger > 1535 ]) ifTrue: [ MKMob arText: s size: sz ] ifFalse: [ MKMob text: s size: sz ].
	m stroke: c. ^ m
]

{ #category : 'building' }
MKArrayTrack >> chip: s color: c at: p from: t0 to: t1 [
	"a small rounded chip with its text under it, centred on p"
	| t b |
	t := self text: s size: (px * 0.8) color: c.
	b := MKMob roundRect: (t textWidth + (px * 1.1)) h: (px * 1.25) r: (px * 0.22).
	b stroke: c. b fill: (Color r: 0.06 g: 0.08 b: 0.14). b width: 2.
	b at: p.
	tl add: b.
	t fitAt: p.
	tl add: t.
	{ b. t } do: [:m | self key: m at: t0 v: 0. self key: m at: (t0 + 0.12) v: 1.
		self key: m at: (t1 - 0.1) v: 1. self key: m at: t1 v: 0 ]
]

{ #category : 'building' }
MKArrayTrack >> badge: s at: n from: t0 to: t1 [
	"the bound badge under the end marker: what the inner limit is right now"
	| t b p |
	p := (self markerXFor: n) @ (org y + (cellH / 2) + (px * 2.1)).
	t := self text: s size: (px * 0.8) color: (Color r: 0.99 g: 0.92 b: 0.66).
	b := MKMob roundRect: (t textWidth + (px * 1.2)) h: (px * 1.3) r: (px * 0.24).
	b stroke: self gold. b fill: (Color r: 0.16 g: 0.13 b: 0.05). b width: 2.
	b at: p.
	tl add: b. t fitAt: p. tl add: t.
	{ b. t } do: [:m | self key: m at: 0 v: 0. self key: m at: t0 v: 0. self key: m at: (t0 + 0.2) v: 1.
		self key: m at: (t1 - 0.15) v: 1. self key: m at: t1 v: 0 ]
]

{ #category : 'keyframes' }
MKArrayTrack >> posOf: m [
	"where this mobject sits now: its build position until a move is queued"
	^ lpos at: m ifAbsent: [ m pos ]
]

{ #category : 'keyframes' }
MKArrayTrack >> hide: m [
	self key: m at: 0 v: 0
]

{ #category : 'keyframes' }
MKArrayTrack >> key: m at: t v: v [
	"MKKeys keys are {time. {values}}: opacity and scale take one value, position takes x and y"
	(keys at: m ifAbsentPut: [ OrderedCollection new ]) add: { t. { v } }
]

{ #category : 'keyframes' }
MKArrayTrack >> current: m [
	"the opacity this mobject is heading to at the last key set"
	^ ((keys at: m ifAbsent: [ ^ 1 ]) last last) at: 1
]

{ #category : 'operations' }
MKArrayTrack >> showAt: t [
	(cells, labels, idxs) do: [:m | self key: m at: t v: 0. self key: m at: (t + 0.45) v: 1 ]
]

{ #category : 'operations' }
MKArrayTrack >> setValues: vs at: t [
	"new state without animation: every cell gets a fresh label"
	values := vs asOrderedCollection.
	labels do: [:l | self key: l at: t v: 0 ].
	labels := OrderedCollection new.
	values doWithIndex: [:v :i | | l |
		l := self valueLabel: v at: (self cellX: i - 1).
		self key: l at: t v: 1. labels add: l ]
]

{ #category : 'operations' }
MKArrayTrack >> compare: i with: j from: t0 to: t1 [
	"ring the compared pair and show the comparison above it"
	| a b txt |
	a := i + 1. b := j + 1.
	{ a. b } do: [:k | self ring: (rings at: k) from: t0 to: t1 ].
	txt := (values at: a) printString, ' ', ((values at: a) > (values at: b) ifTrue: [ '>' ] ifFalse: [ '<' ]), ' ', (values at: b) printString.
	self chip: txt color: ((values at: a) > (values at: b) ifTrue: [ self red ] ifFalse: [ self green ])
		at: (((self cellX: i) + (self cellX: j)) / 2) @ (org y - (cellH / 2) - (px * 1.6))
		from: t0 to: t1
]

{ #category : 'operations' }
MKArrayTrack >> ring: m from: t0 to: t1 [
	| sk |
	self key: m at: t0 v: 0. self key: m at: (t0 + 0.12) v: 1.
	self key: m at: (t1 - 0.1) v: 1. self key: m at: t1 v: 0.
	sk := skeys at: m ifAbsentPut: [ OrderedCollection new ].
	sk add: { t0. { 1.0 } }. sk add: { t0 + 0.2. { 1.06 } }. sk add: { t1 - 0.15. { 1.06 } }. sk add: { t1. { 1.0 } }
]

{ #category : 'operations' }
MKArrayTrack >> swap: i with: j at: t0 dur: d [
	"exchange two values: both labels travel an arc to the other cell"
	| a b mid |
	a := i + 1. b := j + 1.
	mid := ((self cellX: i) + (self cellX: j)) / 2.
	self move: (labels at: a) via: { mid @ (org y - (cellH * 0.85)). (self cellX: j) @ (self valueY) } from: t0 dur: d.
	self move: (labels at: b) via: { mid @ (org y + (cellH * 0.85)). (self cellX: i) @ (self valueY) } from: t0 dur: d.
	labels swap: a with: b.
	values swap: a with: b
]

{ #category : 'operations' }
MKArrayTrack >> move: m via: pts from: t0 dur: d [
	| ks |
	ks := pkeys at: m ifAbsentPut: [ OrderedCollection new ].
	ks add: { t0. { (self posOf: m) x. (self posOf: m) y } }.
	pts doWithIndex: [:p :i | ks add: { t0 + ((d * i) / pts size). { p x. p y } } ].
	lpos at: m put: pts last
]

{ #category : 'operations' }
MKArrayTrack >> limit: n at: t0 dur: d [
	"the active range becomes the first n cells: the end marker slides, the cells past it dim"
	| tx |
	n <= 0 ifTrue: [ ^ self ].
	tx := self markerXFor: n.
	markerMobs do: [:m |
		self key: m at: t0 v: 1.
		(pkeys at: m ifAbsentPut: [ OrderedCollection new ]) add: { t0. { (self posOf: m) x. (self posOf: m) y } }.
		(pkeys at: m) add: { t0 + d. { tx. (self posOf: m) y } }.
		lpos at: m put: tx @ ((self posOf: m) y) ].
	cells doWithIndex: [:c :i |
		| v |
		v := (frozen includes: i - 1) ifTrue: [ 1 ] ifFalse: [ i <= n ifTrue: [ 1 ] ifFalse: [ 0.28 ] ].
		self key: c at: t0 v: (self current: c). self key: c at: (t0 + d) v: v.
		self key: (labels at: i) at: t0 v: (self current: (labels at: i)).
		self key: (labels at: i) at: (t0 + d) v: v ]
]

{ #category : 'operations' }
MKArrayTrack >> freeze: i at: t [
	"cell i is in its final place: green overlay, no more dimming"
	| k |
	k := i + 1.
	frozen add: i.
	self key: (greens at: k) at: t v: 0.
	self key: (greens at: k) at: (t + 0.35) v: 1.
	self key: (cells at: k) at: t v: (self current: (cells at: k)).
	self key: (cells at: k) at: (t + 0.35) v: 1.
	self key: (labels at: k) at: t v: (self current: (labels at: k)).
	self key: (labels at: k) at: (t + 0.35) v: 1
]

{ #category : 'operations' }
MKArrayTrack >> finish [
	"turn the collected keyframes into animations (one MKKeys per mobject and property)"
	keys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #opacity. tl play: k at: 0 ].
	pkeys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #position. tl play: k at: 0 ].
	skeys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #scale. tl play: k at: 0 ]
]

{ #category : 'accessing' }
MKArrayTrack >> values [
	^ values
]
