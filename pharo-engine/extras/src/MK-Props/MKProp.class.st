"
Abstract staged prop: a procedural drawing with an envelope in time (fade and pop-in). Subclasses override paint:a:pop: or drawOn:. Created with MKProp class>>kind:at:scale:from:to:.
"
Class {
	#name : 'MKProp',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'ox',
		'oy',
		'sc',
		't0',
		't1',
		'seed'
	],
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'building' }
MKProp class >> kind: k at: pt scale: s from: a to: b [
	| cls |
	cls := Smalltalk globals at: (#( fire MKFire2Prop paradise MKParadiseProp scale MKScaleProp questions MKQuestProp beam MKBeamProp book MKBookProp wall MKWallProp qrise MKQRiseProp glow MKGlowProp check MKCheckProp smoke MKSmoke2Prop ripple MKRippleProp bolt MKBolt2Prop rays MKRaysProp burst MKBurstProp fire1 MKFireProp ) at: (#( fire paradise scale questions beam book wall qrise glow check smoke ripple bolt rays burst fire1 ) indexOf: k asSymbol) * 2).
	^ cls new setKind: k at: pt scale: s from: a to: b
]

{ #category : 'operations' }
MKProp >> cubicDots: pts r: r col: col on: c [
	"pts = 4 control points as {x. y} arrays; draws a chain of dots along the bezier"
	0 to: 18 do: [:i | | u v x y |
		u := i / 18.0. v := 1 - u.
		x := (v * v * v * (pts first first)) + (3 * v * v * u * ((pts at: 2) first)) + (3 * v * u * u * ((pts at: 3) first)) + (u * u * u * ((pts at: 4) first)).
		y := (v * v * v * (pts first last)) + (3 * v * v * u * ((pts at: 2) last)) + (3 * v * u * u * ((pts at: 3) last)) + (u * u * u * ((pts at: 4) last)).
		self ell: x y: y w: r * 2 h: r * 2 col: col on: c ]
]

{ #category : 'drawing' }
MKProp >> drawOn: c t: t [
	| lt a u s |
	(t < t0 or: [ t > t1 ]) ifTrue: [ ^ self ].
	lt := t - t0.
	a := ((lt / 0.6) min: 1) min: ((t1 - t) / 0.7).
	a := (a max: 0) min: 1.
	u := ((lt / 0.5) min: 1) - 1.
	s := 1 + (2.7 * u * u * u) + (1.7 * u * u).
	self paint: c lt: lt a: a pop: s
]

{ #category : 'operations' }
MKProp >> ell: cx y: cy w: w h: h col: col on: c [
	| rx ry k |
	rx := w / 2. ry := h / 2. k := 0.5523.
	self fillWith: col on: c path: [:b |
		b absolute; moveTo: (self pt: cx + rx y: cy).
		b curveVia: (self pt: cx + rx y: cy + (ry * k)) and: (self pt: cx + (rx * k) y: cy + ry) to: (self pt: cx y: cy + ry).
		b curveVia: (self pt: cx - (rx * k) y: cy + ry) and: (self pt: cx - rx y: cy + (ry * k)) to: (self pt: cx - rx y: cy).
		b curveVia: (self pt: cx - rx y: cy - (ry * k)) and: (self pt: cx - (rx * k) y: cy - ry) to: (self pt: cx y: cy - ry).
		b curveVia: (self pt: cx + (rx * k) y: cy - ry) and: (self pt: cx + rx y: cy - (ry * k)) to: (self pt: cx + rx y: cy).
		b close ]
]

{ #category : 'operations' }
MKProp >> fillWith: col on: c path: blk [
	c setPaint: col.
	c drawShape: (c createPath: blk)
]

{ #category : 'accessing' }
MKProp >> kind [
	^ kind
]

{ #category : 'operations' }
MKProp >> line: p to: q w: w col: col on: c [
	| dx dy l nx ny |
	dx := q first - p first. dy := q last - p last. l := ((dx * dx) + (dy * dy)) sqrt max: 0.001.
	nx := (dy / l) * (w / 2). ny := (dx / l) * (w / 2) negated.
	self poly: { { p first + nx. p last + ny }. { q first + nx. q last + ny }. { q first - nx. q last - ny }. { p first - nx. p last - ny } } col: col on: c
]

{ #category : 'drawing' }
MKProp >> paint: c lt: lt a: a pop: s [
	^ self subclassResponsibility
]

{ #category : 'operations' }
MKProp >> poly: pts col: col on: c [
	self fillWith: col on: c path: [:b |
		b absolute; moveTo: (self pt: pts first first y: pts first last).
		pts allButFirst do: [:p | b lineTo: (self pt: p first y: p last) ].
		b close ]
]

{ #category : 'operations' }
MKProp >> pt: x y: y [
	^ (ox + (x * sc)) @ (oy + (y * sc))
]

{ #category : 'initialization' }
MKProp >> setKind: k at: pt scale: s from: a to: b [
	kind := k. ox := pt x. oy := pt y. sc := s. t0 := a. t1 := b. seed := (a * 1000) truncated \\ 97
]

{ #category : 'operations' }
MKProp >> star: cx y: cy r: r col: col on: c [
	self poly: { { cx. cy - r }. { cx + (r * 0.18). cy - (r * 0.18) }. { cx + r. cy }. { cx + (r * 0.18). cy + (r * 0.18) }. { cx. cy + r }. { cx - (r * 0.18). cy + (r * 0.18) }. { cx - r. cy }. { cx - (r * 0.18). cy - (r * 0.18) } } col: col on: c
]

{ #category : 'accessing' }
MKProp >> t0 [
	^ t0
]

{ #category : 'accessing' }
MKProp >> t1 [
	^ t1
]
