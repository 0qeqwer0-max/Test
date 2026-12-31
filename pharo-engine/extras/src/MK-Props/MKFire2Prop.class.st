"
Fire v2 with heat ramp and embers.
"
Class {
	#name : 'MKFire2Prop',
	#superclass : 'MKFireProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKFire2Prop >> paint: c lt: lt a: a pop: s [
	"fire v2: heat colour ramp (dark red -> red -> orange -> yellow -> pale) + modulo-phase embers"
	| ramp ks t |
	t := lt + (seed * 0.37).
	1 to: 6 do: [:i | self ell: 0 y: -70 w: 150 + (i * 64) h: 120 + (i * 54) col: ((Color r: 1.0 g: 0.4 b: 0.08) alpha: 0.05 * a) on: c ].
	self ell: 0 y: 4 w: 270 * s h: 28 col: ((Color r: 0.2 g: 0.09 b: 0.06) alpha: a) on: c.
	ramp := { Color r: 0.45 g: 0.04 b: 0.04. Color r: 0.85 g: 0.13 b: 0.06. Color r: 1.0 g: 0.42 b: 0.07. Color r: 1.0 g: 0.72 b: 0.18. Color r: 1.0 g: 0.9 b: 0.5. Color r: 1.0 g: 0.98 b: 0.85 }.
	ks := #( 1.0 0.88 0.72 0.55 0.38 0.22 ).
	1 to: 6 do: [:l | | col |
		col := (ramp at: l) alpha: a.
		0 to: 8 do: [:i | | env h sw f |
			env := 1 - (((i - 4) abs) / 5.5).
			f := 0.72 + (0.2 * ((t * (4.6 + (i * 1.1))) + (i * 2.3)) sin) + (0.1 * ((t * 11) + (i * 5)) sin).
			h := (60 + (125 * env)) * f * (ks at: l) * s.
			sw := 18 * ((t * 2.7) + (i * 1.7)) sin * (ks at: l).
			self tongue: -128 + (i * 32) h: h w: (50 * (ks at: l)) + 16 sway: sw col: col on: c ] ].
	0 to: 25 do: [:i | | ph x y sz u col |
		ph := ((t * (0.35 + (0.2 * (MKRate hash: i)))) + (MKRate hash: i + 40)) \\ 1.
		u := 1 - ph.
		x := (((MKRate hash: i + 9) - 0.5) * 190 * s) + (26 * ((ph * 9) + (i * 1.3)) sin) + (ph * 30).
		y := -30 - (430 * (MKRate outQuad: ph) * s).
		sz := 3 + (7 * u * (MKRate hash: i + 3)).
		col := u > 0.6 ifTrue: [ Color r: 1.0 g: 0.9 b: 0.45 ] ifFalse: [ u > 0.3 ifTrue: [ Color r: 1.0 g: 0.5 b: 0.1 ] ifFalse: [ Color r: 0.85 g: 0.18 b: 0.08 ] ].
		self ell: x y: y w: sz h: sz col: (col alpha: ((u * 1.6) min: 1) * a) on: c ]
]
