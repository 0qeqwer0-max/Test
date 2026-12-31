"
circle that grows from the centre to cover the frame (scale 40), then the panel disappears; cut at t + du/2
Fluent builder for the iris visual (the former class-side method MKTransitions class>>iris:). Setters: at, dur, color.
"
Class {
	#name : 'MKIrisVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKIrisVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKIrisVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKIrisVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'parameters' }
MKIrisVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'operations' }
MKIrisVisual >> build [
	^ self iris: (self param: #tl) at: (self param: #at) dur: (self param: #dur) color: (self param: #color)
]

{ #category : 'private' }
MKIrisVisual >> iris: tl at: t dur: du color: c [
	"circle that grows from the centre to cover the frame (scale 40), then the panel disappears; cut at t + du/2"
	| m |
	m := MKMob circle: 50. m at: 960@540. m stroke: c. m fill: c. m width: 1. tl addFixed: m.
	(Smalltalk at: #MKWidgets) show: m tl: tl from: t to: t + (du * 0.6).
	tl play: ((MKScaleTo on: m) factor: 40; dur: du * 0.5; rate: #smooth:; yourself) at: t. ^ t + (du * 0.5)
]
