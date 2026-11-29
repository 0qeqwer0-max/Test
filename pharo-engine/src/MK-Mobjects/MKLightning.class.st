"
Lightning mobject: recursive branching bolts with flicker and flash.
"
Class {
	#name : 'MKLightning',
	#superclass : 'MKMob',
	#instVars : [
		'col',
		'len',
		'depth',
		't0',
		'dur',
		'seed'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKLightning class >> from: a to: b [
	| m |
	m := self new. m setBolt: a to: b. ^ m
]

{ #category : 'operations' }
MKLightning >> bolt: a to: b level: lv w: w frame: fr id: id on: c ctx: x [
	"recursive midpoint displacement with branching; re-seeded every 0.07s for flicker"
	| mid d n off |
	d := b - a. n := d y negated @ d x. n := n / ((n x squared + n y squared) sqrt max: 0.001).
	off := ((self rnd: id + (fr * 31)) - 0.5) * d r * 0.45.
	mid := (a + b) / 2 + (n * off).
	lv = 0
		ifTrue: [ self seg: a to: b w: w c: c ctx: x ]
		ifFalse: [ self bolt: a to: mid level: lv - 1 w: w frame: fr id: id * 2 on: c ctx: x.
			self bolt: mid to: b level: lv - 1 w: w frame: fr id: id * 2 + 1 on: c ctx: x.
			((self rnd: id + 5 + (fr * 17)) > 0.62 and: [ lv > 1 ]) ifTrue: [ | e | e := mid + (self rot: d * 0.55 by: ((self rnd: id + 9) - 0.5) * 1.4). self bolt: mid to: e level: lv - 2 w: w * 0.6 frame: fr id: id * 3 + 7 on: c ctx: x ] ]
]

{ #category : 'drawing' }
MKLightning >> drawOn: c at: t ctx: x [
	| lt fr k a b |
	(self visibleAt: t) ifFalse: [ ^ self ].
	lt := t - t0. (lt < 0 or: [ lt > dur ]) ifTrue: [ ^ self ].
	fr := (lt / 0.07) floor. k := 1 - (lt / dur).
	((fr \\ 3) = 2) ifTrue: [ k := k * 0.35 ].
	a := px@py + (st dx@st dy). b := a + len.
	"screen flash vignette"
	MKGfx poly: { 0@0. 1920@0. 1920@1080. 0@1080 } col: (Color white alpha: 0.18 * k * (1 - (lt / dur))) on: c.
	self bolt: a to: b level: depth w: 5 * k + 1 frame: fr id: 1 on: c ctx: { x at: 1. x at: 2. 1. 0. x at: 5. (x at: 6) * k. 0 }
]

{ #category : 'accessing' }
MKLightning >> rnd: i [
	| v |
	v := ((i * 12.9898) + (seed * 78.233)) sin * 43758.5453.
	^ v - v floor
]

{ #category : 'operations' }
MKLightning >> rot: v by: a [
	^ ((v x * a cos) - (v y * a sin))@((v x * a sin) + (v y * a cos))
]

{ #category : 'operations' }
MKLightning >> seg: a to: b w: w c: c ctx: x [
	MKGfx seg: ((x at: 1) + ((x at: 5) * a x))@((x at: 2) + ((x at: 5) * a y)) to: ((x at: 1) + ((x at: 5) * b x))@((x at: 2) + ((x at: 5) * b y)) w: w * 3.2 col: (col alpha: 0.18 * (x at: 6)) on: c.
	MKGfx seg: ((x at: 1) + ((x at: 5) * a x))@((x at: 2) + ((x at: 5) * a y)) to: ((x at: 1) + ((x at: 5) * b x))@((x at: 2) + ((x at: 5) * b y)) w: w col: (Color white alpha: (x at: 6)) on: c
]

{ #category : 'initialization' }
MKLightning >> setBolt: a to: b [
	px := a x. py := a y. col := Color r: 0.75 g: 0.85 b: 1. len := b - a. depth := 5. t0 := 0. dur := 1000. seed := 11
]

{ #category : 'operations' }
MKLightning >> strike: tt duration: d [
	t0 := tt. dur := d
]
