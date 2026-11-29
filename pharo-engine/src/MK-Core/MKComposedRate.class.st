"
Two rate functions in sequence: second value: (first value: t).
"
Class {
	#name : 'MKComposedRate',
	#superclass : 'MKRateFunction',
	#instVars : [
		'first',
		'second'
	],
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKComposedRate class >> first: a second: b [
	^ self new setFirst: a second: b
]

{ #category : 'initialization' }
MKComposedRate >> setFirst: a second: b [
	first := a. second := b
]

{ #category : 'evaluating' }
MKComposedRate >> value: t [
	^ second value: (first value: t)
]
