"
SUnit tests for the rate function objects: lookup, reversal, composition, block curves and the merged MKRate curve set.
"
Class {
	#name : 'MKRateFunctionTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKRateFunctionTest >> testBlockRate [
	self assert: ((MKRateFunction from: [:t | t * 2 ]) value: 0.25) equals: 0.5
]

{ #category : 'tests' }
MKRateFunctionTest >> testComposed [
	| f |
	f := MKRateFunction linear then: (MKRateFunction from: [:t | t + 1 ]).
	self assert: (f value: 2) equals: 3
]

{ #category : 'tests' }
MKRateFunctionTest >> testFromAcceptsSymbolAndObject [
	| f |
	f := MKRateFunction from: #smooth:.
	self assert: (MKRateFunction from: f) == f.
	self assert: ((f value: 0.3) closeTo: (MKRate smooth: 0.3))
]

{ #category : 'tests' }
MKRateFunctionTest >> testMergedEasingsPresent [
	self assert: ((MKRate outBounce: 1) closeTo: 1).
	self assert: ((MKRate outCubic: 0.5) closeTo: 0.875).
	self assert: ((MKRate hash: 3) between: 0 and: 1)
]

{ #category : 'tests' }
MKRateFunctionTest >> testReversedEaseInBecomesEaseOut [
	| f |
	f := (MKRateFunction named: #inSine:) reversed.
	self assert: ((f value: 0.3) closeTo: 1 - (MKRate inSine: 0.7))
]

{ #category : 'tests' }
MKRateFunctionTest >> testUnknownNameRejected [
	self should: [ MKRateFunction named: #noSuchCurve: ] raise: Error
]
