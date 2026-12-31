"
number counting up with ease-out; every shown value is its own label with a hard cut window (about 20 steps per second)
Fluent builder for the counter visual (the former class-side method MKWidgets class>>counter:). Setters: to, at, size, color, start, dur, suffix. start: defaults to 0.
Round 7: split into stepCount, valueAt:of:, drawStep:of: with defaults (size 60, color white, start 0, dur 2, suffix empty) and aliases position:, fontSize:, duration:.
"
Class {
	#name : 'MKCounterVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKCounterVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKCounterVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> suffix: aValue [
	args at: #suffix put: aValue
]

{ #category : 'accessing' }
MKCounterVisual >> target [
	^ self param: #to
]

{ #category : 'accessing' }
MKCounterVisual >> position [
	^ self param: #at
]

{ #category : 'accessing' }
MKCounterVisual >> fontSize [
	^ self param: #size default: 60
]

{ #category : 'accessing' }
MKCounterVisual >> color [
	^ self param: #color default: Color white
]

{ #category : 'accessing' }
MKCounterVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKCounterVisual >> duration [
	^ self param: #dur default: 2
]

{ #category : 'accessing' }
MKCounterVisual >> suffix [
	^ self param: #suffix default: ''
]

{ #category : 'accessing' }
MKCounterVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKCounterVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> fontSize: aValue [
	self size: aValue
]

{ #category : 'parameters' }
MKCounterVisual >> duration: aValue [
	self dur: aValue
]

{ #category : 'private' }
MKCounterVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKCounterVisual >> stepCount [
	^ (self duration * 20) ceiling max: 2
]

{ #category : 'private' }
MKCounterVisual >> valueAt: i of: n [
	"ease-out cubic"
	| k |
	k := i / n.
	^ (self target * (1 - ((1 - k) raisedTo: 3))) rounded
]

{ #category : 'operations' }
MKCounterVisual >> build [
	| n |
	n := self stepCount.
	1 to: n do: [:i | self drawStep: i of: n ].
	^ self startTime + self duration
]

{ #category : 'private' }
MKCounterVisual >> drawStep: i of: n [
	| l a b d t |
	d := self duration. t := self startTime.
	l := self dev label: (self valueAt: i of: n) printString, self suffix size: self fontSize color: self color at: self position. self timeline add: l.
	a := t + ((i - 1) * d / n). b := i = n ifTrue: [ nil ] ifFalse: [ t + (i * d / n) ].
	self show: l tl: self timeline from: a to: b
]
