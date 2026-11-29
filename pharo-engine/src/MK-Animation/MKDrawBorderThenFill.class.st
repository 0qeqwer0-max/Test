"
Draws the border, then fills (Manim DrawBorderThenFill).
"
Class {
	#name : 'MKDrawBorderThenFill',
	#superclass : 'MKAnim',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKDrawBorderThenFill >> apply: a at: t [
	"Manim creation.py: run_time 2, rate double_smooth, first half outline, second half fill"
	self eachLeaf: [:l :k | l st draw: (k * 2 min: 1). l st fillK: ((k * 2) - 1 max: 0) ] alpha: a
]

{ #category : 'initialization' }
MKDrawBorderThenFill >> setMob: m [
	super setMob: m. intro := true. rate := #doubleSmooth:. dur := 2
]
