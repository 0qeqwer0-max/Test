"
function graph drawn on with MKCreate (Manim Create); 160 samples. Returns the mob
Fluent builder for the plot visual (the former class-side method MKCharts class>>plot:). Setters: map, fn, x, color, start, dur. start: defaults to 0.
"
Class {
	#name : 'MKPlotVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKPlotVisual class >> home [
	^ MKCharts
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

{ #category : 'operations' }
MKPlotVisual >> build [
	^ self plot: (self param: #tl) map: (self param: #map) fn: (self param: #fn) x: (self param: #x) color: (self param: #color) start: (self param: #start default: 0) dur: (self param: #dur)
]

{ #category : 'private' }
MKPlotVisual >> plot: tl map: map fn: f x: xr color: c start: t dur: d [
	"function graph drawn on with MKCreate (Manim Create); 160 samples. Returns the mob"
	| pts m |
	pts := (0 to: 160) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 160.0). map value: x value: (f value: x) ].
	m := MKMob polyline: pts. m stroke: c. m width: 5. tl add: m.
	tl play: ((MKCreate on: m) dur: d; yourself) at: t. ^ m
]
