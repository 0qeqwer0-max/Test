"
Phase-shifted ring ripples.
"
Class {
	#name : 'MKRippleProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'operations' }
MKRippleProp >> ellRing: cx y: cy w: w h: h col: col on: c [
	self ell: cx y: cy w: w h: h col: col on: c.
	self ell: cx y: cy w: w - 7 h: h - 2 col: (Color r: 0.03 g: 0.05 b: 0.11 alpha: ((col alpha * 1.4) min: 1)) on: c
]

{ #category : 'drawing' }
MKRippleProp >> paint: c lt: lt a: a pop: s [
	"concentric rings expanding on the ground, phase shifted sine envelopes"
	0 to: 4 do: [:i | | ph |
		ph := ((lt * 0.45) + (i / 5.0)) \\ 1.
		self ellRing: 0 y: 0 w: 60 + (360 * ph) h: (60 + (360 * ph)) * 0.22 col: (Color r: 1.0 g: 0.88 b: 0.5 alpha: 0.7 * (1 - ph) * a) on: c ]
]
