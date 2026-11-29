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

{ #category : 'tests' }
MKVisualTest >> mobCountOf: aTimeline [
	^ (aTimeline instVarNamed: #mobs) size
]

{ #category : 'tests' }
MKVisualTest >> testStackDefaultsAndMatchesClassSide [
	| ta tb |
	self assert: (MKStackVisual on: MKTimeline new) position equals: 330 @ 900.
	self assert: (MKStackVisual on: MKTimeline new) width equals: 360.
	ta := MKTimeline new. tb := MKTimeline new.
	MKDevVisuals stack: ta frames: #('a' 'b' 'c') at: 330 @ 900 width: 360 size: 30 push: #(0.5 1 1.5) pop: { nil. 3. nil }.
	(MKStackVisual on: tb) frames: #('a' 'b' 'c'); push: #(0.5 1 1.5); pop: { nil. 3. nil }; build.
	self assert: (self mobCountOf: tb) equals: 6.
	self assert: (self mobCountOf: ta) equals: (self mobCountOf: tb)
]

{ #category : 'tests' }
MKVisualTest >> testTableDefaultsAliasesAndEndTime [
	| rows ta tb ea eb v |
	v := (MKTableVisual on: MKTimeline new) columnWidth: 100; fontSize: 20; stagger: 0.1; position: 1 @ 2.
	self assert: v columnWidth equals: 100.
	self assert: v fontSize equals: 20.
	self assert: v stepSeconds equals: 0.1.
	self assert: v position equals: 1 @ 2.
	rows := #(#('x' 'y') #('1' '2') #('2' '4')).
	ta := MKTimeline new. tb := MKTimeline new.
	ea := MKDiagrams table: ta rows: rows at: 420 @ 300 colW: 440 size: 34 start: 0 gap: 0.5 highlight: { {1. 2} }.
	eb := (MKTableVisual on: tb) rows: rows; highlight: { {1. 2} }; build.
	self assert: eb equals: ea.
	self assert: (self mobCountOf: tb) equals: (self mobCountOf: ta).
	self assert: (self mobCountOf: tb) equals: 10
]

{ #category : 'tests' }
MKVisualTest >> testSequenceDefaultsAndMatchesClassSide [
	| ta tb ea eb msgs |
	self assert: (MKSequenceVisual on: MKTimeline new) height equals: 640.
	msgs := { {1. 2. 'GET'}. {2. 1. 'OK'} }.
	ta := MKTimeline new. tb := MKTimeline new.
	ea := MKDevVisuals sequence: ta actors: #('A' 'B') messages: msgs at: 60 @ 230 width: 1100 height: 640 start: 0 gap: 1.
	eb := (MKSequenceVisual on: tb) actors: #('A' 'B'); messages: msgs; build.
	self assert: eb equals: ea.
	self assert: (self mobCountOf: tb) equals: (self mobCountOf: ta).
	self assert: (self mobCountOf: tb) equals: 12
]

{ #category : 'tests' }
MKVisualTest >> testPlotDefaultsAndMatchesClassSide [
	| ta tb ma mb map |
	self assert: (MKPlotVisual on: MKTimeline new) duration equals: 2.
	map := [:x :y | x @ y ].
	ta := MKTimeline new. tb := MKTimeline new.
	ma := MKCharts plot: ta map: map fn: [:x | x sin ] x: #(0 6.3) color: Color white start: 0 dur: 2.
	mb := (MKPlotVisual on: tb) map: map; function: [:x | x sin ]; build.
	self assert: (self mobCountOf: tb) equals: 1.
	self assert: ma class equals: mb class.
	self assert: tb endTime equals: ta endTime
]

{ #category : 'tests' }
MKVisualTest >> testGitDefaultsAndPoints [
	| v pts tl |
	v := MKGitVisual on: MKTimeline new.
	self assert: v position equals: 130 @ 440.
	self assert: v horizontalSpacing equals: 150.
	tl := MKTimeline new.
	pts := (MKGitVisual on: tl) commits: { {'a'. 0. 0. #()}. {'b'. 1. 1. #('a')} }; build.
	self assert: (pts at: 'a') equals: 130 @ 440.
	self assert: (pts at: 'b') equals: 280 @ 570.
	self assert: (self mobCountOf: tl) equals: 2 * 2 + 1
]

{ #category : 'tests' }
MKVisualTest >> testDiffRowsAndEndTime [
	| v tl end |
	tl := MKTimeline new.
	v := (MKDiffVisual on: tl) old: #('a' 'b'); new: #('a' 'c' 'd').
	self assert: v diffRows asArray equals: { { $ . 'a' }. { $-. 'b' }. { $+. 'c' }. { $+. 'd' } }.
	end := v build.
	self assert: end equals: 2.
	self assert: (self mobCountOf: tl) equals: 4 + 3
]

{ #category : 'tests' }
MKVisualTest >> testWalkDefaultsAndEndTime [
	| tl info end |
	self assert: (MKWalkVisual on: MKTimeline new) stepSeconds equals: 0.6.
	tl := MKTimeline new.
	info := { 'a' -> { 100 @ 100. 80. 40 }. 'b' -> { 300 @ 100. 80. 40 } } asDictionary.
	end := (MKWalkVisual on: tl) nodes: #('a' 'b' 'a'); info: info; from: 1; build.
	self assert: end equals: 1 + (3 * 0.6).
	self assert: (self mobCountOf: tl) equals: 3
]

{ #category : 'tests' }
MKVisualTest >> testVennDefaultsAndEndTime [
	| tl end |
	self assert: (MKVennVisual on: MKTimeline new) stepSeconds equals: 0.6.
	tl := MKTimeline new.
	end := (MKVennVisual on: tl) sets: { {'A'. Color blue. 400 @ 300. 100}. {'B'. Color red. 500 @ 300. 100} }; notes: { {'x'. 450 @ 300. Color white} }; build.
	self assert: end equals: (2 * 0.6) + 0.4 + 0.5.
	self assert: (self mobCountOf: tl) equals: 2 * 2 + 1
]

{ #category : 'tests' }
MKVisualTest >> testGitAutoLayoutAndDefaults [
	| tl pts |
	self assert: (MKGitAutoVisual on: MKTimeline new) horizontalSpacing equals: 88.
	tl := MKTimeline new.
	pts := (MKGitAutoVisual on: tl) commits: { {'c1'. 'main'. #()}. {'f1'. 'feature'. #('c1')}. {'c2'. 'main'. #('c1' 'f1')} }; build.
	self assert: (pts at: 'c1') equals: 1130 @ 420.
	self assert: (pts at: 'f1') equals: (1130 + 88) @ 540.
	self assert: (pts at: 'c2') equals: (1130 + 176) @ 420
]

{ #category : 'tests' }
MKVisualTest >> testDiagramSequenceDefaultsAndEndTime [
	| tl end |
	self assert: (MKDiagramSequenceVisual on: MKTimeline new) height equals: 620.
	tl := MKTimeline new.
	end := (MKDiagramSequenceVisual on: tl) actors: #('A' 'B'); messages: { {1. 2. 'call'. #call}. {2. 1. 'back'. #return} }; build.
	self assert: end equals: 0.6 + (2 * 0.9) + 0.5.
	"2 actors x 3 mobs + 2 labels + 1 activation rectangle (arrow paths are separate mobs)"
	self assert: (self mobCountOf: tl) >= 9
]

{ #category : 'tests' }
MKVisualTest >> testRound7ChartDefaults [
	| tl map |
	self assert: (MKChartAxesVisual on: MKTimeline new) tickCount equals: 6.
	self assert: (MKAxesVisual on: MKTimeline new) plotSize equals: #(1000 520).
	self assert: (MKUnderlineVisual on: MKTimeline new) duration equals: 0.6.
	self assert: (MKBadgeVisual on: MKTimeline new) startTime equals: 0.
	tl := MKTimeline new.
	map := (MKChartAxesVisual on: tl) x: #(0 10); y: #(0 10); at: 100 @ 500; size: #(400 300); build.
	self assert: (map value: 0 value: 0) equals: 100 @ 500.
	self assert: (map value: 10 value: 10) equals: 500 @ 200.
	tl := MKTimeline new.
	(MKBadgeVisual on: tl) number: 3; at: 50 @ 50; build.
	self assert: (self mobCountOf: tl) equals: 2.
	tl := MKTimeline new.
	(MKUnderlineVisual on: tl) from: 0 @ 0; to: 100 @ 0; build.
	self assert: (self mobCountOf: tl) equals: 1
]

{ #category : 'tests' }
MKVisualTest >> testRound7WidgetDefaults [
	| tl end |
	self assert: (MKCounterVisual on: MKTimeline new) fontSize equals: 60.
	self assert: (MKProgressVisual on: MKTimeline new) barWidth equals: 520.
	self assert: (MKCardVisual on: MKTimeline new) cardSize equals: #(300 130).
	self assert: (MKDonutVisual on: MKTimeline new) outerRadius equals: 220.
	self assert: (MKLineTrackerVisual on: MKTimeline new) duration equals: 4.
	tl := MKTimeline new.
	end := (MKCounterVisual on: tl) to: 100; at: 0 @ 0; build.
	self assert: end equals: 2.
	self assert: (self mobCountOf: tl) equals: 40.
	tl := MKTimeline new.
	(MKCardVisual on: tl) title: 'T'; body: 'b'; at: 100 @ 100; build.
	self assert: (self mobCountOf: tl) equals: 3.
	tl := MKTimeline new.
	end := (MKDonutVisual on: tl) values: #(1 1); labels: #('a' 'b'); at: 0 @ 0; build.
	self assert: end equals: 1.5.
	self assert: (self mobCountOf: tl) equals: 4
]

