"
Travelling wave displacement (Manim ApplyWave).
"
Class {
	#name : 'MKApplyWave',
	#superclass : 'MKAnim',
	#instVars : [
		'amp',
		'ripples',
		'tw'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'accessing' }
MKApplyWave >> amplitude: a [
	amp := a
]

{ #category : 'animation hooks' }
MKApplyWave >> apply: a at: t [
	"Manim ApplyWave: homotopy with time_width 1, amplitude 0.2u, wave_func smooth, run 2 (rate_func linear for the homotopy time here)"
	| b |
	b := mob bounds.
	mob leaves do: [:l | l st wave: { b left. b right. amp. a. tw. ripples } ]
]

{ #category : 'accessing' }
MKApplyWave >> ripples: n [
	ripples := n
]

{ #category : 'initialization' }
MKApplyWave >> setMob: m [
	super setMob: m. rate := #linear:. dur := 2. amp := 0.2 * 135. ripples := 1. tw := 1
]
