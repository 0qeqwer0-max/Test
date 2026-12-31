"
Procedural motion player for an MKChar: walk, point, nod, hop, cover, flinch and a gesture table (2-link IK). Driven by cues, usually emitted by MKDirector.
"
Class {
	#name : 'MKCharPlayer',
	#superclass : 'Object',
	#instVars : [
		'char',
		'cues',
		'scale',
		'ox',
		'gy',
		'flip',
		'glow'
	],
	#category : 'MK-Characters',
	#package : 'MK-Characters'
}

{ #category : 'instance creation' }
MKCharPlayer class >> char: ch screenX: x ground: g scale: s flip: f [
	^ self new setChar: ch x: x ground: g scale: s flip: f
]

{ #category : 'animation' }
MKCharPlayer >> applyExtras: pose at: t [
	| k loc |
	loc := self locomotionAt: t.
	k := 1 - (MKRate smoothClamped: ((loc at: 2) / 144.0 min: 1)).
	k > 0 ifTrue: [
		pose at: 'leg.near.thigh' put: (pose at: 'leg.near.thigh') + ((-3 - (pose at: 'leg.near.thigh')) * k).
		pose at: 'leg.near.shin' put: (pose at: 'leg.near.shin') + ((1 - (pose at: 'leg.near.shin')) * k).
		pose at: 'leg.near.foot' put: (pose at: 'leg.near.foot') + ((0 - (pose at: 'leg.near.foot')) * k).
		pose at: 'leg.far.thigh' put: (pose at: 'leg.far.thigh') + ((2 - (pose at: 'leg.far.thigh')) * k).
		pose at: 'leg.far.shin' put: (pose at: 'leg.far.shin') + ((1 - (pose at: 'leg.far.shin')) * k).
		pose at: 'leg.far.foot' put: (pose at: 'leg.far.foot') + ((0 - (pose at: 'leg.far.foot')) * k).
		pose at: 'y:hip' put: (pose at: 'y:hip') + (8 * k) ].
	self applyGestures: pose at: t.
	(self cuesOf: 'cover') do: [:q | | k | k := self env: t - (q at: 't0') rise: 0.3 hold: (q at: 'hold') fall: 0.4. k > 0 ifTrue: [ self cover: pose k: k ] ].
	(self cuesOf: 'flinch') do: [:q | | k | k := self env: t - (q at: 't0') rise: 0.15 hold: (q at: 'hold') fall: 0.6. k > 0 ifTrue: [ self flinch: pose k: k ] ]
]

{ #category : 'animation' }
MKCharPlayer >> applyGesture: q at: t to: pose [
	| gd k tau wob |
	gd := (Smalltalk globals at: #MKGestTable ifAbsentPut: [ self gestureTable ]) at: (q at: 'name') ifAbsent: [ ^ self ].
	tau := t - (q at: 't0').
	k := self env: tau rise: 0.35 hold: (q at: 'hold') fall: 0.5.
	k > 0 ifFalse: [ ^ self ].
	wob := 2.5 * k * ((tau * 9) sin).
	(gd at: 'abs') keysAndValuesDo: [:n :v | pose at: n put: (pose at: n) + ((v - (pose at: n)) * k) + ((n endsWith: 'fore') ifTrue: [ wob ] ifFalse: [ 0 ]) ].
	(gd at: 'add') keysAndValuesDo: [:n :v | pose at: n put: (pose at: n) + (v * k) ]
]

{ #category : 'animation' }
MKCharPlayer >> applyGestures: pose at: t [
	(self cuesOf: 'gesture') do: [:q | self applyGesture: q at: t to: pose ]
]

{ #category : 'animation' }
MKCharPlayer >> applyHop: q at: t to: pose [
	| tau h air k tuck u sq |
	tau := t - (q at: 't0'). h := q at: 'h'. air := 0.55.
	tau < 0 ifTrue: [ ^ self ].
	tau < 0.14
		ifTrue: [ k := MKRate smoothClamped: tau / 0.14.
			pose at: 'sy:torso' put: 1 - (0.12 * k).
			pose at: 'y:hip' put: (pose at: 'y:hip') + (18 * k).
			self bendLegs: pose by: k ]
		ifFalse: [
			tau < (0.14 + air)
				ifTrue: [ u := (tau - 0.14) / air. tuck := (u * Float pi) sin.
					pose at: 'y:hip' put: (pose at: 'y:hip') - (h * 4 * u * (1 - u)) + (18 * (1 - u)).
					pose at: 'sy:torso' put: 1 + (0.06 * tuck).
					self bendLegs: pose by: tuck * 0.9 ]
				ifFalse: [
					tau < (0.14 + air + 0.5)
						ifTrue: [ u := (tau - 0.14 - air) / 0.5.
							sq := 0.14 * (-4 * u) exp * (10 * u) cos.
							pose at: 'sy:torso' put: 1 - sq.
							pose at: 'y:hip' put: (pose at: 'y:hip') + (150 * sq).
							self bendLegs: pose by: ((sq / 0.14) max: 0) ] ] ]
]

{ #category : 'animation' }
MKCharPlayer >> applyNod: q at: t to: pose [
	| tau k |
	tau := t - (q at: 't0').
	(tau < 0 or: [ tau > 1.2 ]) ifTrue: [ ^ self ].
	k := (q at: 'amp') * (2 * Float pi * tau / 0.5) sin * (-3.5 * tau) exp.
	pose at: 'head' put: (pose at: 'head') + k.
	pose at: 'torso' put: (pose at: 'torso') + (k * 0.3)
]

{ #category : 'animation' }
MKCharPlayer >> applyPoint: q at: t to: pose [
	| tau a b c rest antic target peak over g hold restF h2 |
	tau := t - (q at: 't0').
	tau < 0 ifTrue: [ ^ self ].
	a := 0.2. b := 0.3. c := 0.3. over := 0.07.
	rest := -4.8. restF := -9.3. target := q at: 'target'. antic := rest + 19.
	peak := target + (over * (target - antic)).
	tau < a
		ifTrue: [ g := antic. g := rest + ((antic - rest) * (MKRate smoothClamped: tau / a)) ]
		ifFalse: [
			tau < (a + b)
				ifTrue: [ g := antic + ((peak - antic) * (MKRate smoothClamped: (tau - a) / b)) ]
				ifFalse: [ g := peak + ((target - peak) * (MKRate smoothClamped: (((tau - a - b) / c) min: 1))) ] ].
	hold := q at: 'hold'.
	(hold notNil and: [ tau > (a + b + c + hold) ]) ifTrue: [ g := g + ((rest - g) * (MKRate smoothClamped: (tau - a - b - c - hold) / 0.5)) ].
	h2 := (((g - rest) / (target - rest)) max: 0) min: 1.
	pose at: 'arm.near.upper' put: g.
	pose at: 'arm.near.fore' put: restF + (15.6 * h2).
	pose at: 'head' put: 0.17 + (-5.4 * h2).
	pose at: 'torso' put: 1.1 + (-4.1 * h2)
]

{ #category : 'operations' }
MKCharPlayer >> bendLegs: pose by: k [
	#('leg.near.thigh' 'leg.far.thigh') do: [:n | pose at: n put: (pose at: n) - (25 * k) ].
	#('leg.near.shin' 'leg.far.shin') do: [:n | pose at: n put: (pose at: n) + (35 * k) ]
]

{ #category : 'operations' }
MKCharPlayer >> coreAt: t [
	| pose st tab loc x sp dist w p blend yStand yWalk bt |
	pose := Dictionary new.
	MKCharData standPose keysAndValuesDo: [:k :v | pose at: k put: v ].
	pose at: 'arm.near.upper' put: -4.8; at: 'arm.near.fore' put: -9.3; at: 'arm.far.upper' put: 5.6; at: 'arm.far.fore' put: -8.3; at: 'torso' put: 1.1; at: 'head' put: 0.17.
	st := Dictionary new. pose keysAndValuesDo: [:k :v | st at: k put: v ].
	tab := MKCharData walkTable.
	loc := self locomotionAt: t.
	x := loc first. sp := loc at: 2. dist := loc at: 3.
	w := (MKRate smoothClamped: (sp / 144.0)).
	p := dist / char stride.
	blend := [:key :wv | (st at: key) + (w * (wv - (st at: key)))].
	pose at: 'leg.near.thigh' put: (blend value: 'leg.near.thigh' value: (self cyc: (tab at: 'leg.near.thigh') at: p)).
	pose at: 'leg.near.shin' put: (blend value: 'leg.near.shin' value: (self cyc: (tab at: 'leg.near.shin') at: p)).
	pose at: 'leg.near.foot' put: (blend value: 'leg.near.foot' value: (self cyc: (tab at: 'leg.near.foot') at: p)).
	pose at: 'leg.far.thigh' put: (blend value: 'leg.far.thigh' value: (self cyc: (tab at: 'leg.near.thigh') at: p + 0.5)).
	pose at: 'leg.far.shin' put: (blend value: 'leg.far.shin' value: (self cyc: (tab at: 'leg.near.shin') at: p + 0.5)).
	pose at: 'leg.far.foot' put: (blend value: 'leg.far.foot' value: (self cyc: (tab at: 'leg.near.foot') at: p + 0.5)).
	pose at: 'arm.near.upper' put: (blend value: 'arm.near.upper' value: (self cyc: (tab at: 'arm.near.upper') at: p)).
	pose at: 'arm.far.upper' put: (blend value: 'arm.far.upper' value: (self cyc: (tab at: 'arm.near.upper') at: p + 0.5)).
	pose at: 'arm.near.fore' put: (blend value: 'arm.near.fore' value: -13.9).
	pose at: 'arm.far.fore' put: (blend value: 'arm.far.fore' value: -17.9).
	pose at: 'torso' put: (blend value: 'torso' value: 4.93).
	pose at: 'head' put: (blend value: 'head' value: (self cyc: (tab at: 'head') at: p)).
	yStand := char hipY0 - 3.2.
	yWalk := char hipY0 + ((self cyc: (tab at: 'hip.y') at: p) - 730.15).
	pose at: 'x:hip' put: x. pose at: 'y:hip' put: yStand + (w * (yWalk - yStand)).
	pose at: 'x:shadow' put: x.
	pose at: 'sx:shadow' put: 1 + (w * -0.07 * (4 * Float pi * p) cos).
	pose at: 'sy:torso' put: 1 + ((1 - w) * 0.011 * (2 * Float pi * t / 1.2) sin).
	bt := (t - 1.3) \\ 4.67.
	bt < 0.1667 ifTrue: [ pose at: 'sy:eye' put: (1 - (0.88 * (bt / 0.1667 * Float pi) sin)) ].
	(self cuesOf: 'point') do: [:q | self applyPoint: q at: t to: pose ].
	(self cuesOf: 'nod') do: [:q | self applyNod: q at: t to: pose ].
	(self cuesOf: 'hop') do: [:q | self applyHop: q at: t to: pose ].
	^ pose
]

{ #category : 'operations' }
MKCharPlayer >> cover: pose k: k [
	"both hands to the ears, head down, eyes shut: refusing to listen"
	#( 'arm.near.upper' -158 'arm.near.fore' 118 'arm.far.upper' -150 'arm.far.fore' 112 ) pairsDo: [:n :v | pose at: n put: (pose at: n) + ((v - (pose at: n)) * k) ].
	pose at: 'head' put: (pose at: 'head') + (5.5 * k).
	pose at: 'torso' put: (pose at: 'torso') + (2.5 * k).
	pose at: 'sy:eye' put: (pose at: 'sy:eye' ifAbsent: [ 1 ]) * (1 - (0.85 * k))
]

{ #category : 'operations' }
MKCharPlayer >> cue: kind at: t params: d [
	d at: 'kind' put: kind. d at: 't0' put: t.
	cues add: d
]

{ #category : 'accessing' }
MKCharPlayer >> cuesOf: kind [
	^ (cues select: [:q | (q at: 'kind') = kind ]) asSortedCollection: [:a :b | (a at: 't0') <= (b at: 't0') ]
]

{ #category : 'operations' }
MKCharPlayer >> cyc: co at: ph [
	| q |
	q := ph * 2 * Float pi.
	^ (co at: 1) + ((co at: 2) * q cos) + ((co at: 3) * q sin) + ((co at: 4) * (2 * q) cos) + ((co at: 5) * (2 * q) sin) + ((co at: 6) * (3 * q) cos) + ((co at: 7) * (3 * q) sin)
]

{ #category : 'drawing' }
MKCharPlayer >> drawOn: c t: t [
	| pose g sxScreen |
	pose := self poseAt: t.
	g := { scale * flip. 0. 0. scale. ox. gy - (scale * char groundY) }.
	glow notNil ifTrue: [
		sxScreen := ox + (flip * scale * (pose at: 'x:hip')).
		1 to: 7 do: [:i | | rr |
			rr := scale * (95 + (i * 38)).
			c setPaint: (glow alpha: 0.05).
			c drawShape: (c createPath: [:b | b absolute; moveTo: (sxScreen + rr)@(gy - (scale * 190)); cwArcTo: sxScreen@(gy - (scale * 190) + rr) angle: 1.5708; cwArcTo: (sxScreen - rr)@(gy - (scale * 190)) angle: 1.5708; cwArcTo: sxScreen@(gy - (scale * 190) - rr) angle: 1.5708; cwArcTo: (sxScreen + rr)@(gy - (scale * 190)) angle: 1.5708 ]) ] ].
	char drawOn: c base: g pose: pose
]

{ #category : 'operations' }
MKCharPlayer >> env: tau rise: a hold: h fall: f [
	"0..1 envelope: rise, hold, fall"
	tau < 0 ifTrue: [ ^ 0 ].
	tau < a ifTrue: [ ^ MKRate smoothClamped: tau / a ].
	tau < (a + h) ifTrue: [ ^ 1 ].
	tau < (a + h + f) ifTrue: [ ^ 1 - (MKRate smoothClamped: (tau - a - h) / f) ].
	^ 0
]

{ #category : 'operations' }
MKCharPlayer >> flinch: pose k: k [
	"lean back from the heat, raise the near hand, squint"
	pose at: 'torso' put: (pose at: 'torso') - (9 * k).
	pose at: 'head' put: (pose at: 'head') - (6 * k).
	pose at: 'arm.near.upper' put: (pose at: 'arm.near.upper') + ((-95 - (pose at: 'arm.near.upper')) * k).
	pose at: 'arm.near.fore' put: (pose at: 'arm.near.fore') + ((70 - (pose at: 'arm.near.fore')) * k).
	pose at: 'x:hip' put: (pose at: 'x:hip') - (14 * k).
	pose at: 'sy:eye' put: (pose at: 'sy:eye' ifAbsent: [ 1 ]) * (1 - (0.6 * k))
]

{ #category : 'operations' }
MKCharPlayer >> gesture: name at: t hold: h [
	self cue: 'gesture' at: t params: (Dictionary new at: 'name' put: name; at: 'hold' put: h; yourself)
]

{ #category : 'operations' }
MKCharPlayer >> gestureTable [
	| t g a |
	t := Dictionary new.
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -14.7. g at: 'arm.near.fore' put: 131.3.
	a at: 'head' put: -2.
	t at: 'chest' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -24.8. g at: 'arm.near.fore' put: -95.8.
	g at: 'arm.far.upper' put: 24.8. g at: 'arm.far.fore' put: 95.8.
	a at: 'head' put: -3.
	t at: 'open' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -99.2. g at: 'arm.near.fore' put: -82.3.
	a at: 'torso' put: -2.
	t at: 'stop' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -74.5. g at: 'arm.near.fore' put: -96.5.
	g at: 'arm.far.upper' put: 4.5. g at: 'arm.far.fore' put: 101.5.
	a at: 'torso' put: -1.
	t at: 'weighL' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -4.5. g at: 'arm.near.fore' put: -101.5.
	g at: 'arm.far.upper' put: 74.5. g at: 'arm.far.fore' put: 96.5.
	a at: 'torso' put: 1.
	t at: 'weighR' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -31.0. g at: 'arm.near.fore' put: 115.1.
	g at: 'arm.far.upper' put: 31.0. g at: 'arm.far.fore' put: -115.1.
	a at: 'head' put: 9.
	a at: 'torso' put: 3.
	t at: 'sorrow' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -133.8. g at: 'arm.near.fore' put: -113.4.
	g at: 'arm.far.upper' put: 133.8. g at: 'arm.far.fore' put: 113.4.
	a at: 'head' put: 5.
	a at: 'torso' put: 2.
	t at: 'cover' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -76.4. g at: 'arm.near.fore' put: -108.9.
	a at: 'head' put: -6.
	a at: 'torso' put: -8.
	a at: 'x:hip' put: -14.
	t at: 'recoil' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -6.9. g at: 'arm.near.fore' put: -106.2.
	g at: 'arm.far.upper' put: 6.9. g at: 'arm.far.fore' put: 106.2.
	a at: 'head' put: 6.
	a at: 'y:hip' put: -8.
	t at: 'shrug' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -52.4. g at: 'arm.near.fore' put: 70.6.
	g at: 'arm.far.upper' put: 52.4. g at: 'arm.far.fore' put: -70.6.
	a at: 'head' put: -3.
	t at: 'hips' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: 22.0. g at: 'arm.near.fore' put: 87.1.
	g at: 'arm.far.upper' put: -20.1. g at: 'arm.far.fore' put: -82.5.
	a at: 'head' put: 4.
	t at: 'cross' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -165.5. g at: 'arm.near.fore' put: -126.1.
	a at: 'head' put: 3.
	t at: 'think' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: 178.1. g at: 'arm.near.fore' put: -10.9.
	a at: 'head' put: 6.
	t at: 'scratch' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -20.5. g at: 'arm.near.fore' put: 161.4.
	g at: 'arm.far.upper' put: 20.5. g at: 'arm.far.fore' put: -161.4.
	a at: 'head' put: 4.
	t at: 'plead' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -154.2. g at: 'arm.near.fore' put: -10.4.
	g at: 'arm.far.upper' put: 154.2. g at: 'arm.far.fore' put: 10.4.
	a at: 'head' put: -7.
	t at: 'raise' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -116.3. g at: 'arm.near.fore' put: -107.9.
	g at: 'arm.far.upper' put: 116.3. g at: 'arm.far.fore' put: 107.9.
	a at: 'head' put: -3.
	t at: 'receive' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.far.upper' put: 134.7. g at: 'arm.far.fore' put: 9.1.
	a at: 'head' put: -4.
	t at: 'pointU' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -84.2. g at: 'arm.near.fore' put: -21.0.
	a at: 'head' put: -2.
	t at: 'pointR' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	g := Dictionary new. a := Dictionary new.
	g at: 'arm.near.upper' put: -134.0. g at: 'arm.near.fore' put: -9.0.
	a at: 'head' put: -4.
	t at: 'pointNU' put: (Dictionary new at: 'abs' put: g; at: 'add' put: a; yourself).
	^ t
]

{ #category : 'accessing' }
MKCharPlayer >> glow: col [
	glow := col
]

{ #category : 'operations' }
MKCharPlayer >> hopAt: t height: h [
	| d |
	d := Dictionary new. d at: 'h' put: h.
	self cue: 'hop' at: t params: d
]

{ #category : 'operations' }
MKCharPlayer >> loadWords: path [
	^ (path asFileReference contents lines select: [:l | l trimBoth notEmpty ]) collect: [:l | | f | f := l substrings: ' '. { f first asNumber. (f at: 2) asNumber. (' ' join: (f allButFirst: 2)) } ]
]

{ #category : 'operations' }
MKCharPlayer >> locomotionAt: t [
	| x dist speed before walks |
	walks := self cuesOf: 'walk'.
	walks isEmpty ifTrue: [ ^ { 0. 0. 0 } ].
	x := walks first at: 'x0'. dist := 0. speed := 0. before := 0.
	walks do: [:q | | t0 x0 x1 v dd tau ta ts cr dn sp |
		t0 := q at: 't0'.
		t >= t0 ifTrue: [
			x0 := q at: 'x0'. x1 := q at: 'x1'.
			dd := (x1 - x0) abs. v := q at: 'v'. ta := 0.25. ts := 0.63.
			(dd / v) < ((ta + ts) / 2) ifTrue: [ v := dd / ((ta + ts) / 2) ].
			cr := (dd / v) - (ta / 2) - (ts / 2).
			tau := t - t0.
			tau < ta
				ifTrue: [ dn := v * tau * tau / (2 * ta). sp := v * tau / ta ]
				ifFalse: [
					tau < (ta + cr)
						ifTrue: [ dn := (v * ta / 2) + (v * (tau - ta)). sp := v ]
						ifFalse: [ | u |
							u := (tau - ta - cr) / ts.
							u >= 1
								ifTrue: [ dn := dd. sp := 0 ]
								ifFalse: [ dn := (v * ta / 2) + (v * cr) + (v * ts * (u - (u * u / 2))). sp := v * (1 - u) ] ] ].
			x := x0 + dn. dist := before + dn. speed := sp.
			before := before + dd ] ].
	^ { x. speed. dist }
]

{ #category : 'operations' }
MKCharPlayer >> nodAt: t amp: a [
	| d |
	d := Dictionary new. d at: 'amp' put: a.
	self cue: 'nod' at: t params: d
]

{ #category : 'operations' }
MKCharPlayer >> nodOnWords: path from: t0 to: t1 every: n amp: a [
	| ws k |
	ws := self loadWords: path. k := 0.
	ws do: [:w | ((w first >= t0) and: [ w first <= t1 ]) ifTrue: [ k := k + 1. k \\ n = 0 ifTrue: [ self nodAt: w first amp: a ] ] ]
]

{ #category : 'operations' }
MKCharPlayer >> pointAt: t target: deg hold: h [
	| d |
	d := Dictionary new. d at: 'target' put: deg. d at: 'hold' put: h.
	self cue: 'point' at: t params: d
]

{ #category : 'operations' }
MKCharPlayer >> poseAt: t [
	| pose lag |
	pose := self coreAt: t.
	self applyExtras: pose at: t.
	(pose at: 'sy:eye' ifAbsent: [ nil ]) ifNotNil: [:v | pose at: 'sy:eye2' put: v ].
	(char hasBone: 'antenna') ifTrue: [
		lag := self coreAt: t - 0.08.
		pose at: 'antenna' put: (2.2 * ((lag at: 'head') - (pose at: 'head'))) + (0.9 * ((lag at: 'y:hip') - (pose at: 'y:hip'))) + (5 * (2 * Float pi * t / 1.7) sin) ].
	^ pose
]

{ #category : 'initialization' }
MKCharPlayer >> setChar: ch x: x ground: g scale: s flip: f [
	char := ch. ox := x. gy := g. scale := s. flip := f. cues := OrderedCollection new. glow := nil
]

{ #category : 'operations' }
MKCharPlayer >> timeOfWord: str in: path after: t0 [
	| ws |
	ws := self loadWords: path.
	^ (ws detect: [:w | w first >= t0 and: [ (w at: 3) = str ] ] ifNone: [ nil ]) ifNotNil: [:w | w first ]
]

{ #category : 'operations' }
MKCharPlayer >> walkFrom: x0 to: x1 at: t speed: v [
	| d |
	d := Dictionary new. d at: 'x0' put: x0. d at: 'x1' put: x1. d at: 'v' put: v.
	self cue: 'walk' at: t params: d
]
