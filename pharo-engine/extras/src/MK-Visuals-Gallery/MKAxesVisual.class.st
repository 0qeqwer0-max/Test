"
Fluent builder for the axes visual (the former class-side method MKCharts class>>axes:). Setters: x, y, at, size, count, start. start: defaults to 0.
Round 7: defaults (size #(1000 520), count 6, start 0) and accessors; the drawing is in MKChartAxesVisual.
"
Class {
	#name : 'MKAxesVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKAxesVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKAxesVisual >> x: aValue [
	args at: #x put: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> y: aValue [
	args at: #y put: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> count: aValue [
	args at: #count put: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'accessing' }
MKAxesVisual >> xRange [
	^ self param: #x
]

{ #category : 'accessing' }
MKAxesVisual >> yRange [
	^ self param: #y
]

{ #category : 'accessing' }
MKAxesVisual >> position [
	^ self param: #at
]

{ #category : 'accessing' }
MKAxesVisual >> plotSize [
	^ self param: #size default: #(1000 520)
]

{ #category : 'accessing' }
MKAxesVisual >> tickCount [
	^ self param: #count default: 6
]

{ #category : 'accessing' }
MKAxesVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'parameters' }
MKAxesVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKAxesVisual >> tickCount: aValue [
	self count: aValue
]

{ #category : 'operations' }
MKAxesVisual >> build [
	^ self axes: (self param: #tl) x: self xRange y: self yRange at: self position size: self plotSize count: self tickCount start: self startTime
]

{ #category : 'private' }
MKAxesVisual >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t [
	^ self axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: true
]
