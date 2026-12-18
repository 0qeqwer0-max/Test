"
Keyframe animation on one property (opacity, position, scale, camera). Keys are {time. {values}} lists; one MKKeys per mobject and property.
"
Class {
	#name : 'MKKeys',
	#superclass : 'MKAnim',
	#instVars : [
		'keys',
		'kind'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation' }
MKKeys >> applyAt: t [
	"keyframes {time. valueArray}, smooth easing between keys (Motion Canvas tweens selection progress the same way); kinds: opacity, scale, position, camera"
	| v a b i u |
	keys isEmpty ifTrue: [ ^ self ].
	t <= keys first first ifTrue: [ v := keys first last ]
	ifFalse: [ t >= keys last first ifTrue: [ v := keys last last ]
		ifFalse: [ i := 1. [ (keys at: i + 1) first <= t ] whileTrue: [ i := i + 1 ].
			a := keys at: i. b := keys at: i + 1. u := MKRate smooth: (t - a first) / ((b first - a first) max: 0.0001).
			v := (1 to: a last size) collect: [:k | ((a last at: k) + (((b last at: k) - (a last at: k)) * u)) ] ] ].
	kind = #opacity ifTrue: [ mob st dop: mob st dop * (v at: 1) ].
	kind = #scale ifTrue: [ mob st ds: mob st ds * (v at: 1) ].
	kind = #position ifTrue: [ mob st dx: mob st dx + ((v at: 1) - mob x). mob st dy: mob st dy + ((v at: 2) - mob y) ].
	kind = #camera ifTrue: [ mob st ds: (v at: 1). mob st dx: (v at: 2) - 960. mob st dy: (v at: 3) - 540 ]
]

{ #category : 'operations' }
MKKeys >> keys: k kind: kk [
	keys := k asOrderedCollection. kind := kk
]

{ #category : 'initialization' }
MKKeys >> setMob: m [
	super setMob: m. keys := OrderedCollection new. kind := #opacity. dur := 100000. start := 0
]
