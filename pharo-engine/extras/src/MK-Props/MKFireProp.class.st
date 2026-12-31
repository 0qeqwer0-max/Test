"
Fire prop with flame tongues, flicker and embers.
"
Class {
	#name : 'MKFireProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKFireProp >> paint: c lt: lt a: a pop: s [
	| t cols ks |
	t := lt + (seed * 0.37).
	1 to: 6 do: [:i | self ell: 0 y: -70 w: 150 + (i * 60) h: 120 + (i * 50) col: ((Color r: 1.0 g: 0.45 b: 0.1) alpha: 0.05 * a) on: c ].
	self ell: 0 y: 4 w: 250 * s h: 26 col: ((Color r: 0.22 g: 0.1 b: 0.07) alpha: a) on: c.
	cols := { Color r: 0.85 g: 0.15 b: 0.08. Color r: 1.0 g: 0.5 b: 0.08. Color r: 1.0 g: 0.85 b: 0.3. Color r: 1.0 g: 0.97 b: 0.75 }.
	ks := #( 1.0 0.78 0.55 0.32 ).
	1 to: 4 do: [:l | | col |
		col := (cols at: l) alpha: a.
		0 to: 6 do: [:i | | env h sw |
			env := 1 - (((i - 3) abs) / 4.0).
			h := (50 + (105 * env)) * (0.78 + (0.24 * ((t * (5 + (i * 1.3))) + (i * 2)) sin)) * (ks at: l) * s.
			sw := 16 * ((t * 3) + (i * 1.7)) sin * (ks at: l).
			self tongue: -100 + (i * 33) h: h w: 50 * (ks at: l) + 14 sway: sw col: col on: c ] ].
	0 to: 13 do: [:i | | u x y r |
		u := ((t * 0.55) + (i / 14.0)) \\ 1.
		x := -90 + ((i * 37) \\ 180) + (18 * ((t * 2) + i) sin).
		y := (u * 300) negated - 40.
		r := (4.5 * (1 - u)) + 1.2.
		self ell: x y: y w: r * 2 h: r * 2 col: ((Color r: 1.0 g: 0.82 b: 0.3) alpha: (1 - u) * a) on: c ]
]

{ #category : 'operations' }
MKFireProp >> tongue: x h: h w: w sway: sw col: col on: c [
	self fillWith: col on: c path: [:b |
		b absolute; moveTo: (self pt: x - (w / 2) y: 0).
		b curveVia: (self pt: x - (w / 2) - 4 y: h negated * 0.45) and: (self pt: x + (sw * 0.5) y: h negated * 0.7) to: (self pt: x + sw y: h negated).
		b curveVia: (self pt: x + (sw * 0.4) + 8 y: h negated * 0.6) and: (self pt: x + (w / 2) + 4 y: h negated * 0.4) to: (self pt: x + (w / 2) y: 0).
		b close ]
]
