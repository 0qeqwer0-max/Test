"
hand-drawn style underline that draws on (wavy)
Fluent builder for the underline visual (the former class-side method MKCharts class>>underline:). Setters: from, to, color, start. start: defaults to 0.
Round 7: split into points and build with defaults (color light blue, start 0, dur 0.6); alias duration:.
"
Class {
	#name : 'MKUnderlineVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKUnderlineVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKUnderlineVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'accessing' }
MKUnderlineVisual >> from [
	^ self param: #from
]

{ #category : 'accessing' }
MKUnderlineVisual >> to [
	^ self param: #to
]

{ #category : 'accessing' }
MKUnderlineVisual >> color [
	^ self param: #color default: (Color r: 0.4 g: 0.8 b: 1)
]

{ #category : 'accessing' }
MKUnderlineVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKUnderlineVisual >> duration [
	^ self param: #dur default: 0.6
]

{ #category : 'accessing' }
MKUnderlineVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKUnderlineVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> duration: aValue [
	self dur: aValue
]

{ #category : 'private' }
MKUnderlineVisual >> points [
	"41 samples along the line with a small sine wobble"
	| p q |
	p := self from. q := self to.
	^ (0 to: 40) collect: [:i | | s | s := i / 40.0. (p + ((q - p) * s)) + (0 @ (5 * (s * 14) sin)) ]
]

{ #category : 'operations' }
MKUnderlineVisual >> build [
	| m |
	m := MKMob polyline: self points. m stroke: self color. m width: 4. self timeline add: m.
	self timeline play: ((MKCreate on: m) dur: self duration; yourself) at: self startTime. ^ m
]
