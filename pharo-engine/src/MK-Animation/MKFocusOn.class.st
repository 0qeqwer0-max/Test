"
Dims the frame and shrinks a spotlight onto a point (Manim FocusOn).
"
Class {
	#name : 'MKFocusOn',
	#superclass : 'MKAnim',
	#instVars : [
		'opacity',
		'color'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'drawing hooks' }
MKFocusOn >> overlayOn: c at: t [
	"Manim FocusOn: a huge grey dot (opacity 0.2) shrinks to radius 0 on the focus point, run_time 2"
	| a p r |
	t < start ifTrue: [ ^ self ].
	a := self alphaAt: t.
	a >= 1 ifTrue: [ ^ self ].
	p := mob center. r := 1500 * (1 - a).
	MKGfx disc: p r: r col: (color alpha: opacity * a) on: c
]

{ #category : 'initialization' }
MKFocusOn >> setMob: m [
	super setMob: m. rate := #smooth:. dur := 2. opacity := 0.2. color := Color gray
]
