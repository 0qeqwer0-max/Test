"
function graph drawn on with MKCreate (Manim Create); 160 samples. Returns the mob
Fluent builder for the plot visual (the former class-side method MKCharts class>>plot:). Setters: map, fn, x, color, start, dur. start: defaults to 0.
Round 4: split into points and build, with defaults (x #(0 6.3), color white, start 0, dur 2) and aliases function:, range:, duration:.
"
Class {
	#name : 'MKPlotVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKPlotVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKPlotVisual >> map: aValue [
	args at: #map put: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> fn: aValue [
	args at: #fn put: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> x: aValue [
	args at: #x put: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'accessing' }
MKPlotVisual >> map [
	^ self param: #map
]

{ #category : 'accessing' }
MKPlotVisual >> function [
	^ self param: #fn
]

{ #category : 'accessing' }
MKPlotVisual >> range [
	^ self param: #x default: #(0 6.3)
]

{ #category : 'accessing' }
MKPlotVisual >> color [
	^ self param: #color default: Color white
]

{ #category : 'accessing' }
MKPlotVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKPlotVisual >> duration [
	^ self param: #dur default: 2
]

{ #category : 'accessing' }
MKPlotVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKPlotVisual >> function: aValue [
	self fn: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> range: aValue [
	self x: aValue
]

{ #category : 'parameters' }
MKPlotVisual >> duration: aValue [
	self dur: aValue
]

{ #category : 'private' }
MKPlotVisual >> points [
	"160 samples of the function mapped to screen points"
	| xr |
	xr := self range.
	^ (0 to: 160) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 160.0). self map value: x value: (self function value: x) ]
]

{ #category : 'operations' }
MKPlotVisual >> build [
	"answers the mob"
	| m |
	m := MKMob polyline: self points. m stroke: self color. m width: 5. self timeline add: m.
	self timeline play: ((MKCreate on: m) dur: self duration; yourself) at: self startTime. ^ m
]
