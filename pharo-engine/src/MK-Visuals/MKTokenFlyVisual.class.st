"
copy of a code token that flies from its place in the code to a diagram box (code to diagram morph feel): label appears at p0, glides to p1 and changes to color c
Fluent builder for the tokenFly visual (the former class-side method MKTransitions class>>tokenFly:). Setters: text, size, from, to, color, start, dur. start: defaults to 0.
"
Class {
	#name : 'MKTokenFlyVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTokenFlyVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKTokenFlyVisual >> text: aValue [
	args at: #text put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTokenFlyVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'operations' }
MKTokenFlyVisual >> build [
	^ self tokenFly: (self param: #tl) text: (self param: #text) size: (self param: #size) from: (self param: #from) to: (self param: #to) color: (self param: #color) start: (self param: #start default: 0) dur: (self param: #dur)
]

{ #category : 'private' }
MKTokenFlyVisual >> tokenFly: tl text: s size: px from: p0 to: p1 color: c start: t dur: du [
	"copy of a code token that flies from its place in the code to a diagram box (code to diagram morph feel): label appears at p0, glides to p1 and changes to color c"
	| m |
	m := MKMob text: s size: px. m mono. m stroke: Color white. m fitAt: p0. tl add: m.
	(Smalltalk at: #MKDevVisuals) fade: m tl: tl from: t - 0.1 to: nil.
	tl play: ((MKShift on: m) by: p1 - p0; dur: du; rate: #smooth:; yourself) at: t.
	tl play: ((MKRecolor on: m) to: c; dur: du; yourself) at: t. ^ m
]
