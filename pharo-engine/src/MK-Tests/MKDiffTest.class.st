"
SUnit tests for the token LCS used by the code diff animation (MKTimeline>>tokenLcs:with:).
"
Class {
	#name : 'MKDiffTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKDiffTest >> testIdenticalSequences [
	| r |
	r := MKTimeline new tokenLcs: #(1 2 3) with: #(1 2 3).
	self assert: r first equals: 3
]

{ #category : 'tests' }
MKDiffTest >> testInsertionKeepsOrder [
	| r |
	r := MKTimeline new tokenLcs: #(#a #b #c) with: #(#a #x #b #c).
	self assert: r first equals: 3.
	self assert: (r second at: 2) equals: 3
]

{ #category : 'tests' }
MKDiffTest >> testNoCommonTokens [
	| r |
	r := MKTimeline new tokenLcs: #(1 2) with: #(3 4).
	self assert: r first equals: 0
]
