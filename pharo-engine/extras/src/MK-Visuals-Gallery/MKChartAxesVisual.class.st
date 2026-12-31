"
axes with d3-style nice ticks and tick labels. org = bottom-left corner, sz = {w. h}, xr / yr = {min. max}. Returns a block [:x :y | screen point]
Fluent builder for the axes visual (the former class-side method MKCharts class>>axes:). Setters: x, y, at, size, count, start, showX. start: defaults to 0.
Round 7: split into mapBlock, drawAxisArrows, drawXTicks: and drawYTicks: with defaults (size #(1000 520), count 6, start 0, showX true) and aliases origin:, tickCount:.
"
Class {
	#name : 'MKChartAxesVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKChartAxesVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKChartAxesVisual >> x: aValue [
	args at: #x put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> y: aValue [
	args at: #y put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> count: aValue [
	args at: #count put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> showX: aValue [
	args at: #showX put: aValue
]

{ #category : 'accessing' }
MKChartAxesVisual >> xRange [
	^ self param: #x
]

{ #category : 'accessing' }
MKChartAxesVisual >> yRange [
	^ self param: #y
]

{ #category : 'accessing' }
MKChartAxesVisual >> origin [
	^ self param: #at
]

{ #category : 'accessing' }
MKChartAxesVisual >> plotSize [
	^ self param: #size default: #(1000 520)
]

{ #category : 'accessing' }
MKChartAxesVisual >> tickCount [
	^ self param: #count default: 6
]

{ #category : 'accessing' }
MKChartAxesVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKChartAxesVisual >> showX [
	^ self param: #showX default: true
]

{ #category : 'accessing' }
MKChartAxesVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKChartAxesVisual >> origin: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> tickCount: aValue [
	self count: aValue
]

{ #category : 'private' }
MKChartAxesVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKChartAxesVisual >> mapBlock [
	"[:x :y | screen point]"
	| org w h xr yr |
	org := self origin. w := self plotSize first. h := self plotSize at: 2. xr := self xRange. yr := self yRange.
	^ [:x :y | (org x + (((x - xr first) / (xr last - xr first)) * w)) @ (org y - (((y - yr first) / (yr last - yr first)) * h)) ]
]

{ #category : 'private' }
MKChartAxesVisual >> axisColor [
	^ Color r: 0.7 g: 0.75 b: 0.9
]

{ #category : 'private' }
MKChartAxesVisual >> tickLabelColor [
	^ Color r: 0.65 g: 0.7 b: 0.82
]

{ #category : 'private' }
MKChartAxesVisual >> showMob: m [
	self timeline add: m. self dev fade: m tl: self timeline from: self startTime to: nil
]

{ #category : 'operations' }
MKChartAxesVisual >> build [
	| map |
	map := self mapBlock.
	self drawAxisArrows.
	self drawXTicks: map.
	self drawYTicks: map.
	^ map
]

{ #category : 'private' }
MKChartAxesVisual >> drawAxisArrows [
	| ax ay org w h |
	org := self origin. w := self plotSize first. h := self plotSize at: 2.
	ax := MKMob arrow: org to: (org x + w + 30) @ org y. ax stroke: self axisColor. ax width: 3. self showMob: ax.
	ay := MKMob arrow: org to: org x @ (org y - h - 30). ay stroke: self axisColor. ay width: 3. self showMob: ay
]

{ #category : 'private' }
MKChartAxesVisual >> drawXTicks: map [
	(self showX ifTrue: [ self niceTicks: self xRange first to: self xRange last count: self tickCount ] ifFalse: [ #() ]) do: [:v | | p tk lb |
		p := map value: v value: self yRange first.
		tk := MKMob line: p to: p x @ (p y + 10). tk stroke: self axisColor. tk width: 2. self showMob: tk.
		lb := self dev label: (self numStr: v) size: 24 color: self tickLabelColor at: p x @ (p y + 36). self showMob: lb ]
]

{ #category : 'private' }
MKChartAxesVisual >> drawYTicks: map [
	| w |
	w := self plotSize first.
	(self niceTicks: self yRange first to: self yRange last count: self tickCount) do: [:v | | p tk lb gl |
		p := map value: self xRange first value: v.
		gl := MKMob line: p to: (p x + w) @ p y. gl stroke: (Color r: 0.2 g: 0.24 b: 0.34). gl width: 1. self showMob: gl.
		tk := MKMob line: p to: (p x - 10) @ p y. tk stroke: self axisColor. tk width: 2. self showMob: tk.
		lb := self dev label: (self numStr: v) size: 24 color: self tickLabelColor at: (p x - 16 - ((self numStr: v) size * 7)) @ p y. self showMob: lb ]
]
