"
line plot plus a tracker dot that rides the curve, with a vertical guide line that follows it (guide is drawn as segments, hard cut)
Fluent builder for the lineTracker visual (the former class-side method MKWidgets class>>lineTracker:). Setters: map, fn, x, color, start, dur. start: defaults to 0.
"
Class {
	#name : 'MKLineTrackerVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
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

{ #category : 'operations' }
MKLineTrackerVisual >> build [
	^ self lineTracker: (self param: #tl) map: (self param: #map) fn: (self param: #fn) x: (self param: #x) color: (self param: #color) start: (self param: #start default: 0) dur: (self param: #dur)
]

{ #category : 'private' }
MKLineTrackerVisual >> lineTracker: tl map: map fn: f x: xr color: c start: t dur: d [
	"line plot plus a tracker dot that rides the curve, with a vertical guide line that follows it (guide is drawn as segments, hard cut)"
	| pts dot n |
	pts := (0 to: 120) collect: [:i | | x | x := xr first + ((xr last - xr first) * i / 120.0). map value: x value: (f value: x) ].
	dot := MKMob dot: 14. dot at: pts first. dot fill: Color white. dot stroke: c. dot width: 3. tl add: dot. (Smalltalk at: #MKDevVisuals) fade: dot tl: tl from: t to: nil.
	tl play: ((MKFollowPath on: dot) path: pts closed: false; dur: d; rate: #linear:; yourself) at: t.
	^ dot
]
