"
A rate function defined by a one-argument block, for custom curves.
"
Class {
	#name : 'MKBlockRate',
	#superclass : 'MKRateFunction',
	#instVars : [
		'block'
	],
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKBlockRate class >> block: aBlock [
	^ self new setBlock: aBlock
]

{ #category : 'initialization' }
MKBlockRate >> setBlock: aBlock [
	block := aBlock
]

{ #category : 'evaluating' }
MKBlockRate >> value: t [
	^ block value: t
]
