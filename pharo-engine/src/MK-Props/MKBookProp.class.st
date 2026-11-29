"
Book descending with a bounce (revelation).
"
Class {
	#name : 'MKBookProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKBookProp >> paint: c lt: lt a: a pop: s [
	| u yo gold cream bob |
	gold := Color r: 1.0 g: 0.85 b: 0.4. cream := Color r: 0.98 g: 0.95 b: 0.82.
	u := (lt / 1.3) min: 1. yo := -260 * (1 - (MKRate outBounce: u)).
	bob := 6 * (lt * 2.2) sin.
	1 to: 5 do: [:i | self ell: 0 y: yo + bob w: i * 70 h: i * 46 col: (gold alpha: 0.08 * a) on: c ].
	0 to: 9 do: [:i | | ang |
		ang := (i * 0.628) + (lt * 0.5).
		self line: { (ang cos * 70). yo + bob + (ang sin * 40) } to: { (ang cos * 190). yo + bob + (ang sin * 110) } w: 3 col: (gold alpha: 0.2 * a) on: c ].
	self poly: { { -78. yo + bob - 4 }. { 78. yo + bob - 4 }. { 82. yo + bob + 50 }. { -82. yo + bob + 50 } } col: ((Color r: 0.13 g: 0.38 b: 0.3) alpha: a) on: c.
	self poly: { { 0. yo + bob - 6 }. { -70. yo + bob - 22 }. { -72. yo + bob + 36 }. { 0. yo + bob + 48 } } col: (cream alpha: a) on: c.
	self poly: { { 0. yo + bob - 6 }. { 70. yo + bob - 22 }. { 72. yo + bob + 36 }. { 0. yo + bob + 48 } } col: ((Color r: 0.94 g: 0.9 b: 0.74) alpha: a) on: c.
	1 to: 4 do: [:i |
		self line: { -60. yo + bob - 8 + (i * 10) } to: { -12. yo + bob - 1 + (i * 10) } w: 2.5 col: (gold alpha: 0.9 * a) on: c.
		self line: { 12. yo + bob - 1 + (i * 10) } to: { 60. yo + bob - 8 + (i * 10) } w: 2.5 col: (gold alpha: 0.9 * a) on: c ]
]
