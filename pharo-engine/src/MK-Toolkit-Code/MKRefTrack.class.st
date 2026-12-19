"
Reference and copy memory track for code lessons: one box per memory location, each variable name a tag with an arrow into its box. Two names can point at the same box (a reference: the parameter is an alias of the caller's variable), or at two boxes (a copy). A value change happens inside the box, so a shared box changes under both names while a copy changes only under its own name.

	(MKRefTrack on: tl names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760)
		showAt: 1.0;
		tag: 'a' at: 1.2;
		tag: 'x' at: 3.4;
		setValue: 10 box: 1 at: 5.2;
		note: 'نفس الصندوق' at: 3.6;
		finish

names and boxes are parallel lists: names at: i is the tag drawn on row i, boxes at: i is the box (1-based) it points at. values has one entry per box.
"
Class {
	#name : 'MKRefTrack',
	#superclass : 'Object',
	#instVars : [
		'tl',
		'px',
		'org',
		'names',
		'boxOf',
		'values',
		'rowH',
		'boxW',
		'boxH',
		'boxes',
		'valueLabels',
		'tags',
		'rings',
		'notes',
		'keys',
		'skeys',
		'pkeys',
		'lpos'
	],
	#category : 'MK-Toolkit-Code',
	#package : 'MK-Toolkit-Code'
}

{ #category : 'instance creation' }
MKRefTrack class >> on: t names: ns boxes: bs values: vs size: p at: o [
	^ self new setTl: t names: ns boxes: bs values: vs size: p at: o
]

{ #category : 'initialization' }
MKRefTrack >> setTl: t names: ns boxes: bs values: vs size: p at: o [
	names := ns asArray.
	boxOf := bs asArray.
	values := vs asOrderedCollection.
	names size = boxOf size ifFalse: [ self error: 'every name needs one box' ].
	names isEmpty ifTrue: [ self error: 'a reference track needs at least one name' ].
	tl := t. px := p. org := o.
	rowH := p * 2.6. boxW := p * 4.6. boxH := p * 1.9.
	boxes := Dictionary new. valueLabels := Dictionary new. tags := Dictionary new.
	rings := Dictionary new. notes := OrderedCollection new.
	keys := Dictionary new. skeys := Dictionary new. pkeys := Dictionary new. lpos := Dictionary new.
	self build
]

{ #category : 'colours' }
MKRefTrack >> cellFill [
	^ Color r: 0.08 g: 0.11 b: 0.2
]

{ #category : 'colours' }
MKRefTrack >> cellStroke [
	^ Color r: 0.32 g: 0.38 b: 0.52
]

{ #category : 'colours' }
MKRefTrack >> cyan [
	^ Color r: 0.4 g: 0.85 b: 1
]

{ #category : 'colours' }
MKRefTrack >> gold [
	^ Color r: 0.95 g: 0.78 b: 0.3
]

{ #category : 'colours' }
MKRefTrack >> green [
	^ Color r: 0.3 g: 0.85 b: 0.55
]

{ #category : 'geometry' }
MKRefTrack >> rowY: i [
	"centre y of the 1-based tag row i"
	^ org y + ((i - 1) * rowH)
]

{ #category : 'geometry' }
MKRefTrack >> tagX [
	"centre x of every name tag, left of the boxes"
	^ org x - (boxW / 2) - (px * 3.6)
]

{ #category : 'geometry' }
MKRefTrack >> rowsOfBox: b [
	^ (1 to: names size) select: [:i | (boxOf at: i) = b ]
]

{ #category : 'geometry' }
MKRefTrack >> firstRowOf: b [
	| rs |
	rs := self rowsOfBox: b.
	^ rs isEmpty ifTrue: [ 1 ] ifFalse: [ rs first ]
]

{ #category : 'geometry' }
MKRefTrack >> lastRowOf: b [
	| rs |
	rs := self rowsOfBox: b.
	^ rs isEmpty ifTrue: [ 1 ] ifFalse: [ rs last ]
]

{ #category : 'geometry' }
MKRefTrack >> boxHeightFor: b [
	"a box grows to cover every row whose tag points at it: a shared box is taller than a copy"
	^ ((self lastRowOf: b) - (self firstRowOf: b)) * rowH + boxH
]

{ #category : 'geometry' }
MKRefTrack >> boxCenterYFor: b [
	^ org y + (((((self firstRowOf: b) + (self lastRowOf: b)) / 2) - 1) * rowH)
]

{ #category : 'geometry' }
MKRefTrack >> noteY [
	^ (self rowY: names size) + (boxH * 0.5) + (px * 1.7)
]

{ #category : 'accessing' }
MKRefTrack >> namesOfBox: b [
	^ (self rowsOfBox: b) collect: [:i | names at: i ]
]

{ #category : 'building' }
MKRefTrack >> build [
	| maxBox |
	maxBox := boxOf inject: 0 into: [:a :b | a max: b ].
	1 to: maxBox do: [:b | | rect ring lbl |
		rect := MKMob roundRect: boxW h: (self boxHeightFor: b) r: (px * 0.3).
		rect at: org x @ (self boxCenterYFor: b).
		rect stroke: ((self rowsOfBox: b) size > 1 ifTrue: [ self cyan ] ifFalse: [ self cellStroke ]).
		rect fill: self cellFill. rect width: 3.
		tl add: rect. boxes at: b put: rect. self hide: rect.
		ring := MKMob roundRect: boxW + (px * 0.6) h: (self boxHeightFor: b) + (px * 0.6) r: (px * 0.4).
		ring at: org x @ (self boxCenterYFor: b). ring stroke: self green. ring width: 5.
		tl add: ring. rings at: b put: ring. self hide: ring.
		lbl := self valueLabel: (values at: b) box: b.
		valueLabels at: b put: lbl ].
	names doWithIndex: [:n :i | self buildTag: n row: i ]
]

{ #category : 'building' }
MKRefTrack >> buildTag: n row: i [
	| x y txt w chip arrow |
	x := self tagX. y := self rowY: i.
	txt := MKMob text: n size: (px * 1.0). txt mono. txt stroke: Color white. txt width: 0.
	w := (txt textWidth max: (px * 1.2)) + (px * 1.1).
	chip := MKMob roundRect: w h: (px * 1.5) r: (px * 0.28).
	chip at: x @ y. chip stroke: self cyan. chip fill: (Color r: 0.09 g: 0.13 b: 0.22). chip width: 2.
	tl add: chip. self hide: chip.
	txt fitAt: x @ y. tl add: txt. self hide: txt.
	arrow := MKMob arrow: ((x + (w / 2) + (px * 0.25)) @ y) to: ((org x - (boxW / 2) - (px * 0.25)) @ y).
	arrow stroke: self gold. arrow width: 4. tl add: arrow. self hide: arrow.
	tags at: n put: { chip. txt. arrow }
]

{ #category : 'building' }
MKRefTrack >> valueLabel: v box: b [
	| l |
	l := MKMob text: v printString size: (px * 1.6).
	l mono. l stroke: Color white. l width: 0.
	l at: org x @ (self boxCenterYFor: b).
	lpos at: l put: org x @ (self boxCenterYFor: b).
	tl add: l. self hide: l. ^ l
]

{ #category : 'building' }
MKRefTrack >> text: s size: sz color: c [
	| m |
	m := (s anySatisfy: [:ch | ch asInteger > 1535 ]) ifTrue: [ MKMob arText: s size: sz ] ifFalse: [ MKMob text: s size: sz ].
	m stroke: c. ^ m
]

{ #category : 'keyframes' }
MKRefTrack >> key: m at: t v: v [
	"MKKeys keys are {time. {values}}: opacity and scale take one value, position takes x and y"
	(keys at: m ifAbsentPut: [ OrderedCollection new ]) add: { t. { v } }
]

{ #category : 'keyframes' }
MKRefTrack >> hide: m [
	self key: m at: 0 v: 0
]

{ #category : 'keyframes' }
MKRefTrack >> current: m [
	"the opacity this mobject is heading to at the last key set"
	^ ((keys at: m ifAbsent: [ ^ 1 ]) last last) at: 1
]

{ #category : 'operations' }
MKRefTrack >> showAt: t [
	"the boxes and their values appear; the name tags come one by one with tag:at:"
	boxes keysAndValuesDo: [:b :m | self key: m at: t v: 0. self key: m at: (t + 0.45) v: 1 ].
	valueLabels keysAndValuesDo: [:b :m | self key: m at: t v: 0. self key: m at: (t + 0.45) v: 1 ]
]

{ #category : 'operations' }
MKRefTrack >> tag: n at: t [
	"the name n appears with its arrow into its box"
	(tags at: n ifAbsent: [ ^ self ]) do: [:m |
		self key: m at: t v: 0. self key: m at: (t + 0.4) v: 1 ]
]

{ #category : 'operations' }
MKRefTrack >> setValue: v box: b at: t [
	"the box's content changes in place: the old value leaves, the new one pops in, the box flashes"
	| old new |
	old := valueLabels at: b ifAbsent: [ nil ].
	values at: b put: v.
	new := self valueLabel: v box: b.
	old ifNotNil: [:m | self key: m at: t v: (self current: m). self key: m at: (t + 0.25) v: 0 ].
	self key: new at: 0 v: 0. self key: new at: (t + 0.15) v: 0. self key: new at: (t + 0.5) v: 1.
	(skeys at: new ifAbsentPut: [ OrderedCollection new ]) add: { t + 0.15. { 0.7 } }.
	(skeys at: new) add: { t + 0.55. { 1.0 } }.
	valueLabels at: b put: new.
	self flash: b from: t to: (t + 1.4)
]

{ #category : 'operations' }
MKRefTrack >> flash: b from: t0 to: t1 [
	"ring box b for a while: the write landed here"
	| r |
	r := rings at: b ifAbsent: [ ^ self ].
	self key: r at: t0 v: 0. self key: r at: (t0 + 0.15) v: 1.
	self key: r at: (t1 - 0.2) v: 1. self key: r at: t1 v: 0
]

{ #category : 'operations' }
MKRefTrack >> note: s at: t [
	"one line of text under the boxes, for what the picture means (same box / two boxes)"
	| m |
	m := self text: s size: (px * 0.95) color: (Color r: 0.82 g: 0.86 b: 0.95).
	m fitScale: (px * 26).
	m fitAt: org x @ (self noteY).
	tl add: m. notes add: m.
	self key: m at: t v: 0. self key: m at: (t + 0.35) v: 1
]

{ #category : 'operations' }
MKRefTrack >> finish [
	"turn the collected keyframes into animations (one MKKeys per mobject and property)"
	keys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #opacity. tl play: k at: 0 ].
	skeys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #scale. tl play: k at: 0 ].
	pkeys keysAndValuesDo: [:m :ks | | k |
		k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #position. tl play: k at: 0 ]
]

{ #category : 'accessing' }
MKRefTrack >> names [
	^ names
]

{ #category : 'accessing' }
MKRefTrack >> values [
	^ values
]

{ #category : 'accessing' }
MKRefTrack >> valueFor: b [
	^ values at: b
]

{ #category : 'accessing' }
MKRefTrack >> boxFor: n [
	"which box the tag n points at"
	^ boxOf at: (names indexOf: n)
]

{ #category : 'accessing' }
MKRefTrack >> boxMobFor: b [
	^ boxes at: b ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MKRefTrack >> tagMobsFor: n [
	^ tags at: n ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MKRefTrack >> valueMobFor: b [
	^ valueLabels at: b ifAbsent: [ nil ]
]

{ #category : 'accessing' }
MKRefTrack >> noteCount [
	^ notes size
]
