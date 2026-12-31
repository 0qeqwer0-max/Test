"
The MKVisualTest methods whose subject moved to extras/: the chart, widget and gallery visuals
(MKCharts, MKMathVisuals, MKBulletsVisual, MKBarChartVisual, MKEquationVisual, MKPlotVisual,
MKVennVisual, MKAxesVisual, MKBadgeVisual, MKChartAxesVisual, MKUnderlineVisual, MKCardVisual,
MKCounterVisual, MKDonutVisual, MKLineTrackerVisual, MKProgressVisual). They live here because they
need the moved layer loaded; MKVisualTest keeps the ones whose visuals stayed in the baseline.
"
Class {
	#name : 'MKVisualExtrasTest',
	#superclass : 'TestCase',
	#category : 'MK-Extras-Tests',
	#package : 'MK-Extras-Tests'
}

{ #category : 'tests' }
MKVisualExtrasTest >> mobCountOf: aTimeline [
	^ (aTimeline instVarNamed: #mobs) size
]

{ #category : 'tests' }
MKVisualExtrasTest >> testCopyWithDoesNotChangeOriginal [
	| a b |
	a := (MKBulletsVisual on: MKTimeline new) at: 1 @ 1.
	b := a copyWith: { #size -> 40 } asDictionary.
	self assert: (b args at: #size) equals: 40.
	self deny: (a args includesKey: #size)
]

{ #category : 'tests' }
MKVisualExtrasTest >> testHomeToolkit [
	self assert: MKTerminalVisual home equals: MKDevVisuals.
	self assert: MKVennVisual home equals: MKMathVisuals
]

{ #category : 'tests' }
MKVisualExtrasTest >> testBulletsDefaultsAndMatchesClassSide [
	| v ta tb |
	v := MKBulletsVisual on: MKTimeline new.
	self assert: v width equals: 700.
	ta := MKTimeline new. tb := MKTimeline new.
	MKCharts bullets: ta items: #('a' 'b') at: 40 @ 40 width: 700 size: 42 start: 0 gap: 0.8.
	(MKBulletsVisual on: tb) items: #('a' 'b'); build.
	self assert: ta endTime equals: tb endTime
]

{ #category : 'tests' }
MKVisualExtrasTest >> testBarChartDefaultsAndMatchesClassSide [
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
MKVisualExtrasTest >> testEquationDefaultsAndMatchesClassSide [
	| parts a b |
	self assert: (MKEquationVisual on: MKTimeline new) fontSize equals: 60.
	parts := { 'x'. '='. { 'a'. 'b' }. '+'. { 'y'. #sup. '2' } }.
	a := MKMathVisuals equation: MKTimeline new parts: parts at: 960 @ 540 size: 60 start: 0 gap: 0.6.
	b := (MKEquationVisual on: MKTimeline new) parts: parts; build.
	self assert: a equals: b.
	self assert: b size equals: 5
]

{ #category : 'tests' }
MKVisualExtrasTest >> testPlotDefaultsAndMatchesClassSide [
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
MKVisualExtrasTest >> testVennDefaultsAndEndTime [
	| tl end |
	self assert: (MKVennVisual on: MKTimeline new) stepSeconds equals: 0.6.
	tl := MKTimeline new.
	end := (MKVennVisual on: tl) sets: { {'A'. Color blue. 400 @ 300. 100}. {'B'. Color red. 500 @ 300. 100} }; notes: { {'x'. 450 @ 300. Color white} }; build.
	self assert: end equals: (2 * 0.6) + 0.4 + 0.5.
	self assert: (self mobCountOf: tl) equals: 2 * 2 + 1
]

{ #category : 'tests' }
MKVisualExtrasTest >> testRound7ChartDefaults [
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
MKVisualExtrasTest >> testRound7WidgetDefaults [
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
