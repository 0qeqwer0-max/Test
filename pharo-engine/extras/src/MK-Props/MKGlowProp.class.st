"
Heart glow prop.
"
Class {
	#name : 'MKGlowProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKGlowProp >> paint: c lt: lt a: a pop: s [
	| gold pulse |
	gold := Color r: 1.0 g: 0.85 b: 0.4.
	pulse := 1 + (0.1 * ((lt * 4) sin)).
	1 to: 6 do: [:i | self ell: 0 y: 0 w: i * 44 * pulse h: i * 44 * pulse col: (gold alpha: 0.075 * a) on: c ].
	0 to: 7 do: [:i | | ang r |
		ang := (i * 0.785) + (lt * 0.6). r := 80 + (14 * ((lt * 3) + i) sin).
		self star: (ang cos * r) y: (ang sin * r) r: 8 col: (Color r: 1 g: 0.95 b: 0.7 alpha: 0.9 * a) on: c ]
]
