"
Branching bolt v2 with screen flash.
"
Class {
	#name : 'MKBolt2Prop',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'operations' }
MKBolt2Prop >> bolt: x0 y: y0 to: y1 seed: sd depth: d fl: fl on: c [
	| x y n prev |
	n := 8. x := x0. y := y0. prev := { x. y }.
	1 to: n do: [:i | | nx ny |
		ny := y0 + ((y1 - y0) * (i / n)). nx := x0 + (((MKRate hash: sd + (i * 3.7)) - 0.5) * 120 * (1 - (i / (n * 1.5)))).
		self line: prev to: { nx. ny } w: 20 / d col: (Color r: 1.0 g: 0.85 b: 0.3 alpha: 0.35 * fl) on: c.
		self line: prev to: { nx. ny } w: 6 / d col: (Color r: 1.0 g: 1.0 b: 0.93 alpha: fl) on: c.
		(d = 1 and: [ i = 3 or: [ i = 5 ] ]) ifTrue: [ self bolt: nx y: ny to: ny + 210 seed: sd + (i * 11) + (i = 3 ifTrue: [ 0 ] ifFalse: [ 25 ]) depth: 2.4 fl: fl * 0.8 on: c ].
		prev := { nx. ny } ]
]

{ #category : 'drawing' }
MKBolt2Prop >> paint: c lt: lt a: a pop: s [
	| fl ep |
	fl := ((lt * 14) sin abs * (1 - ((lt / 0.9) min: 1))) max: 0.
	ep := (lt * 14) floor.
	self poly: { { -2500. -1200 }. { 2500. -1200 }. { 2500. 1500 }. { -2500. 1500 } } col: (Color r: 1.0 g: 0.96 b: 0.8 alpha: 0.26 * fl) on: c.
	fl > 0.15 ifTrue: [ self bolt: 0 y: 0 to: 640 seed: ep depth: 1 fl: fl on: c ]
]
