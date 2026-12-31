"
progress bar: track + fill that grows from the left, with a counting percentage on the right
Fluent builder for the progress visual (the former class-side method MKWidgets class>>progress:). Setters: at, width, value, start, dur. start: defaults to 0.
Round 7: split into drawTrack, drawFill and drawPercentage with defaults (width 520, start 0, dur 2.5) and aliases position:, duration:. The percentage is drawn by the class-side counter.
"
Class {
	#name : 'MKProgressVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKProgressVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKProgressVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> value: aValue [
	args at: #value put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'accessing' }
MKProgressVisual >> position [
	^ self param: #at
]

{ #category : 'accessing' }
MKProgressVisual >> barWidth [
	^ self param: #width default: 520
]

{ #category : 'accessing' }
MKProgressVisual >> fraction [
	^ self param: #value
]

{ #category : 'accessing' }
MKProgressVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKProgressVisual >> duration [
	^ self param: #dur default: 2.5
]

{ #category : 'accessing' }
MKProgressVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKProgressVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> duration: aValue [
	self dur: aValue
]

{ #category : 'private' }
MKProgressVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'operations' }
MKProgressVisual >> build [
	self drawTrack.
	self drawFill.
	^ self drawPercentage
]

{ #category : 'private' }
MKProgressVisual >> drawTrack [
	| tr |
	tr := self dev box: self barWidth h: 30 at: self position stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.06 g: 0.08 b: 0.14). self timeline add: tr. self dev fade: tr tl: self timeline from: self startTime to: nil
]

{ #category : 'private' }
MKProgressVisual >> drawFill [
	| fl p w v |
	p := self position. w := self barWidth. v := self fraction.
	fl := MKMob roundRect: w * v h: 20 r: 10. fl at: (p x - (w / 2) + (w * v / 2)) @ p y. fl stroke: (Color r: 0.4 g: 0.85 b: 0.6). fl fill: (Color r: 0.4 g: 0.85 b: 0.6). fl width: 1. self timeline add: fl.
	self timeline play: ((MKGrow on: fl) from: (p x - (w / 2)) @ p y; dur: self duration; yourself) at: self startTime
]

{ #category : 'private' }
MKProgressVisual >> drawPercentage [
	| p |
	p := self position.
	^ self counter: self timeline to: (self fraction * 100) at: (p x + (self barWidth / 2) + 70) @ p y size: 34 color: Color white start: self startTime dur: self duration suffix: '%'
]
