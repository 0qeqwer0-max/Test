"
line plot plus a tracker dot that rides the curve, with a vertical guide line that follows it (guide is drawn as segments, hard cut)
Fluent builder for the lineTracker visual (the former class-side method MKWidgets class>>lineTracker:). Setters: map, fn, x, color, start, dur. start: defaults to 0.
Round 7: split into points and build with defaults (x #(0 6.3), color white, start 0, dur 4) and aliases function:, range:, duration:.
"
Class {
	#name : 'MKLineTrackerVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKLineTrackerVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKLineTrackerVisual >> map: aValue [
	args at: #map put: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> fn: aValue [
	args at: #fn put: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> x: aValue [
	args at: #x put: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'accessing' }
MKLineTrackerVisual >> map [
	^ self param: #map
]

{ #category : 'accessing' }
MKLineTrackerVisual >> function [
	^ self param: #fn
]

{ #category : 'accessing' }
MKLineTrackerVisual >> range [
	^ self param: #x default: #(0 6.3)
]

{ #category : 'accessing' }
MKLineTrackerVisual >> color [
	^ self param: #color default: Color white
]

{ #category : 'accessing' }
MKLineTrackerVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKLineTrackerVisual >> duration [
	^ self param: #dur default: 4
]

{ #category : 'accessing' }
MKLineTrackerVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKLineTrackerVisual >> function: aValue [
	self fn: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> range: aValue [
	self x: aValue
]

{ #category : 'parameters' }
MKLineTrackerVisual >> duration: aValue [
	self dur: aValue
]

{ #category : 'private' }
MKLineTrackerVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKLineTrackerVisual >> points [
	"121 samples of the function mapped to screen points"
	| xr |
	xr := self range.
	^ (0 to: 120) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 120.0). self map value: x value: (self function value: x) ]
]

{ #category : 'operations' }
MKLineTrackerVisual >> build [
	| pts dot |
	pts := self points.
	dot := MKMob dot: 14. dot at: pts first. dot fill: Color white. dot stroke: self color. dot width: 3. self timeline add: dot. self dev fade: dot tl: self timeline from: self startTime to: nil.
	self timeline play: ((MKFollowPath on: dot) path: pts closed: false; dur: self duration; rate: #linear:; yourself) at: self startTime.
	^ dot
]
