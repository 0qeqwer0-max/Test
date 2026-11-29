"
Light source mobject: a radial glow with optional rays.
"
Class {
	#name : 'MKLight',
	#superclass : 'MKMob',
	#instVars : [
		'col',
		'rad',
		'rays',
		'spin',
		'pulse',
		't0'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKLight class >> at: p color: col radius: r rays: n [
	| m |
	m := self new. m setLight: col r: r rays: n. m at: p. ^ m
]

{ #category : 'drawing' }
MKLight >> drawOn: c at: t ctx: x [
	"Light rays (rotating wedges with fading length) + stacked radial glow, after the 'glow and light rays' idea from the shader-style effects list"
	| sx sy s a k |
	(self visibleAt: t) ifFalse: [ ^ self ].
	s := x at: 5. sx := (x at: 1) + (s * (px + st dx)). sy := (x at: 2) + (s * (py + st dy)).
	k := (x at: 6) * op * st dop. k <= 0.003 ifTrue: [ ^ self ].
	a := 1 + (pulse * ((t * 3) sin)).
	MKGfx glow: sx@sy r: rad * s * 1.2 * a col: col k: 0.55 * k on: c.
	1 to: rays do: [:i | | ang w r0 r1 |
		ang := (i * 2 * Float pi / rays) + (spin * t). w := 0.18 * (1 + (0.5 * ((i * 2.3) + (t * 2)) sin)). r0 := 0.15 * rad * s. r1 := rad * s * (1.0 + (0.35 * ((i * 1.7) + (t * 1.5)) sin)) * 1.3.
		MKGfx poly: { (sx + (ang cos * r0))@(sy + (ang sin * r0)). (sx + ((ang - w) cos * r1))@(sy + ((ang - w) sin * r1)). (sx + ((ang + w) cos * r1))@(sy + ((ang + w) sin * r1)) } col: (col alpha: 0.16 * k) on: c ].
	MKGfx glow: sx@sy r: rad * s * 0.35 col: Color white k: 0.9 * k on: c
]

{ #category : 'initialization' }
MKLight >> setLight: cc r: r rays: n [
	col := cc. rad := r. rays := n. spin := 0.35. pulse := 0.12. t0 := 0
]
