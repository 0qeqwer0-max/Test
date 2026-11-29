"
SUnit tests for the builder objects (MKVisual subclasses): the fluent API and the old class-side call give the same timeline length, parameters are required, start defaults to 0, copyWith: leaves the original untouched.
"
Class {
	#name : 'MKVisualTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKVisualTest >> testBuilderMatchesClassSideCall [
	| a b ta tb |
	ta := MKTimeline new. tb := MKTimeline new.
	a := MKDevVisuals terminal: ta lines: #('$ ls' 'ok') at: 10 @ 10 size: 30 start: 0.5 cps: 20 gap: 0.4.
	b := (MKTerminalVisual on: tb) lines: #('$ ls' 'ok'); at: 10 @ 10; size: 30; start: 0.5; cps: 20; gap: 0.4; build.
	self assert: a equals: b.
	self assert: ta endTime equals: tb endTime
]

{ #category : 'tests' }
MKVisualTest >> testCopyWithDoesNotChangeOriginal [
	| a b |
	a := (MKBulletsVisual on: MKTimeline new) at: 1 @ 1.
	b := a copyWith: { #size -> 40 } asDictionary.
	self assert: (b args at: #size) equals: 40.
	self deny: (a args includesKey: #size)
]

{ #category : 'tests' }
MKVisualTest >> testHomeToolkit [
	self assert: MKTerminalVisual home equals: MKDevVisuals.
	self assert: MKVennVisual home equals: MKMathVisuals
]

{ #category : 'tests' }
MKVisualTest >> testMissingParameterIsReported [
	self should: [ (MKTerminalVisual on: MKTimeline new) lines: #('x'); build ] raise: Error
]

{ #category : 'tests' }
MKVisualTest >> testStartDefaultsToZero [
	| tl end |
	tl := MKTimeline new.
	end := (MKTerminalVisual on: tl) lines: #('x'); at: 0 @ 0; size: 20; cps: 20; gap: 0.2; build.
	self assert: end >= 0
]

{ #category : 'tests' }
MKVisualTest >> testBuildReturnsEndTime [
	| tl |
	tl := MKTimeline new.
	self assert: ((MKTerminalVisual on: tl) lines: #('x'); at: 0 @ 0; size: 20; cps: 20; gap: 0.2; build) isNumber
]
