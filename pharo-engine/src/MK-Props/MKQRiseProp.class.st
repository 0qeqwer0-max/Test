"
Question marks rising from a head.
"
Class {
	#name : 'MKQRiseProp',
	#superclass : 'MKProp',
	#instVars : [
		'births',
		'rise'
	],
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'accessing' }
MKQRiseProp >> births: b [
	births := b
]

{ #category : 'drawing' }
MKQRiseProp >> drawOn: c t: t [
	| lt |
	(t < t0 or: [ t > t1 ]) ifTrue: [ ^ self ].
	lt := t - t0.
	births doWithIndex: [:b :i | | age u k bx by col |
		age := lt - b.
		(age > 0 and: [ age < 3.8 ]) ifTrue: [
			u := age / 3.8. k := (0.55 + (0.75 * u)) * (0.2 + (0.8 * (MKRate outElastic: ((age / 0.7) min: 1)))).
			bx := ((i - 2) * 46) + (28 * ((age * 2.2) + i) sin). by := -230 * u * (rise ifNil: [ 1 ]).
			col := (Color r: 1.0 g: 0.82 b: 0.3) alpha: ((age / 0.3) min: 1) * ((1 - u) * 1.6 min: 1).
			self cubicDots: { { bx - (34 * k). by - (84 * k) }. { bx - (34 * k). by - (132 * k) }. { bx + (34 * k). by - (132 * k) }. { bx + (34 * k). by - (84 * k) } } r: 9 * k col: col on: c.
			self cubicDots: { { bx + (34 * k). by - (84 * k) }. { bx + (34 * k). by - (54 * k) }. { bx. by - (52 * k) }. { bx. by - (28 * k) } } r: 9 * k col: col on: c.
			self ell: bx y: by w: 22 * k h: 22 * k col: col on: c ] ]
]

{ #category : 'accessing' }
MKQRiseProp >> rise: r [
	rise := r
]
