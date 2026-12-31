"
Lightning bolt flash prop (v3).
"
Class {
	#name : 'MKBoltProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKBoltProp >> paint: c lt: lt a: a pop: s [
	"flash + jagged bolt, 3 quick flickers"
	| fl pts |
	fl := (lt * 14) sin abs * (1 - (lt / 0.9 min: 1)).
	self ell: 0 y: 300 w: 900 * (1 + fl) h: 700 col: (Color r: 1.0 g: 0.95 b: 0.7 alpha: 0.18 * fl) on: c.
	fl > 0.15 ifTrue: [
		pts := { { 0. -400 }. { -50. -230 }. { 26. -180 }. { -64. -20 }. { 12. 20 }. { -44. 190 }. { 0. 290 } }.
		1 to: pts size - 1 do: [:i | | p q |
			p := pts at: i. q := pts at: i + 1.
			self line: p to: q w: 22 col: (Color r: 1.0 g: 0.85 b: 0.3 alpha: 0.4 * fl) on: c.
			self line: p to: q w: 7 col: (Color r: 1.0 g: 1.0 b: 0.92 alpha: fl) on: c ] ]
]
