"
Smoke v2.
"
Class {
	#name : 'MKSmoke2Prop',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKSmoke2Prop >> paint: c lt: lt a: a pop: s [
	"smoke v2: bigger, denser layered puffs with a lit core and wind drift"
	0 to: 15 do: [:i | | ph x y r al |
		ph := ((lt * 0.22) + (i / 16.0)) \\ 1.
		y := -50 - (400 * ph). x := (38 * ((ph * 6) + (i * 2.1)) sin) + (ph * ph * 110).
		r := 60 + (170 * ph). al := (0.62 * (1 - ph) * ((ph * 5) min: 1)) * a.
		self ell: x y: y w: r h: r * 0.8 col: (Color r: 0.2 g: 0.17 b: 0.19 alpha: al) on: c.
		self ell: x - 8 y: y - 8 w: r * 0.62 h: r * 0.5 col: (Color r: 0.42 g: 0.32 b: 0.3 alpha: al * 0.8) on: c ]
]
