"
Grows a mobject from a point or its centre (Manim GrowFromCenter).
"
Class {
	#name : 'MKGrow',
	#superclass : 'MKAnim',
	#instVars : [
		'fx',
		'fy'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKGrow >> apply: a at: t [
	"Manim GrowFromPoint/GrowFromCenter: every leaf scales from the point (group centre by default); leaves lag via lag_ratio"
	| pc |
	pc := (fx = 0 and: [ fy = 0 ]) ifTrue: [ mob isGroup ifTrue: [ mob center - mob pos ] ifFalse: [ nil ] ] ifFalse: [ (fx@fy) - mob pos ].
	self eachLeaf: [:l :k |
		l st ds: l st ds * k.
		(pc notNil and: [ l ~~ mob ]) ifTrue: [ l st dx: l st dx + ((pc x - l x) * (1 - k)). l st dy: l st dy + ((pc y - l y) * (1 - k)) ] ] alpha: a
]

{ #category : 'accessing' }
MKGrow >> from: p [
	fx := p x. fy := p y
]

{ #category : 'initialization' }
MKGrow >> setMob: m [
	super setMob: m. intro := true. fx := 0. fy := 0
]
