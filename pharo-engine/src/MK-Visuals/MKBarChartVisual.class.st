"
Fluent builder for a bar chart with d3-style nice y ticks; bars grow from the baseline one after another and value labels sit on top. Setters: values: and labels: (required), at: or origin: (bottom-left of the axes, default 100@800), size: (width and height as #(w h), default #(600 300)), start: (default 0). build answers the end time. Replaces MKCharts class>>barChart:...
"
Class {
	#name : 'MKBarChartVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'tl',
		'map'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBarChartVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKBarChartVisual >> at: aPoint [
	args at: #at put: aPoint
]

{ #category : 'parameters' }
MKBarChartVisual >> labels: aCollection [
	args at: #labels put: aCollection
]

{ #category : 'parameters' }
MKBarChartVisual >> origin: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKBarChartVisual >> size: widthAndHeight [
	args at: #size put: widthAndHeight
]

{ #category : 'parameters' }
MKBarChartVisual >> start: seconds [
	args at: #start put: seconds
]

{ #category : 'parameters' }
MKBarChartVisual >> values: aCollection [
	args at: #values put: aCollection
]

{ #category : 'accessing' }
MKBarChartVisual >> labels [
	^ self param: #labels
]

{ #category : 'accessing' }
MKBarChartVisual >> origin [
	^ self param: #at default: 100 @ 800
]

{ #category : 'accessing' }
MKBarChartVisual >> chartSize [
	^ self param: #size default: #(600 300)
]

{ #category : 'accessing' }
MKBarChartVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKBarChartVisual >> values [
	^ self param: #values
]

{ #category : 'operations' }
MKBarChartVisual >> build [
	| top |
	tl := self param: #tl.
	self addAxes.
	self values doWithIndex: [:v :i | self addBar: v index: i ].
	^ self startTime + 0.8 + (self values size * 0.3)
]

{ #category : 'private' }
MKBarChartVisual >> addAxes [
	| mx ticks yRange |
	mx := self values max.
	ticks := self niceTicks: 0 to: mx count: 5.
	yRange := { 0. (ticks last max: mx) }.
	map := self axes: tl x: { 0. self values size } y: yRange at: self origin size: self chartSize count: 5 start: self startTime showX: false
]

{ #category : 'private' }
MKBarChartVisual >> addBar: aValue index: i [
	| bar top label time barWidth |
	time := self startTime + 0.5 + ((i - 1) * 0.3).
	barWidth := self chartSize first / self values size.
	top := map value: i - 0.5 value: aValue.
	bar := MKMob rect: barWidth * 0.62 h: self origin y - top y.
	bar at: top x @ ((self origin y + top y) / 2). bar stroke: (Color r: 0.45 g: 0.65 b: 1). bar fill: (Color r: 0.4 g: 0.6 b: 0.95 alpha: 0.9). bar width: 2.
	tl add: bar.
	tl play: ((MKGrow on: bar) from: top x @ self origin y; dur: 0.5; yourself) at: time.
	label := (Smalltalk at: #MKDevVisuals) label: (self numStr: aValue) size: 26 color: Color white at: top x @ (top y - 28).
	tl add: label. (Smalltalk at: #MKDevVisuals) fade: label tl: tl from: time + 0.4 to: nil.
	label := (Smalltalk at: #MKDevVisuals) label: (self labels at: i) size: 26 color: (Color r: 0.95 g: 0.78 b: 0.3) at: top x @ (self origin y + 70).
	tl add: label. (Smalltalk at: #MKDevVisuals) fade: label tl: tl from: self startTime to: nil
]
