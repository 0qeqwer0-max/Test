"
Paradise prop: rays, swaying trees, river, sparkles.
"
Class {
	#name : 'MKParadiseProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKParadiseProp >> paint: c lt: lt a: a pop: s [
	| t gold |
	t := lt + (seed * 0.21).
	gold := Color r: 1.0 g: 0.93 b: 0.6.
	1 to: 7 do: [:i | self ell: 0 y: -150 w: i * 75 h: i * 75 col: (gold alpha: 0.05 * a) on: c ].
	0 to: 11 do: [:i | | ang a1 a2 |
		ang := (i * 30) degreesToRadians + (t * 0.15). a1 := ang - 0.07. a2 := ang + 0.07.
		self poly: { { 0. -150 }. { 250 * a1 cos. -150 + (250 * a1 sin) }. { 250 * a2 cos. -150 + (250 * a2 sin) } } col: (gold alpha: 0.10 * a) on: c ].
	self ell: 0 y: 14 w: 460 * s h: 110 col: ((Color r: 0.16 g: 0.5 b: 0.3) alpha: a) on: c.
	self ell: 70 y: 24 w: 320 h: 74 col: ((Color r: 0.25 g: 0.66 b: 0.38) alpha: a) on: c.
	self poly: ((-190 to: 190 by: 20) collect: [:x | { x. 34 + (5 * ((x / 40.0) + (t * 2)) sin) } ]) , ((190 to: -190 by: -20) collect: [:x | { x. 50 + (5 * ((x / 40.0) + (t * 2)) sin) } ]) col: ((Color r: 0.4 g: 0.75 b: 0.98) alpha: 0.9 * a) on: c.
	#( -120 125 ) doWithIndex: [:x :i | | sw |
		sw := 5 * ((t * 1.5) + i) sin.
		self poly: { { x - 7. 0 }. { x + 7. 0 }. { x + 6. -80 }. { x - 6. -80 } } col: ((Color r: 0.42 g: 0.27 b: 0.15) alpha: a) on: c.
		self ell: x + sw y: -120 w: 110 h: 84 col: ((Color r: 0.12 g: 0.5 b: 0.28) alpha: a) on: c.
		self ell: x + sw - 30 y: -98 w: 70 h: 56 col: ((Color r: 0.2 g: 0.62 b: 0.34) alpha: a) on: c.
		self ell: x + sw + 30 y: -98 w: 70 h: 56 col: ((Color r: 0.2 g: 0.62 b: 0.34) alpha: a) on: c ].
	0 to: 11 do: [:i | | tw x y |
		tw := 0.5 + (0.5 * ((t * 3) + (i * 1.9)) sin).
		x := -190 + ((i * 53) \\ 380). y := -250 + ((i * 41) \\ 150).
		self star: x y: y r: 4 + (11 * tw) col: (gold alpha: a * (0.4 + (0.6 * tw))) on: c ]
]
