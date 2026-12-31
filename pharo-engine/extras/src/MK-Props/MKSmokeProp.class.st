"
Smoke puffs prop (v3).
"
Class {
	#name : 'MKSmokeProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKSmokeProp >> paint: c lt: lt a: a pop: s [
	"looping modulo puffs: each puff rises, grows and fades; phase = (t*rate + i/n) mod 1"
	0 to: 13 do: [:i | | ph x y r al |
		ph := ((lt * 0.28) + (i / 14.0)) \\ 1.
		y := -40 - (330 * ph). x := (30 * ((ph * 7) + (i * 2.1)) sin) + (ph * 40).
		r := 34 + (95 * ph). al := (0.34 * (1 - ph) * (ph * 6 min: 1)) * a.
		self ell: x y: y w: r h: r * 0.85 col: (Color r: 0.42 g: 0.4 b: 0.42 alpha: al) on: c.
		self ell: x - 6 y: y - 5 w: r * 0.6 h: r * 0.5 col: (Color r: 0.6 g: 0.58 b: 0.6 alpha: al * 0.6) on: c ]
]
