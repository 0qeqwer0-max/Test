"
Mini Lottie player: linear keyframes, parent chains, rounded rects, ellipses, fill and emulated stroke, opacity. No expressions, masks, images or bezier easing.
"
Class {
	#name : 'MKLottie',
	#superclass : 'Object',
	#instVars : [
		'layers',
		'byInd',
		'cache'
	],
	#category : 'MK-Characters',
	#package : 'MK-Characters'
}

{ #category : 'instance creation' }
MKLottie class >> fromFile: path [
	^ self new load: path
]

{ #category : 'operations' }
MKLottie >> colorOf: it alpha: a at: f [
	| cc |
	cc := self interp: (it at: 'c') at: f.
	^ Color r: (cc at: 1) g: (cc at: 2) b: (cc at: 3) alpha: a
]

{ #category : 'drawing' }
MKLottie >> drawGroup: grp m: m alpha: la at: f on: c [
	| items geo fill stroke |
	items := grp at: 'it'.
	geo := items select: [:i | #('rc' 'el') includes: (i at: 'ty') ].
	fill := items detect: [:i | (i at: 'ty') = 'fl' ] ifNone: [ nil ].
	stroke := items detect: [:i | (i at: 'ty') = 'st' ] ifNone: [ nil ].
	geo do: [:g | | p s w r sw |
		p := self interp: (g at: 'p') at: f. s := self interp: (g at: 's') at: f.
		sw := stroke isNil ifTrue: [ 0 ] ifFalse: [ self num: (stroke at: 'w') at: f ].
		(g at: 'ty') = 'rc'
			ifTrue: [ r := self num: (g at: 'r') at: f.
				sw > 0 ifTrue: [
					c setPaint: (self colorOf: stroke alpha: la at: f).
					c drawShape: (self rectPath: p first y: p second w: s first + sw h: (s at: 2) + sw r: r + (sw / 2) m: m on: c) ].
				fill notNil ifTrue: [
					c setPaint: (self colorOf: fill alpha: la at: f).
					c drawShape: (self rectPath: p first y: p second w: s first - sw h: (s at: 2) - sw r: (r - (sw / 2)) m: m on: c) ] ]
			ifFalse: [
				sw > 0 ifTrue: [
					c setPaint: (self colorOf: stroke alpha: la at: f).
					c drawShape: (self ellPath: p first y: p second w: s first + sw h: (s at: 2) + sw m: m on: c) ].
				fill notNil ifTrue: [
					c setPaint: (self colorOf: fill alpha: la at: f).
					c drawShape: (self ellPath: p first y: p second w: s first - sw h: (s at: 2) - sw m: m on: c) ] ] ]
]

{ #category : 'drawing' }
MKLottie >> drawOn: c frame: f base: g [
	"Lottie: first layer is on top, so paint in reverse order"
	layers reversed do: [:l |
		(l at: 'ty') = 4 ifTrue: [ | m la |
			m := self worldOf: l at: f base: g.
			la := (self num: ((l at: 'ks') at: 'o') at: f) / 100.0.
			(l at: 'shapes') do: [:grp | (grp at: 'ty') = 'gr' ifTrue: [ self drawGroup: grp m: m alpha: la at: f on: c ] ] ] ]
]

{ #category : 'operations' }
MKLottie >> ellPath: cx y: cy w: w h: h m: m on: c [
	| rx ry kx ky |
	rx := w / 2. ry := h / 2. kx := rx * 0.5523. ky := ry * 0.5523.
	^ c createPath: [:b |
		b absolute.
		b moveTo: (self pt: cx + rx y: cy m: m).
		b curveVia: (self pt: cx + rx y: cy + ky m: m) and: (self pt: cx + kx y: cy + ry m: m) to: (self pt: cx y: cy + ry m: m).
		b curveVia: (self pt: cx - kx y: cy + ry m: m) and: (self pt: cx - rx y: cy + ky m: m) to: (self pt: cx - rx y: cy m: m).
		b curveVia: (self pt: cx - rx y: cy - ky m: m) and: (self pt: cx - kx y: cy - ry m: m) to: (self pt: cx y: cy - ry m: m).
		b curveVia: (self pt: cx + kx y: cy - ry m: m) and: (self pt: cx + rx y: cy - ky m: m) to: (self pt: cx + rx y: cy m: m).
		b close ]
]

{ #category : 'operations' }
MKLottie >> interp: prop at: f [
	| kfs i k0 k1 u a b |
	(prop at: 'a' ifAbsent: [ 0 ]) = 1 ifFalse: [ ^ prop at: 'k' ].
	kfs := prop at: 'k'.
	f <= (kfs first at: 't') ifTrue: [ ^ kfs first at: 's' ].
	f >= (kfs last at: 't') ifTrue: [ ^ kfs last at: 's' ].
	i := 1.
	[ ((kfs at: i + 1) at: 't') > f ] whileFalse: [ i := i + 1 ].
	k0 := kfs at: i. k1 := kfs at: i + 1.
	u := (f - (k0 at: 't')) / ((k1 at: 't') - (k0 at: 't')).
	a := k0 at: 's'. b := k1 at: 's'.
	^ (1 to: a size) collect: [:j | ((a at: j) * (1 - u)) + ((b at: j) * u) ]
]

{ #category : 'operations' }
MKLottie >> load: path [
	| doc |
	doc := STONJSON fromString: path asFileReference contents.
	layers := doc at: 'layers'.
	byInd := Dictionary new.
	layers do: [:l | byInd at: (l at: 'ind') put: l ].
	cache := Dictionary new
]

{ #category : 'operations' }
MKLottie >> localOf: l at: f [
	| ks p r s co si |
	ks := l at: 'ks'.
	p := self posOf: ks at: f.
	r := (self num: (ks at: 'r') at: f) degreesToRadians.
	s := self interp: (ks at: 's') at: f.
	co := r cos. si := r sin.
	^ { co * (s first / 100.0). si * (s first / 100.0). si negated * ((s at: 2) / 100.0). co * ((s at: 2) / 100.0). p first. p second }
]

{ #category : 'operations' }
MKLottie >> mul: m by: n [
	^ { ((m at: 1) * (n at: 1)) + ((m at: 3) * (n at: 2)).
		((m at: 2) * (n at: 1)) + ((m at: 4) * (n at: 2)).
		((m at: 1) * (n at: 3)) + ((m at: 3) * (n at: 4)).
		((m at: 2) * (n at: 3)) + ((m at: 4) * (n at: 4)).
		((m at: 1) * (n at: 5)) + ((m at: 3) * (n at: 6)) + (m at: 5).
		((m at: 2) * (n at: 5)) + ((m at: 4) * (n at: 6)) + (m at: 6) }
]

{ #category : 'operations' }
MKLottie >> num: prop at: f [
	| v |
	v := self interp: prop at: f.
	^ v isNumber ifTrue: [ v ] ifFalse: [ v first ]
]

{ #category : 'operations' }
MKLottie >> posOf: ks at: f [
	| p |
	p := ks at: 'p'.
	^ (p at: 's' ifAbsent: [ false ])
		ifTrue: [ { self num: (p at: 'x') at: f. self num: (p at: 'y') at: f } ]
		ifFalse: [ (self interp: p at: f) first: 2 ]
]

{ #category : 'operations' }
MKLottie >> pt: x y: y m: m [
	^ (((m at: 1) * x) + ((m at: 3) * y) + (m at: 5)) @ (((m at: 2) * x) + ((m at: 4) * y) + (m at: 6))
]

{ #category : 'operations' }
MKLottie >> rectPath: cx y: cy w: w h: h r: r m: m on: c [
	| x0 y0 x1 y1 k q |
	x0 := cx - (w / 2). x1 := cx + (w / 2). y0 := cy - (h / 2). y1 := cy + (h / 2).
	k := (r min: ((w min: h) / 2)) max: 0.01. q := k * 0.4477.
	^ c createPath: [:b |
		b absolute.
		b moveTo: (self pt: x0 + k y: y0 m: m).
		b lineTo: (self pt: x1 - k y: y0 m: m).
		b curveVia: (self pt: x1 - q y: y0 m: m) and: (self pt: x1 y: y0 + q m: m) to: (self pt: x1 y: y0 + k m: m).
		b lineTo: (self pt: x1 y: y1 - k m: m).
		b curveVia: (self pt: x1 y: y1 - q m: m) and: (self pt: x1 - q y: y1 m: m) to: (self pt: x1 - k y: y1 m: m).
		b lineTo: (self pt: x0 + k y: y1 m: m).
		b curveVia: (self pt: x0 + q y: y1 m: m) and: (self pt: x0 y: y1 - q m: m) to: (self pt: x0 y: y1 - k m: m).
		b lineTo: (self pt: x0 y: y0 + k m: m).
		b curveVia: (self pt: x0 y: y0 + q m: m) and: (self pt: x0 + q y: y0 m: m) to: (self pt: x0 + k y: y0 m: m).
		b close ]
]

{ #category : 'operations' }
MKLottie >> worldOf: l at: f base: g [
	| par loc |
	loc := self localOf: l at: f.
	par := l at: 'parent' ifAbsent: [ nil ].
	^ par isNil
		ifTrue: [ self mul: g by: loc ]
		ifFalse: [ self mul: (self worldOf: (byInd at: par) at: f base: g) by: loc ]
]
