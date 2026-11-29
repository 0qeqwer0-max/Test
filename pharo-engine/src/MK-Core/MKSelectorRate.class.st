"
A named curve: forwards value: to the class-side selector of MKRate (for example #smooth: or #outBounce:). Unknown selectors are rejected when the object is created.
"
Class {
	#name : 'MKSelectorRate',
	#superclass : 'MKRateFunction',
	#instVars : [
		'selector'
	],
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKSelectorRate class >> selector: aSymbol [
	| s |
	s := aSymbol asSymbol.
	(MKRate class canUnderstand: s) ifFalse: [ ^ self error: 'unknown rate function ', s ].
	^ self new setSelector: s
]

{ #category : 'accessing' }
MKSelectorRate >> selector [
	^ selector
]

{ #category : 'initialization' }
MKSelectorRate >> setSelector: aSymbol [
	selector := aSymbol
]

{ #category : 'evaluating' }
MKSelectorRate >> value: t [
	^ MKRate perform: selector with: t
]
