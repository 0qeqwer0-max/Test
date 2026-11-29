"
number counting up with ease-out; every shown value is its own label with a hard cut window (about 20 steps per second)
Fluent builder for the counter visual (the former class-side method MKWidgets class>>counter:). Setters: to, at, size, color, start, dur, suffix. start: defaults to 0.
"
Class {
	#name : 'MKCounterVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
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

{ #category : 'operations' }
MKCounterVisual >> build [
	^ self counter: (self param: #tl) to: (self param: #to) at: (self param: #at) size: (self param: #size) color: (self param: #color) start: (self param: #start default: 0) dur: (self param: #dur) suffix: (self param: #suffix)
]

{ #category : 'private' }
MKCounterVisual >> counter: tl to: v at: p size: px color: c start: t dur: d suffix: sf [
	"number counting up with ease-out; every shown value is its own label with a hard cut window (about 20 steps per second)"
	| n prev |
	n := (d * 20) ceiling max: 2. prev := nil.
	1 to: n do: [:i | | k val l a b |
		k := i / n. val := (v * (1 - ((1 - k) raisedTo: 3))) rounded.
		l := (Smalltalk at: #MKDevVisuals) label: val printString, sf size: px color: c at: p. tl add: l.
		a := t + ((i - 1) * d / n). b := i = n ifTrue: [ nil ] ifFalse: [ t + (i * d / n) ].
		self show: l tl: tl from: a to: b ].
	^ t + d
]
