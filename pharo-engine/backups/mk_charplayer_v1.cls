@class MKCharPlayer Object char cues scale ox gy flip glow
@c MKCharPlayer
char: ch screenX: x ground: g scale: s flip: f
	^ self new setChar: ch x: x ground: g scale: s flip: f
@m MKCharPlayer
setChar: ch x: x ground: g scale: s flip: f
	char := ch. ox := x. gy := g. scale := s. flip := f. cues := OrderedCollection new. glow := nil
@m MKCharPlayer
glow: col
	glow := col
@m MKCharPlayer
cue: kind at: t params: d
	d at: 'kind' put: kind. d at: 't0' put: t.
	cues add: d
@m MKCharPlayer
walkFrom: x0 to: x1 at: t speed: v
	| d |
	d := Dictionary new. d at: 'x0' put: x0. d at: 'x1' put: x1. d at: 'v' put: v.
	self cue: 'walk' at: t params: d
@m MKCharPlayer
pointAt: t target: deg hold: h
	| d |
	d := Dictionary new. d at: 'target' put: deg. d at: 'hold' put: h.
	self cue: 'point' at: t params: d
@m MKCharPlayer
nodAt: t amp: a
	| d |
	d := Dictionary new. d at: 'amp' put: a.
	self cue: 'nod' at: t params: d
@m MKCharPlayer
hopAt: t height: h
	| d |
	d := Dictionary new. d at: 'h' put: h.
	self cue: 'hop' at: t params: d
@m MKCharPlayer
loadWords: path
	^ (path asFileReference contents lines select: [:l | l trimBoth notEmpty ]) collect: [:l | | f | f := l substrings: ' '. { f first asNumber. (f at: 2) asNumber. (' ' join: (f allButFirst: 2)) } ]
@m MKCharPlayer
nodOnWords: path from: t0 to: t1 every: n amp: a
	| ws k |
	ws := self loadWords: path. k := 0.
	ws do: [:w | ((w first >= t0) and: [ w first <= t1 ]) ifTrue: [ k := k + 1. k \\ n = 0 ifTrue: [ self nodAt: w first amp: a ] ] ]
@m MKCharPlayer
timeOfWord: str in: path after: t0
	| ws |
	ws := self loadWords: path.
	^ (ws detect: [:w | w first >= t0 and: [ (w at: 3) = str ] ] ifNone: [ nil ]) ifNotNil: [:w | w first ]
@m MKCharPlayer
cuesOf: kind
	^ (cues select: [:q | (q at: 'kind') = kind ]) asSortedCollection: [:a :b | (a at: 't0') <= (b at: 't0') ]
@m MKCharPlayer
locomotionAt: t
	| x dist speed before |
	x := 0. dist := 0. speed := 0. before := 0.
	(self cuesOf: 'walk') do: [:q | | t0 x0 x1 v dd tau ta ts cr dn sp |
		t0 := q at: 't0'. x0 := q at: 'x0'. x1 := q at: 'x1'.
		(t >= t0 or: [ x = 0 and: [ dist = 0 and: [ before = 0 ] ] ]) ifTrue: [
			dd := (x1 - x0) abs. v := q at: 'v'. ta := 0.25. ts := 0.63.
			(dd / v) < ((ta + ts) / 2) ifTrue: [ v := dd / ((ta + ts) / 2) ].
			cr := (dd / v) - (ta / 2) - (ts / 2).
			tau := t - t0.
			tau < 0
				ifTrue: [ dn := 0. sp := 0 ]
				ifFalse: [
					tau < ta
						ifTrue: [ dn := v * tau * tau / (2 * ta). sp := v * tau / ta ]
						ifFalse: [
							tau < (ta + cr)
								ifTrue: [ dn := (v * ta / 2) + (v * (tau - ta)). sp := v ]
								ifFalse: [ | u |
									u := (tau - ta - cr) / ts.
									u >= 1
										ifTrue: [ dn := dd. sp := 0 ]
										ifFalse: [ dn := (v * ta / 2) + (v * cr) + (v * ts * (u - (u * u / 2))). sp := v * (1 - u) ] ] ] ].
			x := x0 + dn. dist := before + dn. speed := sp.
			t >= t0 ifTrue: [ before := before + dd ] ] ].
	x = 0 ifTrue: [ (self cuesOf: 'walk') isEmpty ifFalse: [ (t < (self cuesOf: 'walk') first first) ifTrue: [ x := (self cuesOf: 'walk') first x0 ] ] ].
	^ { x. speed. dist }
@m MKCharPlayer
cyc: co at: ph
	| q |
	q := ph * 2 * Float pi.
	^ (co at: 1) + ((co at: 2) * q cos) + ((co at: 3) * q sin) + ((co at: 4) * (2 * q) cos) + ((co at: 5) * (2 * q) sin) + ((co at: 6) * (3 * q) cos) + ((co at: 7) * (3 * q) sin)
@m MKCharPlayer
coreAt: t
	| pose st tab loc x sp dist w p blend yStand yWalk bt |
	pose := Dictionary new.
	MKCharData standPose keysAndValuesDo: [:k :v | pose at: k put: v ].
	pose at: 'arm.near.upper' put: -4.8; at: 'arm.near.fore' put: -9.3; at: 'arm.far.upper' put: 5.6; at: 'arm.far.fore' put: -8.3; at: 'torso' put: 1.1; at: 'head' put: 0.17.
	st := Dictionary new. pose keysAndValuesDo: [:k :v | st at: k put: v ].
	tab := MKCharData walkTable.
	loc := self locomotionAt: t.
	x := loc first. sp := loc at: 2. dist := loc at: 3.
	w := (MKEase inOut: (sp / 144.0)).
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
@m MKCharPlayer
applyPoint: q at: t to: pose
	| tau a b c rest antic target peak over g hold restF h2 |
	tau := t - (q at: 't0').
	tau < 0 ifTrue: [ ^ self ].
	a := 0.2. b := 0.3. c := 0.3. over := 0.07.
	rest := -4.8. restF := -9.3. target := q at: 'target'. antic := rest + 19.
	peak := target + (over * (target - antic)).
	tau < a
		ifTrue: [ g := antic. g := rest + ((antic - rest) * (MKEase inOut: tau / a)) ]
		ifFalse: [
			tau < (a + b)
				ifTrue: [ g := antic + ((peak - antic) * (MKEase inOut: (tau - a) / b)) ]
				ifFalse: [ g := peak + ((target - peak) * (MKEase inOut: ((tau - a - b) / c) min: 1)) ] ].
	hold := q at: 'hold'.
	(hold notNil and: [ tau > (a + b + c + hold) ]) ifTrue: [ g := g + ((rest - g) * (MKEase inOut: (tau - a - b - c - hold) / 0.5)) ].
	h2 := (((g - rest) / (target - rest)) max: 0) min: 1.
	pose at: 'arm.near.upper' put: g.
	pose at: 'arm.near.fore' put: restF + (15.6 * h2).
	pose at: 'head' put: 0.17 + (-5.4 * h2).
	pose at: 'torso' put: 1.1 + (-4.1 * h2)
@m MKCharPlayer
applyNod: q at: t to: pose
	| tau k |
	tau := t - (q at: 't0').
	(tau < 0 or: [ tau > 1.2 ]) ifTrue: [ ^ self ].
	k := (q at: 'amp') * (2 * Float pi * tau / 0.5) sin * (-3.5 * tau) exp.
	pose at: 'head' put: (pose at: 'head') + k.
	pose at: 'torso' put: (pose at: 'torso') + (k * 0.3)
@m MKCharPlayer
applyHop: q at: t to: pose
	| tau h air k tuck u sq |
	tau := t - (q at: 't0'). h := q at: 'h'. air := 0.55.
	tau < 0 ifTrue: [ ^ self ].
	tau < 0.14
		ifTrue: [ k := MKEase inOut: tau / 0.14.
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
							self bendLegs: pose by: (sq / 0.14) max: 0 ] ] ]
@m MKCharPlayer
bendLegs: pose by: k
	#('leg.near.thigh' 'leg.far.thigh') do: [:n | pose at: n put: (pose at: n) - (25 * k) ].
	#('leg.near.shin' 'leg.far.shin') do: [:n | pose at: n put: (pose at: n) + (35 * k) ]
@m MKCharPlayer
poseAt: t
	| pose lag |
	pose := self coreAt: t.
	(pose at: 'sy:eye' ifAbsent: [ nil ]) ifNotNil: [:v | pose at: 'sy:eye2' put: v ].
	(char hasBone: 'antenna') ifTrue: [
		lag := self coreAt: t - 0.08.
		pose at: 'antenna' put: (2.2 * ((lag at: 'head') - (pose at: 'head'))) + (0.9 * ((lag at: 'y:hip') - (pose at: 'y:hip'))) + (5 * (2 * Float pi * t / 1.7) sin) ].
	^ pose
@m MKCharPlayer
drawOn: c t: t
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
