"
SUnit tests for MKPace (narration and typing durations) and MKStagger (delay distribution).
"
Class {
	#name : 'MKPaceTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKPaceTest >> testNarrationScalesWithWords [
	| a b |
	a := MKPace narration: 'one two three' wpm: 150.
	b := MKPace narration: 'one two three four five six' wpm: 150.
	self assert: b > a.
	self assert: (a closeTo: (3 / 2.5) + 0.4)
]

{ #category : 'tests' }
MKPaceTest >> testStaggerStartIsLinearRamp [
	| d |
	d := MKStagger delays: 4 from: #start amount: 3 ease: #linear:.
	self assert: d size equals: 4.
	self assert: (d first closeTo: 0).
	self assert: (d last closeTo: 3)
]

{ #category : 'tests' }
MKPaceTest >> testTypingSeconds [
	self assert: ((MKPace typing: 'abcdefghij' cps: 5) closeTo: 2)
]
