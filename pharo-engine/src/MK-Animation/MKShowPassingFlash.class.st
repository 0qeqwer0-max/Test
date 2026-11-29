"
A bright segment travels along the outline (Manim ShowPassingFlash).
"
Class {
	#name : 'MKShowPassingFlash',
	#superclass : 'MKAnim',
	#instVars : [
		'tw'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKShowPassingFlash >> apply: a at: t [
	"Manim _get_bounds: upper = a*(1+tw), lower = upper - tw, clipped to 0..1"
	| up lo |
	up := a * (1 + tw). lo := (up - tw) max: 0. up := up min: 1.
	mob leaves do: [:l | l st passing: { lo. up }. a >= 0.999 ifTrue: [ l st draw: 0 ] ]
]

{ #category : 'initialization' }
MKShowPassingFlash >> setMob: m [
	super setMob: m. rate := #linear:. dur := 1.6. tw := 0.1. intro := true. remove := true
]

{ #category : 'accessing' }
MKShowPassingFlash >> timeWidth: w [
	tw := w
]
