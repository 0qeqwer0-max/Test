"
bar chart with d3 nice y ticks, bars grow from the baseline one after another, value labels on top
Fluent builder for the barChart visual (the former class-side method MKCharts class>>barChart:). Setters: values, labels, at, size, start. start: defaults to 0.
"
Class {
	#name : 'MKBarChartVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBarChartVisual class >> home [
	^ MKCharts
]

{ #category : 'parameters' }
MKBarChartVisual >> values: aValue [
	args at: #values put: aValue
]

{ #category : 'parameters' }
MKBarChartVisual >> labels: aValue [
	args at: #labels put: aValue
]

{ #category : 'parameters' }
MKBarChartVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBarChartVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKBarChartVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKBarChartVisual >> build [
	^ self barChart: (self param: #tl) values: (self param: #values) labels: (self param: #labels) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKBarChartVisual >> barChart: tl values: vs labels: ls at: org size: sz start: t [
	"bar chart with d3 nice y ticks, bars grow from the baseline one after another, value labels on top"
	| mx ticks yr map bw |
	mx := vs max. ticks := self niceTicks: 0 to: mx count: 5. yr := { 0. (ticks last max: mx) }.
	map := self axes: tl x: { 0. vs size } y: yr at: org size: sz count: 5 start: t showX: false.
	bw := sz first / vs size.
	vs doWithIndex: [:v :i | | b top lb tt |
		tt := t + 0.5 + ((i - 1) * 0.3). top := map value: i - 0.5 value: v.
		b := MKMob rect: bw * 0.62 h: org y - top y. b at: top x@((org y + top y) / 2). b stroke: (Color r: 0.45 g: 0.65 b: 1). b fill: (Color r: 0.4 g: 0.6 b: 0.95 alpha: 0.9). b width: 2. tl add: b.
		tl play: ((MKGrow on: b) from: top x@org y; dur: 0.5; yourself) at: tt.
		lb := MKDevVisuals label: (self numStr: v) size: 26 color: Color white at: top x@(top y - 28). tl add: lb. MKDevVisuals fade: lb tl: tl from: tt + 0.4 to: nil.
		lb := MKDevVisuals label: (ls at: i) size: 26 color: (Color r: 0.95 g: 0.78 b: 0.3) at: top x@(org y + 70). tl add: lb. MKDevVisuals fade: lb tl: tl from: t to: nil ].
	^ t + 0.8 + (vs size * 0.3)
]
