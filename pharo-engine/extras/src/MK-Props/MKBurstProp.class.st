"
Burst of particles.
"
Class {
	#name : 'MKBurstProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKBurstProp >> drawOn: c t: t [
	| lt u pts k |
	(t < t0 or: [ t > t1 ]) ifTrue: [ ^ self ].
	lt := t - t0. u := lt / (t1 - t0).
	k := (MKRate outBack: ((lt / 0.3) min: 1)) * (1 - (MKRate inSine: ((u - 0.5 max: 0) * 2))).
	pts := OrderedCollection new.
	0 to: 19 do: [:i | | ang r | ang := i * 0.31416. r := (i even ifTrue: [ 120 ] ifFalse: [ 58 ]) * k. pts add: { ang cos * r. ang sin * r } ].
	self poly: pts asArray col: (Color r: 1.0 g: 0.55 b: 0.1 alpha: 0.95) on: c.
	pts := OrderedCollection new.
	0 to: 19 do: [:i | | ang r | ang := i * 0.31416. r := (i even ifTrue: [ 86 ] ifFalse: [ 40 ]) * k. pts add: { ang cos * r. ang sin * r } ].
	self poly: pts asArray col: (Color r: 1.0 g: 0.9 b: 0.4) on: c.
	0 to: 11 do: [:i | | ang r0 r1 |
		ang := (i * 0.5236) + 0.26. r0 := 135 * k. r1 := (135 + (90 * (MKRate outCubic: ((lt / 0.5) min: 1)))) * k.
		self line: { ang cos * r0. ang sin * r0 } to: { ang cos * r1. ang sin * r1 } w: 7 col: (Color r: 1.0 g: 0.8 b: 0.3 alpha: (1 - u)) on: c ]
]
