"
Scales (balance) prop with a damped beam swing.
"
Class {
	#name : 'MKScaleProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKScaleProp >> paint: c lt: lt a: a pop: s [
	| th ex ey wood gold gray |
	th := -14 * (1 - ((-3 * lt) exp * (7 * lt) cos)).
	wood := (Color r: 0.55 g: 0.38 b: 0.2) alpha: a. gold := (Color r: 1.0 g: 0.82 b: 0.28) alpha: a. gray := (Color r: 0.5 g: 0.52 b: 0.58) alpha: a.
	1 to: 5 do: [:i | self ell: 0 y: -110 w: i * 90 h: i * 90 col: (gold alpha: 0.05 * a) on: c ].
	self ell: 0 y: 0 w: 170 h: 18 col: wood on: c.
	self poly: { { -7. 0 }. { 7. 0 }. { 5. -120 }. { -5. -120 } } col: wood on: c.
	ex := 120 * th degreesToRadians cos. ey := 120 * th degreesToRadians sin.
	self line: { ex negated. -120 - ey } to: { ex. -120 + ey } w: 9 col: wood on: c.
	self ell: 0 y: -120 w: 24 h: 24 col: gold on: c.
	{ -1. 1 } do: [:sd | | px py colr |
		px := sd * ex. py := -120 + (sd * ey).
		self line: { px. py } to: { px - 42. py + 72 } w: 2.5 col: wood on: c.
		self line: { px. py } to: { px + 42. py + 72 } w: 2.5 col: wood on: c.
		self ell: px y: py + 76 w: 104 h: 22 col: (sd < 0 ifTrue: [ gold ] ifFalse: [ gray ]) on: c ].
	self ell: ex negated y: -120 - ey + 52 - (4 * ((lt * 5) sin)) w: 40 h: 40 col: ((Color r: 1.0 g: 0.97 b: 0.75) alpha: a) on: c.
	self poly: { { ex + 22. -120 + ey + 70 }. { ex + 12. -120 + ey + 34 }. { ex + 44. -120 + ey + 30 }. { ex + 52. -120 + ey + 66 } } col: ((Color r: 0.3 g: 0.3 b: 0.36) alpha: a) on: c
]
