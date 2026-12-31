"
Remotion fade presentation: outgoing scene opacity 1 to 0 while the incoming goes 0 to 1 over the same time. B must have no other opacity keys
Fluent builder for the crossFade visual (the former class-side method MKTransitions class>>crossFade:). Setters: out, in, at, dur.
"
Class {
	#name : 'MKCrossFadeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKCrossFadeVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKCrossFadeVisual >> out: aValue [
	args at: #out put: aValue
]

{ #category : 'parameters' }
MKCrossFadeVisual >> in: aValue [
	args at: #in put: aValue
]

{ #category : 'parameters' }
MKCrossFadeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKCrossFadeVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'operations' }
MKCrossFadeVisual >> build [
	^ self crossFade: (self param: #tl) out: (self param: #out) in: (self param: #in) at: (self param: #at) dur: (self param: #dur)
]

{ #category : 'private' }
MKCrossFadeVisual >> crossFade: tl out: mobsA in: mobsB at: t dur: du [
	"Remotion fade presentation: outgoing scene opacity 1 to 0 while the incoming goes 0 to 1 over the same time. B must have no other opacity keys"
	mobsA do: [:m | | k | k := MKKeys on: m. k keys: { { 0. { 1 } }. { t. { 1 } }. { t + du. { 0 } } } kind: #opacity. tl play: k at: 0 ].
	mobsB do: [:m | | k | k := MKKeys on: m. k keys: { { 0. { 0 } }. { t. { 0 } }. { t + du. { 1 } } } kind: #opacity. tl play: k at: 0 ].
	^ t + du
]
