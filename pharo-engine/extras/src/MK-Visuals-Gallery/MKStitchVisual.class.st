"
scene stitcher with Remotion TransitionSeries timing: each next scene starts when the previous hold ends minus the transition time, so the transition overlaps both. ss = array of mob arrays, ks = transition kinds between them (#push moves both scenes left, #fade cross-fades), hs = hold seconds of each scene. One opacity track per mob, so chained fades work. Returns the end time
Fluent builder for the stitch visual (the former class-side method MKTransitions class>>stitch:). Setters: scenes, kinds, hold, dur, start. start: defaults to 0.
"
Class {
	#name : 'MKStitchVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKStitchVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKStitchVisual >> scenes: aValue [
	args at: #scenes put: aValue
]

{ #category : 'parameters' }
MKStitchVisual >> kinds: aValue [
	args at: #kinds put: aValue
]

{ #category : 'parameters' }
MKStitchVisual >> hold: aValue [
	args at: #hold put: aValue
]

{ #category : 'parameters' }
MKStitchVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'parameters' }
MKStitchVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKStitchVisual >> build [
	^ self stitch: (self param: #tl) scenes: (self param: #scenes) kinds: (self param: #kinds) hold: (self param: #hold) dur: (self param: #dur) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKStitchVisual >> stitch: tl scenes: ss kinds: ks hold: hs dur: du start: t [
	"scene stitcher with Remotion TransitionSeries timing: each next scene starts when the previous hold ends minus the transition time, so the transition overlaps both. ss = array of mob arrays, ks = transition kinds between them (#push moves both scenes left, #fade cross-fades), hs = hold seconds of each scene. One opacity track per mob, so chained fades work. Returns the end time"
	| starts n |
	n := ss size. starts := OrderedCollection new. starts add: t.
	1 to: n - 1 do: [:i | starts add: (starts at: i) + (hs at: i) - du ].
	ss doWithIndex: [:sc :i | | fin fout tin tout |
		fin := i > 1 and: [ (ks at: i - 1) = #fade ]. fout := i < n and: [ (ks at: i) = #fade ].
		tin := starts at: i. tout := i < n ifTrue: [ starts at: i + 1 ] ifFalse: [ 0 ].
		(fin or: [ fout ]) ifTrue: [ | kk |
			kk := OrderedCollection new.
			fin ifTrue: [ kk add: { 0. { 0 } }. kk add: { tin. { 0 } }. kk add: { tin + du. { 1 } } ] ifFalse: [ kk add: { 0. { 1 } } ].
			fout ifTrue: [ kk add: { tout. { 1 } }. kk add: { tout + du. { 0 } } ].
			sc do: [:m | | k | k := MKKeys on: m. k keys: kk asArray kind: #opacity. tl play: k at: 0 ] ] ].
	1 to: n - 1 do: [:i | (ks at: i) = #push ifTrue: [ | d |
		d := -1920@0.
		(ss at: i + 1) do: [:m | tl play: ((MKShift on: m) by: d negated; dur: 0.01; yourself) at: 0.002 ].
		(ss at: i) do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: (starts at: i + 1) ].
		(ss at: i + 1) do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: (starts at: i + 1) ] ] ].
	^ (starts at: n) + (hs at: n)
]
