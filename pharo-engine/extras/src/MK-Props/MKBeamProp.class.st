"
Light beam from above.
"
Class {
	#name : 'MKBeamProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKBeamProp >> paint: c lt: lt a: a pop: s [
	| gold |
	gold := Color r: 1.0 g: 0.86 b: 0.42.
	#( 190 130 80 ) doWithIndex: [:w :i |
		self poly: { { -30. 0 }. { 30. 0 }. { w. 940 }. { w negated. 940 } } col: (gold alpha: 0.06 * a * i) on: c ].
	0 to: 13 do: [:i | | y x |
		y := (((lt * 55) + (i * 71)) \\ 900).
		x := (((i * 53) \\ 300) - 150) * (y / 900) + (14 * ((lt * 1.3) + i) sin).
		self ell: x y: y w: 7 h: 7 col: (gold alpha: 0.7 * a) on: c ]
]
