"
Fluent builder for the axes visual (the former class-side method MKCharts class>>axes:). Setters: x, y, at, size, count, start. start: defaults to 0.
"
Class {
	#name : 'MKAxesVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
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

{ #category : 'operations' }
MKAxesVisual >> build [
	^ self axes: (self param: #tl) x: (self param: #x) y: (self param: #y) at: (self param: #at) size: (self param: #size) count: (self param: #count) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKAxesVisual >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t [
	^ self axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: true
]
