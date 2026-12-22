"
Spec scene kind tree: a topic tree with a tidy layout and a staged reveal. Parameters: nodes (nested {id. 'label'. {children}} or {id. 'label'}), at, size, dx, dy, direction (down by default, right for a tall poster), start, gap, groups (list of {ids: [...]. at: seconds}), focus (ids to accent), heading, texts, captions, chips, caption, seconds.
Without groups the tree is revealed depth by depth (start + depth * gap). answers plannedSeconds = the last reveal + 1 s, so a scene is never cut before the tree finishes.
"
Class {
	#name : 'MKTreeSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [
		'planned'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKTreeSceneTemplate class >> kind [
	^ #tree
]

{ #category : 'timing' }
MKTreeSceneTemplate >> autoSeconds [
	planned isNil ifTrue: [ self buildTimeline ].
	^ planned
]

{ #category : 'building' }
MKTreeSceneTemplate >> build [
	| tl |
	tl := self buildTimeline.
	^ tl sceneSeconds: (scene at: 'seconds' ifAbsent: [ planned ])
]

{ #category : 'building' }
MKTreeSceneTemplate >> buildTimeline [
	| tl vis last |
	tl := MKTimeline new.
	self decorate: tl.
	vis := (Smalltalk at: #MKTopicTreeVisual) on: tl.
	vis nodes: (scene at: 'nodes').
	vis at: (self pointAt: 'at' default: 960 @ 160).
	vis size: (scene at: 'size' ifAbsent: [ 24 ]).
	vis dx: (scene at: 'dx' ifAbsent: [ 30 ]).
	vis dy: (scene at: 'dy' ifAbsent: [ 110 ]).
	vis start: (scene at: 'start' ifAbsent: [ 0.3 ]).
	vis gap: (scene at: 'gap' ifAbsent: [ 0.4 ]).
	(scene at: 'direction' ifAbsent: [ nil ]) ifNotNil: [:d | vis direction: d ].
	(scene at: 'groups' ifAbsent: [ nil ]) ifNotNil: [:g | vis groups: g ].
	(scene at: 'focus' ifAbsent: [ nil ]) ifNotNil: [:f | vis focus: f ].
	vis build.
	last := 0.
	(scene at: 'groups' ifAbsent: [ #() ]) do: [:g | last := last max: (g at: 'at') asNumber ].
	planned := (last + 1.2) max: 2.
	^ tl
]
