"
Code explanation builder: types code at a pace, dims other lines, adds selections, token marks, callouts, value badges, squiggles, output panels, tabs, scrolling views, an array state track (MKArrayTrack) that shows values, swaps and the shrinking loop bound, and a reference track (MKRefTrack) that shows which names point at the same memory box, all on a timeline.
"
Class {
	#name : 'MKCodeTour',
	#superclass : 'Object',
	#instVars : [
		'tl',
		'g',
		'lines',
		'px',
		'org',
		'cw',
		'lineH',
		'keys',
		'skeys',
		'nums',
		'extra',
		'vis',
		'view',
		'cursor',
		'wpm',
		'minHold',
		'speed',
		'dimV',
		'lastEnd',
		'maxLen',
		'yOff',
		'cam',
		'track',
		'ref',
		'log'
	],
	#category : 'MK-Toolkit-Code',
	#package : 'MK-Toolkit-Code'
}

{ #category : 'instance creation' }
MKCodeTour class >> on: tl lines: ls size: px at: o [
	^ self new setTl: tl lines: ls size: px at: o
]

{ #category : 'accessing' }
MKCodeTour >> allMobs [
	| r |
	r := OrderedCollection new. r addAll: g children. r addAll: nums. r addAll: extra. ^ r
]

{ #category : 'accessing' }
MKCodeTour >> cursorTo: t [
	cursor := t
]

{ #category : 'accessing' }
MKCodeTour >> cursorValue [
	^ cursor
]

{ #category : 'operations' }
MKCodeTour >> fadeGroup: m from: t0 to: t1 [
	"fade in at t0, out at t1 (0.35 s)"
	self key: m at: 0 v: 0. self key: m at: t0 v: 0. self key: m at: t0 + 0.35 v: 1. self key: m at: t1 - 0.3 v: 1. self key: m at: t1 v: 0
]

{ #category : 'operations' }
MKCodeTour >> finish [
	"turn the collected keyframes into animations; returns the total duration"
	| k |
	keys keysAndValuesDo: [:m :ks | k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #opacity. tl play: k at: 0 ].
	skeys keysAndValuesDo: [:m :ks | k := MKKeys on: m. k keys: (ks asSortedCollection: [:a :b | a first <= b first ]) asOrderedCollection kind: #scale. tl play: k at: 0 ].
	vis do: [:vv | self allMobs do: [:m | | ks | ks := OrderedCollection new. ks add: { 0. { 0 } }. ks add: { vv first. { 0 } }. ks add: { vv first + 0.4. { 1 } }. vv last notNil ifTrue: [ ks add: { vv last - 0.4. { 1 } }. ks add: { vv last. { 0 } } ]. k := MKKeys on: m. k keys: ks kind: #opacity. tl play: k at: 0 ] ].
	ref ifNotNil: [:r | r finish ].
	cam add: { cursor + 1. cam last last }.
	k := MKKeys on: tl camera. k keys: cam kind: #camera. tl play: k at: 0.
	^ cursor
]

{ #category : 'accessing' }
MKCodeTour >> group [
	^ g
]

{ #category : 'operations' }
MKCodeTour >> key: m at: t v: v [
	(keys at: m ifAbsentPut: [ OrderedCollection new ]) add: { t. { v } }
]

{ #category : 'operations' }
MKCodeTour >> label: s size: sz color: c [
	| m |
	m := (s anySatisfy: [:ch | ch asInteger > 1535 ]) ifTrue: [ MKMob arText: s size: sz ] ifFalse: [ MKMob text: s size: sz ].
	m stroke: c. ^ m
]

{ #category : 'accessing' }
MKCodeTour >> lineRight: li [
	^ org x + ((lines at: li) size * cw)
]

{ #category : 'accessing' }
MKCodeTour >> lineY: li [
	^ org y + ((li - 1) * lineH) + yOff
]

{ #category : 'operations' }
MKCodeTour >> panel: outLines from: t0 gap: gp [
	"test / output panel under the code: mono lines typed one after another (PASS green, FAIL red)"
	| top h box |
	top := org y + (lines size * lineH) + 30. h := (outLines size * px * 1.3) + 40.
	box := MKMob roundRect: (maxLen * cw) + 150 h: h r: 16. box at: (org x + (maxLen * cw / 2) - 30)@(top + (h / 2)). box stroke: (Color r: 0.3 g: 0.35 b: 0.5). box fill: (Color r: 0.03 g: 0.04 b: 0.08). box width: 2. self put: box. self fadeGroup: box from: t0 to: 100000.
	outLines doWithIndex: [:ln :i | | m c |
		c := (ln beginsWith: 'PASS') ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ (ln beginsWith: 'FAIL') ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ Color r: 0.7 g: 0.75 b: 0.85 ] ].
		m := MKMob text: ln size: px * 0.8. m mono. m stroke: c. m fitAt: (org x - 20 + (m textWidth / 2))@(top + 38 + ((i - 1) * px * 1.3)). self put: m.
		self key: m at: 0 v: 0. self key: m at: t0 + ((i - 1) * gp) v: 0. self key: m at: t0 + ((i - 1) * gp) + 0.2 v: 1 ]
]

{ #category : 'accessing' }
MKCodeTour >> put: m [
	extra add: m. tl add: m. ^ m
]

{ #category : 'initialization' }
MKCodeTour >> setTl: t lines: ls size: p at: o [
	| bg dots |
	tl := t. lines := ls asArray. px := p. org := o. cw := p * 0.602. lineH := p * 1.5. keys := Dictionary new. skeys := Dictionary new. nums := OrderedCollection new. extra := OrderedCollection new. vis := OrderedCollection new. cursor := 0. log := OrderedCollection new. wpm := 150. minHold := 1.5. speed := 1.0. dimV := 0.2. yOff := 0. cam := OrderedCollection with: { 0. { 1. 960. 540 } }.
	maxLen := (lines inject: 0 into: [:a :l | a max: l size ]).
	"window chrome (Manim Code background='window' idea) + line numbers"
	bg := MKMob roundRect: (maxLen * cw) + 150 h: (lines size * lineH) + 90 r: 22.
	bg at: (org x + (maxLen * cw / 2) - 30)@(org y + ((lines size - 1) * lineH / 2) + 20). bg stroke: (Color r: 0.3 g: 0.35 b: 0.5). bg fill: (Color r: 0.07 g: 0.09 b: 0.16). bg width: 2. tl add: bg. extra add: bg.
	{ Color r: 1 g: 0.38 b: 0.35. Color r: 1 g: 0.78 b: 0.2. Color r: 0.3 g: 0.8 b: 0.5 } doWithIndex: [:cc :i | | d | d := MKMob dot: 8. d at: ((org x - 80) + (i * 26))@(org y - 58). d fill: cc. d stroke: cc. tl add: d. extra add: d ].
	lines doWithIndex: [:l :i | | n | n := MKMob text: i printString size: p * 0.6. n fitAt: (org x - 22 - (n textWidth / 2))@(org y + ((i - 1) * lineH)). n stroke: (Color r: 0.4 g: 0.45 b: 0.55). tl add: n. nums add: n ].
	g := MKMob codeBlock: lines size: p. g at: org. tl add: g
]

{ #category : 'accessing' }
MKCodeTour >> speed: s [
	speed := s
]

{ #category : 'operations' }
MKCodeTour >> squiggle: li token: tk from: t0 to: t1 message: msg [
	"error squiggle under a token with a message chip"
	| col pts x0 w sq chip ct |
	col := ((lines at: li) findString: tk startingAt: 1) - 1. x0 := org x + (col * cw). w := tk size * cw.
	pts := ((0 to: (w / 5) ceiling) collect: [:i | (x0 + (i * 5))@((self lineY: li) + (lineH * 0.42) + (4 * (i * 1.6) sin)) ]) asArray.
	sq := MKMob polyline: pts. sq stroke: (Color r: 1 g: 0.35 b: 0.35). sq width: 3. self put: sq. self fadeGroup: sq from: t0 to: t1.
	ct := self label: msg size: px * 0.7 color: (Color r: 1 g: 0.7 b: 0.7).
	chip := MKMob roundRect: ct textWidth + (px * 0.9) h: px * 1.1 r: 10.
	chip at: (x0 + ((ct textWidth + (px * 0.9)) / 2))@((self lineY: li) + (lineH * 1.15)). chip stroke: (Color r: 1 g: 0.35 b: 0.35). chip fill: (Color r: 0.3 g: 0.08 b: 0.1). chip width: 2. self put: chip. self fadeGroup: chip from: t0 + 0.2 to: t1.
	ct fitAt: chip center. self put: ct. self fadeGroup: ct from: t0 + 0.2 to: t1
]

{ #category : 'operations' }
MKCodeTour >> arrayOps: op from: t0 to: t1 hold: h [
	"one step's array track work: set (new values), limit (shrink the bound), bound (badge text), compare [i, j], swap (with compare), freeze (sorted tail)"
	| a b |
	track isNil ifTrue: [ ^ self ].
	(op at: 'set' ifAbsent: [ nil ]) ifNotNil: [:vs | track setValues: vs at: t0 ].
	(op at: 'limit' ifAbsent: [ nil ]) ifNotNil: [:n | track limit: n at: t0 dur: 0.45 ].
	(op at: 'bound' ifAbsent: [ nil ]) ifNotNil: [:txt |
		track badge: txt at: (op at: 'limit' ifAbsent: [ track values size ]) from: t0 + 0.45
			to: (((op at: 'keep' ifAbsent: [ false ]) == true) ifTrue: [ 9999 ] ifFalse: [ t1 ]) ].
	a := op at: 'compare' ifAbsent: [ nil ].
	a ifNotNil: [
		b := (op at: 'swap' ifAbsent: [ false ]) == true.
		track compare: (a at: 1) with: (a at: 2) from: t0 + 0.1 to: (b ifTrue: [ t0 + (h * 0.55) ] ifFalse: [ t1 - 0.1 ]).
		b ifTrue: [ track swap: (a at: 1) with: (a at: 2) at: t0 + (h * 0.55) dur: ((h * 0.3) max: 0.3) ] ].
	(op at: 'freeze' ifAbsent: [ nil ]) ifNotNil: [:f |
		(f isCollection ifTrue: [ f ] ifFalse: [ { f } ]) do: [:i | track freeze: i at: t1 - (h * 0.25) ] ]
]

{ #category : 'operations' }
MKCodeTour >> refOps: op from: t0 to: t1 [
	"one step's reference track work: tag (a name appears), value + box (the box's content changes), flash (ring a box), note (what the picture means)"
	ref isNil ifTrue: [ ^ self ].
	(op at: 'tag' ifAbsent: [ nil ]) ifNotNil: [:n | ref tag: n at: t0 + 0.25 ].
	(op at: 'value' ifAbsent: [ nil ]) ifNotNil: [:v | ref setValue: v box: (op at: 'box' ifAbsent: [ 1 ]) at: t0 + 0.3 ].
	(op at: 'flash' ifAbsent: [ nil ]) ifNotNil: [:b | ref flash: b from: t0 + 0.2 to: t1 ].
	(op at: 'note' ifAbsent: [ nil ]) ifNotNil: [:s | ref note: s at: t0 + 0.3 ]
]

{ #category : 'operations' }
MKCodeTour >> step: d [
	"one explained step: lines (dim the rest), marks {line. token}, note (callout + arrow), values {line. text} badges, say (caption; sets the hold time from the narration length), zoom (factor about the selected lines)"
	| sel say hold t0 t1 first lastL bar notes boxW callout arrow cap zoom fxp |
	sel := d at: #lines ifAbsent: [ (1 to: lines size) asArray ]. say := d at: #say ifAbsent: [ '' ].
	hold := (say isEmpty ifTrue: [ minHold ] ifFalse: [ (MKPace narration: say wpm: wpm) max: minHold ]) / speed.
	hold := hold max: (d at: #hold ifAbsent: [ 0 ]).
	t0 := cursor. t1 := t0 + hold. first := sel first. lastL := sel last.
	"dim all tokens except the selected lines"
	g children do: [:tok | self key: tok at: t0 v: (keys at: tok ifAbsent: [ { { 0. { 1 } } } ]) last last first. self key: tok at: t0 + 0.4 v: ((view notNil and: [ (tok lineNo - ((first + lastL) / 2)) abs > (view / 2) ]) ifTrue: [ 0 ] ifFalse: [ (sel includes: tok lineNo) ifTrue: [ 1 ] ifFalse: [ dimV ] ]) ].
	view notNil ifTrue: [ nums doWithIndex: [:n :i | self key: n at: t0 v: (keys at: n ifAbsent: [ { { 0. { 1 } } } ]) last last first. self key: n at: t0 + 0.4 v: ((i - ((first + lastL) / 2)) abs > (view / 2) ifTrue: [ 0 ] ifFalse: [ 1 ]) ] ].
	"selection bar"
	bar := MKMob roundRect: (maxLen * cw) + 40 h: ((lastL - first + 1) * lineH) + 6 r: 8.
	bar at: (org x + (maxLen * cw / 2) - 10)@((self lineY: first) + (self lineY: lastL) / 2). bar stroke: (Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.7). bar fill: (Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.10). bar width: 2. self put: bar. self fadeGroup: bar from: t0 to: t1.
	"token marks"
	(d at: #marks ifAbsent: [ #() ]) do: [:mk | | li col m |
		li := mk first. col := ((lines at: li) findString: mk last startingAt: 1) - 1.
		m := MKMob roundRect: (mk last size * cw) + 10 h: lineH * 0.8 r: 6.
		m at: (org x + ((col + (mk last size / 2)) * cw))@(self lineY: li). m stroke: (Color r: 0.4 g: 0.85 b: 1). m fill: (Color r: 0.4 g: 0.85 b: 1 alpha: 0.18). m width: 3. self put: m. self fadeGroup: m from: t0 + 0.2 to: t1 ].
	"callout with arrow"
	(d includesKey: #note) ifTrue: [ | txt x0 |
		txt := d at: #note. callout := self label: txt size: px * 0.8 color: Color white. boxW := callout textWidth + (px * 1.2).
		x0 := org x + (maxLen * cw) + 330 + (boxW / 2).
		arrow := MKMob arrow: (org x + (maxLen * cw) + 330 - 10)@(self lineY: first) to: ((self lineRight: first) + 24)@(self lineY: first).
		arrow stroke: (Color r: 0.95 g: 0.78 b: 0.3). arrow width: 4. self put: arrow. self fadeGroup: arrow from: t0 + 0.3 to: t1.
		cap := MKMob roundRect: boxW h: px * 1.35 r: 14. cap at: x0@(self lineY: first). cap stroke: (Color r: 0.95 g: 0.78 b: 0.3). cap fill: (Color r: 0.12 g: 0.14 b: 0.22). cap width: 3. self put: cap. self fadeGroup: cap from: t0 + 0.3 to: t1.
		callout fitAt: x0@(self lineY: first). self put: callout. self fadeGroup: callout from: t0 + 0.3 to: t1 ].
	"variable value badges (pop in)"
	(d at: #values ifAbsent: [ #() ]) do: [:vv | | b bt bw vtxt |
		vtxt := self valueText: vv last.
		bt := self label: vtxt size: px * 0.7 color: (Color r: 0.6 g: 1 b: 0.7).
		bw := bt textWidth + (px * 0.9).
		b := MKMob roundRect: bw h: px * 1.1 r: 10. b at: (org x + (maxLen * cw) + 40 + (bw / 2))@((self lineY: vv first) - (lineH * 0.78)). b stroke: (Color r: 0.3 g: 0.85 b: 0.5). b fill: (Color r: 0.08 g: 0.25 b: 0.16). b width: 2. self put: b.
		bt fitAt: b center. self put: bt.
		self fadeGroup: b from: t0 + 0.5 to: t1. self fadeGroup: bt from: t0 + 0.5 to: t1.
		{ b. bt } do: [:q | | sk | sk := skeys at: q ifAbsentPut: [ OrderedCollection new ]. sk add: { 0. { 0.6 } }. sk add: { t0 + 0.5. { 0.6 } }. sk add: { t0 + 0.9. { 1.0 } } ] ].
	"array track: compare, swap, move the bound, freeze the sorted tail"
	(d at: #array ifAbsent: [ nil ]) ifNotNil: [:op | self arrayOps: op from: t0 to: t1 hold: hold ].
	"reference track: tags, aliases and value changes in memory boxes"
	(d at: #ref ifAbsent: [ nil ]) ifNotNil: [:op | self refOps: op from: t0 to: t1 ].
	"caption (narration text), fixed on screen"
	say isEmpty ifFalse: [ | c2 | c2 := self label: say size: ((px * 0.85) max: 34) color: (Color r: 0.82 g: 0.86 b: 0.95). c2 fitScale: 1800. c2 fitAt: 960@1010. tl addFixed: c2. self fadeGroup: c2 from: t0 to: t1 + 0.2 ].
	"camera"
	zoom := d at: #zoom ifAbsent: [ 1 ].
	fxp := (zoom = 1 and: [ view isNil ]) ifTrue: [ 960@540 ] ifFalse: [ (org x + (maxLen * cw / 2) + 190)@(((self lineY: first) + (self lineY: lastL)) / 2) ].
	cam add: { t0. cam last last }. cam add: { t0 + 0.2. cam last last }. cam add: { t0 + 0.9. { zoom. fxp x. fxp y } }.
	cursor := t1.
	log add: { t0. t1. say }.
	^ t1
]

{ #category : 'operations' }
MKCodeTour >> typeAt: t cps: cps [
	"typing at a readable speed: tokens appear whole (no clip glitch), each after len/cps seconds; speed divides every token's time, including the one-frame floor, so a fast replay of known code stays fast; returns the end time"
	| now |
	now := t.
	g children do: [:tok | | d |
		d := ((tok textString size / cps asFloat) / speed) max: (0.02 / speed).
		self key: tok at: 0 v: 0. self key: tok at: now v: 0. self key: tok at: now + 0.04 v: 1.
		now := now + d ].
	^ now
]

{ #category : 'operations' }
MKCodeTour >> valueText: x [
	"evaluated values: a block is run now and its result printed (strings as they are)"
	| r |
	r := x isString ifTrue: [ x ] ifFalse: [ x value ].
	^ r isString ifTrue: [ r ] ifFalse: [ r printString ]
]

{ #category : 'accessing' }
MKCodeTour >> view: n [
	"scrolling long files: only n lines around the selection stay visible, the camera pans to them"
	view := n
]

{ #category : 'operations' }
MKCodeTour >> visibleFrom: t0 to: t1 [
	"whole tour (code, chrome, overlays) fades in at t0 and out at t1 (nil = stays); for tabs / before-after"
	vis add: { t0. t1 }
]

{ #category : 'accessing' }
MKCodeTour >> wpm: w [
	wpm := w
]

{ #category : 'accessing' }
MKCodeTour >> log [
	"one entry per step: {start. end. say}, so a caller can time captions, subtitles or audio against the tour"
	^ log
]

{ #category : 'accessing' }
MKCodeTour >> ref [
	^ ref
]

{ #category : 'accessing' }
MKCodeTour >> ref: r [
	ref := r
]

{ #category : 'accessing' }
MKCodeTour >> track [
	^ track
]

{ #category : 'accessing' }
MKCodeTour >> track: t [
	track := t
]

{ #category : 'accessing' }
MKCodeTour >> yOffset: v [
	yOff := v
]
