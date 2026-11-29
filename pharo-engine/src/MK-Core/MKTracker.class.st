"
A mutable number that animations (MKTrackTo) drive and updaters read; the Manim ValueTracker idea.
"
Class {
	#name : 'MKTracker',
	#superclass : 'Object',
	#instVars : [
		'base',
		'value'
	],
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKTracker class >> on: v [
	^ self new setBase: v
]

{ #category : 'accessing' }
MKTracker >> reset [
	value := base
]

{ #category : 'initialization' }
MKTracker >> setBase: v [
	base := v. value := v
]

{ #category : 'accessing' }
MKTracker >> value [
	^ value
]

{ #category : 'accessing' }
MKTracker >> value: v [
	value := v
]
