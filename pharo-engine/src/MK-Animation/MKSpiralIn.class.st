"
Pieces spiral in to place (Manim SpiralIn).
"
Class {
	#name : 'MKSpiralIn',
	#superclass : 'MKAnim',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKSpiralIn >> apply: a at: t [
	self eachLeaf: [:l :k | | ang rad |
		ang := (1 - k) * 4.5. rad := (1 - k) * 220.
		l st dx: (rad * ang cos). l st dy: (rad * ang sin). l st ds: k. l st drot: (1 - k) * -4. l st dop: k ] alpha: a
]

{ #category : 'initialization' }
MKSpiralIn >> setMob: m [
	super setMob: m. intro := true. dur := 1.8
]
