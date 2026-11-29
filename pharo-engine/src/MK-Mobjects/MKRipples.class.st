"
Expanding ring ripples mobject.
"
Class {
	#name : 'MKRipples',
	#superclass : 'MKMob',
	#instVars : [
		'n',
		'period',
		'maxR',
		'ratio',
		'col',
		't0'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKRipples class >> at: p color: col radius: r [
	| m |
	m := self new. m setRip: col r: r. m at: p. ^ m
]

{ #category : 'drawing' }
MKRipples >> drawOn: c at: t ctx: x [
	"multi-ring ripples: rings expand, exp falloff, perspective ratio"
	| s sx sy |
	(self visibleAt: t) ifFalse: [ ^ self ].
	s := x at: 5. sx := (x at: 1) + (s * (px + st dx)). sy := (x at: 2) + (s * (py + st dy)).
	1 to: n do: [:i | | ph r al pts |
		ph := ((t - t0) / period + (i / n)) \\ 1. r := maxR * s * ph. al := (-3.2 * ph) exp * (1 - ph) * (x at: 6) * op * 1.6.
		pts := (0 to: 48) collect: [:j | | an | an := j * Float pi * 2 / 48. (sx + (r * an cos))@(sy + (r * ratio * an sin)) ].
		1 to: 48 do: [:j | MKGfx seg: (pts at: j) to: (pts at: j + 1) w: 3.5 col: (col alpha: (al min: 1)) on: c ] ]
]

{ #category : 'initialization' }
MKRipples >> setRip: cc r: r [
	col := cc. maxR := r. n := 4. period := 3.2. ratio := 0.38. t0 := 0
]
