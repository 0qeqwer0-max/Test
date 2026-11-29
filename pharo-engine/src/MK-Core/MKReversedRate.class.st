"
Mirrors another rate function: 1 - f(1 - t). Turns an ease-in into the matching ease-out.
"
Class {
	#name : 'MKReversedRate',
	#superclass : 'MKRateFunction',
	#instVars : [
		'base'
	],
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKReversedRate class >> on: aRateFunction [
	^ self new setBase: aRateFunction
]

{ #category : 'initialization' }
MKReversedRate >> setBase: aRateFunction [
	base := aRateFunction
]

{ #category : 'evaluating' }
MKReversedRate >> value: t [
	^ 1 - (base value: 1 - t)
]
