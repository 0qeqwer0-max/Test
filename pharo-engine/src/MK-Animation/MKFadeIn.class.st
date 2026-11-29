"
Fades in, optionally with shift and scale (Manim FadeIn).
"
Class {
	#name : 'MKFadeIn',
	#superclass : 'MKAnim',
	#instVars : [
		'shiftX',
		'shiftY',
		'scaleF'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKFadeIn >> apply: a at: t [
	"Manim FadeIn: starts at -shift, scaled by 'scale', fades 0 -> 1"
	mob st dop: mob st dop * a. mob st dx: mob st dx - (shiftX * (1 - a)). mob st dy: mob st dy - (shiftY * (1 - a)).
	mob st ds: mob st ds * (scaleF + ((1 - scaleF) * a))
]

{ #category : 'accessing' }
MKFadeIn >> scale: f [
	scaleF := f
]

{ #category : 'initialization' }
MKFadeIn >> setMob: m [
	super setMob: m. intro := true. shiftX := 0. shiftY := 0. scaleF := 1
]

{ #category : 'accessing' }
MKFadeIn >> shift: p [
	shiftX := p x. shiftY := p y
]
