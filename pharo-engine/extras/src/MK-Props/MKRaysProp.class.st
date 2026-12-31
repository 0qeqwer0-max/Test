"
God rays with flash ring.
"
Class {
	#name : 'MKRaysProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKRaysProp >> paint: c lt: lt a: a pop: s [
	"god rays: rotating wedges + stacked halo + a one-off expanding flash ring at birth"
	| gold fp |
	gold := Color r: 1.0 g: 0.86 b: 0.42.
	1 to: 6 do: [:i | self ell: 0 y: 0 w: i * 70 h: i * 70 col: (gold alpha: 0.07 * a) on: c ].
	0 to: 15 do: [:i | | ang len wd |
		ang := (i * 0.3927) + (lt * 0.22).
		len := (190 + (70 * ((lt * 1.7) + (i * 1.9)) sin)) * (0.55 + (0.45 * (MKRate outCubic: ((lt / 0.8) min: 1)))).
		wd := 0.055 + (0.02 * ((lt * 2.3) + i) sin).
		self poly: { { 0. 0 }. { (ang - wd) cos * len. (ang - wd) sin * len }. { (ang + wd) cos * len. (ang + wd) sin * len } } col: (gold alpha: 0.2 * a) on: c ].
	fp := lt / 0.7.
	fp < 1 ifTrue: [ | r |
		r := 240 * (MKRate outCubic: fp).
		self ell: 0 y: 0 w: r * 2 h: r * 2 col: (Color white alpha: 0.5 * (1 - fp)) on: c.
		self ell: 0 y: 0 w: (r * 2) - 14 h: (r * 2) - 14 col: (Color r: 0.03 g: 0.05 b: 0.11 alpha: 0.5 * (1 - fp)) on: c ]
]
