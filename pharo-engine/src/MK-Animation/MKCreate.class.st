"
Draws a mobject outline progressively (Manim Create).
"
Class {
	#name : 'MKCreate',
	#superclass : 'MKAnim',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKCreate >> apply: a at: t [
	self eachLeaf: [:l :k | l st draw: k. l st fillK: k ] alpha: a
]

{ #category : 'initialization' }
MKCreate >> setMob: m [
	super setMob: m. intro := true
]
