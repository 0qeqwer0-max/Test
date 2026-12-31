"
Question marks popping up in a staggered chain.
"
Class {
	#name : 'MKQuestProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'operations' }
MKQuestProp >> markAt: x y: y k: k lt: lt a: a on: c [
	| bob col u |
	u := (((lt - (k * 0.35)) / 0.5) min: 1) max: 0.
	u = 0 ifTrue: [ ^ self ].
	bob := 8 * ((lt * 2) + (k * 1.7)) sin.
	col := (Color r: 1.0 g: 0.82 b: 0.3) alpha: a * u.
	self cubicDots: { { x - 34. y + bob - 84 }. { x - 34. y + bob - 132 }. { x + 34. y + bob - 132 }. { x + 34. y + bob - 84 } } r: 10 col: col on: c.
	self cubicDots: { { x + 34. y + bob - 84 }. { x + 34. y + bob - 54 }. { x. y + bob - 52 }. { x. y + bob - 28 } } r: 10 col: col on: c.
	self ell: x y: y + bob w: 24 h: 24 col: col on: c
]

{ #category : 'drawing' }
MKQuestProp >> paint: c lt: lt a: a pop: s [
	| gold |
	gold := Color r: 1.0 g: 0.82 b: 0.3.
	1 to: 4 do: [:i | self ell: 0 y: -80 w: i * 130 h: i * 90 col: (gold alpha: 0.04 * a) on: c ].
	self markAt: 0 y: 0 k: 0 lt: lt a: a on: c.
	self markAt: -190 y: 50 k: 1 lt: lt a: a * 0.8 on: c.
	self markAt: 190 y: 40 k: 2 lt: lt a: a * 0.8 on: c
]
