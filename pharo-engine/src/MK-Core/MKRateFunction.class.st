"
Abstract rate function object: maps progress 0..1 to eased progress through value:. Subclasses: MKSelectorRate (a named curve of MKRate), MKReversedRate, MKComposedRate, MKBlockRate. Get one with MKRateFunction named: #smooth: or from: (a symbol, a block or another rate function). Combine with reversed and then:.
"
Class {
	#name : 'MKRateFunction',
	#superclass : 'Object',
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'instance creation' }
MKRateFunction class >> from: aSymbolOrFunction [
	"accepts a selector symbol (#smooth:), a one-argument block or a rate function"
	(aSymbolOrFunction isKindOf: MKRateFunction) ifTrue: [ ^ aSymbolOrFunction ].
	aSymbolOrFunction isSymbol ifTrue: [ ^ self named: aSymbolOrFunction ].
	^ MKBlockRate block: aSymbolOrFunction
]

{ #category : 'instance creation' }
MKRateFunction class >> linear [
	^ self named: #linear:
]

{ #category : 'instance creation' }
MKRateFunction class >> named: aSelector [
	^ MKSelectorRate selector: aSelector
]

{ #category : 'instance creation' }
MKRateFunction class >> smooth [
	^ self named: #smooth:
]

{ #category : 'combining' }
MKRateFunction >> reversed [
	^ MKReversedRate on: self
]

{ #category : 'combining' }
MKRateFunction >> then: another [
	"apply me first, then another rate function to my result"
	^ MKComposedRate first: self second: (MKRateFunction from: another)
]

{ #category : 'evaluating' }
MKRateFunction >> value: t [
	^ self subclassResponsibility
]
