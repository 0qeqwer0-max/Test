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
	self should: [ (MKTerminalVisual on: MKTimeline new) build ] raise: Error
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

{ #category : 'tests' }
MKVisualTest >> testTerminalDefaultsAndAliases [
	| v |
	v := MKTerminalVisual on: MKTimeline new.
	self assert: v position equals: 40 @ 40.
	self assert: v fontSize equals: 36.
	self assert: v startTime equals: 0.
	self assert: v typingSpeed equals: 24.
	self assert: v lineGapSeconds equals: 0.5.
	v position: 5 @ 6; fontSize: 20; typingSpeed: 10; lineGap: 0.1.
	self assert: v position equals: 5 @ 6.
	self assert: v fontSize equals: 20.
	self assert: v typingSpeed equals: 10.
	self assert: v lineGapSeconds equals: 0.1
]

{ #category : 'tests' }
MKVisualTest >> testBulletsDefaultsAndMatchesClassSide [
	| v ta tb |
	v := MKBulletsVisual on: MKTimeline new.
	self assert: v width equals: 700.
	ta := MKTimeline new. tb := MKTimeline new.
	MKCharts bullets: ta items: #('a' 'b') at: 40 @ 40 width: 700 size: 42 start: 0 gap: 0.8.
	(MKBulletsVisual on: tb) items: #('a' 'b'); build.
	self assert: ta endTime equals: tb endTime
]

{ #category : 'tests' }
MKVisualTest >> testBarChartDefaultsAndMatchesClassSide [
	| v ta tb |
	v := MKBarChartVisual on: MKTimeline new.
	self assert: v origin equals: 100 @ 800.
	self assert: v chartSize equals: #(600 300).
	ta := MKTimeline new. tb := MKTimeline new.
	MKCharts barChart: ta values: #(1 2 3) labels: #('a' 'b' 'c') at: 100 @ 800 size: #(600 300) start: 0.
	(MKBarChartVisual on: tb) values: #(1 2 3); labels: #('a' 'b' 'c'); origin: 100 @ 800; build.
	self assert: ta endTime equals: tb endTime
]

{ #category : 'tests' }
MKVisualTest >> testFlowDefaultsAndMatchesClassSide [
	| v nodes edges a b |
	v := MKFlowVisual on: MKTimeline new.
	self assert: v position equals: 960 @ 200.
	self assert: v fontSize equals: 30.
	self assert: v stepSeconds equals: 0.5.
	nodes := { {'a'. 'Start'. #round}. {'b'. 'Check'. #diamond}. {'c'. 'Done'. #box} }.
	edges := { {'a'. 'b'}. {'b'. 'c'. 'yes'}. {'c'. 'a'. 'again'} }.
	a := MKDiagrams flow: MKTimeline new nodes: nodes edges: edges at: 960 @ 200 size: 30 start: 0 gap: 0.5.
	b := (MKFlowVisual on: MKTimeline new) nodes: nodes; edges: edges; build.
	self assert: a keys asSortedCollection asArray equals: b keys asSortedCollection asArray.
	a keysAndValuesDo: [:k :f | self assert: f first equals: (b at: k) first ]
]

{ #category : 'tests' }
MKVisualTest >> testFlowAliasesSetTheSameParameters [
	| v |
	v := (MKFlowVisual on: MKTimeline new) position: 5 @ 6; fontSize: 20; stagger: 0.1.
	self assert: v position equals: 5 @ 6.
	self assert: v fontSize equals: 20.
	self assert: v stepSeconds equals: 0.1
]

{ #category : 'tests' }
MKVisualTest >> testTreeDefaultsAndMatchesClassSide [
	| ch a b |
	self assert: (MKTreeVisual on: MKTimeline new) horizontalSpacing equals: 120.
	ch := { 1 -> #(2 3). 2 -> #(4 5) } asDictionary.
	a := MKDevVisuals tree: MKTimeline new children: ch root: 1 at: 960 @ 200 dx: 120 dy: 120 start: 0 gap: 0.5.
	b := (MKTreeVisual on: MKTimeline new) children: ch; root: 1; build.
	self assert: a size equals: 5.
	a keysAndValuesDo: [:k :pt | self assert: pt equals: (b at: k) ]
]

{ #category : 'tests' }
MKVisualTest >> testEquationDefaultsAndMatchesClassSide [
	| parts a b |
	self assert: (MKEquationVisual on: MKTimeline new) fontSize equals: 60.
	parts := { 'x'. '='. { 'a'. 'b' }. '+'. { 'y'. #sup. '2' } }.
	a := MKMathVisuals equation: MKTimeline new parts: parts at: 960 @ 540 size: 60 start: 0 gap: 0.6.
	b := (MKEquationVisual on: MKTimeline new) parts: parts; build.
	self assert: a equals: b.
	self assert: b size equals: 5
]
