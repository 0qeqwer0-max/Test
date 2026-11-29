"
Animated water-wave band mobject.
"
Class {
	#name : 'MKWaves',
	#superclass : 'MKMob',
	#instVars : [
		'layers',
		'w',
		'h',
		'col',
		'speed',
		'amp'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKWaves class >> w: w h: h color: col [
	| m |
	m := self new. m setWaves: w h: h col: col. ^ m
]

{ #category : 'drawing' }
MKWaves >> drawOn: c at: t ctx: x [
	"layered sine surface with parallax: back layers slower and fainter"
	| s sx sy |
	(self visibleAt: t) ifFalse: [ ^ self ].
	s := x at: 5. sx := (x at: 1) + (s * (px + st dx)). sy := (x at: 2) + (s * (py + st dy)).
	1 to: layers do: [:l | | pts y0 f |
		f := l / layers. y0 := sy + ((l - 1) * 14 * s).
		pts := OrderedCollection new.
		0 to: 40 do: [:i | | xx | xx := i / 40 * w. pts add: (sx + (xx * s))@(y0 + (s * amp * f * ((xx * 0.012 * (1 + (l * 0.3))) + (t * speed * (0.6 + f))) sin) + (s * amp * 0.4 * ((xx * 0.031) - (t * speed * f)) sin)) ].
		pts add: (sx + (w * s))@(sy + (h * s)). pts add: sx@(sy + (h * s)).
		MKGfx poly: pts asArray col: ((MKGfx mix: col with: (Color r: 0.02 g: 0.05 b: 0.15) k: (1 - f) * 0.7) alpha: (0.35 + (0.4 * f)) * (x at: 6) * op) on: c ]
]

{ #category : 'initialization' }
MKWaves >> setWaves: ww h: hh col: cc [
	w := ww. h := hh. col := cc. layers := 4. speed := 0.8. amp := 16
]
