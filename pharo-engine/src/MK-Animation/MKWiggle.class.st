"
Rotation wiggle (Manim Wiggle).
"
Class {
	#name : 'MKWiggle',
	#superclass : 'MKAnim',
	#instVars : [
		'nWiggles'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKWiggle >> apply: a at: t [
	"Manim Wiggle: scale 1.1 via there_and_back, rotation 0.01*TAU * wiggle(alpha, n_wiggles)"
	mob st ds: mob st ds * (1 + (0.1 * (MKRate thereAndBack: a))).
	mob st drot: mob st drot + (0.01 * 2 * Float pi * (MKRate thereAndBack: a) * (nWiggles * Float pi * a) sin)
]

{ #category : 'initialization' }
MKWiggle >> setMob: m [
	super setMob: m. rate := #linear:. dur := 2. nWiggles := 6
]

{ #category : 'accessing' }
MKWiggle >> wiggles: n [
	nWiggles := n
]
