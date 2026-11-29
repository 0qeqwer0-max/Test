"
Bubble with a false check mark.
"
Class {
	#name : 'MKCheckProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKCheckProp >> paint: c lt: lt a: a pop: s [
	| g |
	g := 1 + (0.04 * ((lt * 3) sin)).
	self ell: 40 y: 70 w: 14 h: 14 col: (Color white alpha: 0.85 * a) on: c.
	self ell: 18 y: 100 w: 9 h: 9 col: (Color white alpha: 0.85 * a) on: c.
	self ell: 0 y: 0 w: 150 * g h: 112 * g col: (Color white alpha: 0.92 * a) on: c.
	self line: { -28. 4 } to: { -8. 26 } w: 13 col: ((Color r: 0.15 g: 0.62 b: 0.3) alpha: a) on: c.
	self line: { -8. 26 } to: { 32. -24 } w: 13 col: ((Color r: 0.15 g: 0.62 b: 0.3) alpha: a) on: c
]
