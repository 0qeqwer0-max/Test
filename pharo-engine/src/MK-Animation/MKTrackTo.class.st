"
Animates an MKTracker value between two numbers.
"
Class {
	#name : 'MKTrackTo',
	#superclass : 'MKAnim',
	#instVars : [
		'tracker',
		'from',
		'to'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'building' }
MKTrackTo class >> tracker: tr from: a to: b [
	| x |
	x := self on: nil. x setTracker: tr from: a to: b. ^ x
]

{ #category : 'animation hooks' }
MKTrackTo >> apply: a at: t [
	"ValueTracker.animate.set_value: value := from + (to - from) * rate(alpha); stays at 'to' afterwards"
	tracker value: from + ((to - from) * a)
]

{ #category : 'animation' }
MKTrackTo >> applyAt: t [
	t < start ifTrue: [ ^ self ].
	self apply: (self alphaAt: t) at: t
]

{ #category : 'initialization' }
MKTrackTo >> setTracker: tr from: a to: b [
	tracker := tr. from := a. to := b. mob := nil. start := 0. dur := 1. rate := #smooth:. intro := false. remove := false. lag := 0
]
