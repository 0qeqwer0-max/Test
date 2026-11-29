"
Moves points through a vector field over time (Manim PhaseFlow idea).
"
Class {
	#name : 'MKPhaseFlow',
	#superclass : 'MKAnim',
	#instVars : [
		'field',
		'virtual'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKPhaseFlow >> apply: a at: t [
	| p n h |
	p := mob pos. n := (a * virtual * 60) ceiling max: 1. h := a * virtual / n.
	n timesRepeat: [ p := p + ((field value: p) * h) ].
	mob st dx: mob st dx + (p x - mob x). mob st dy: mob st dy + (p y - mob y)
]

{ #category : 'operations' }
MKPhaseFlow >> field: blk virtual: v [
	"Manim PhaseFlow: p <- p + dt * vector_function(p), integrated here in Euler steps of 1/60 s from the start (stateless, so random access is safe)"
	field := blk. virtual := v
]
