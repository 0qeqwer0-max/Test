"
Remotion slide presentation: the incoming scene starts one frame width away (v = unit direction of travel, e.g. -1@0 moves left), both scenes translate together by one frame width, smooth easing. mobsA and mobsB are the mobs of each scene
Fluent builder for the pushSlide visual (the former class-side method MKTransitions class>>pushSlide:). Setters: out, in, dir, at, dur.
"
Class {
	#name : 'MKPushSlideVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKPushSlideVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKPushSlideVisual >> out: aValue [
	args at: #out put: aValue
]

{ #category : 'parameters' }
MKPushSlideVisual >> in: aValue [
	args at: #in put: aValue
]

{ #category : 'parameters' }
MKPushSlideVisual >> dir: aValue [
	args at: #dir put: aValue
]

{ #category : 'parameters' }
MKPushSlideVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKPushSlideVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'operations' }
MKPushSlideVisual >> build [
	^ self pushSlide: (self param: #tl) out: (self param: #out) in: (self param: #in) dir: (self param: #dir) at: (self param: #at) dur: (self param: #dur)
]

{ #category : 'private' }
MKPushSlideVisual >> pushSlide: tl out: mobsA in: mobsB dir: v at: t dur: du [
	"Remotion slide presentation: the incoming scene starts one frame width away (v = unit direction of travel, e.g. -1@0 moves left), both scenes translate together by one frame width, smooth easing. mobsA and mobsB are the mobs of each scene"
	| d |
	d := v * 1920.
	mobsB do: [:m | tl play: ((MKShift on: m) by: d negated; dur: 0.01; yourself) at: 0.002 ].
	mobsA do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: t ].
	mobsB do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: t ].
	^ t + du
]
