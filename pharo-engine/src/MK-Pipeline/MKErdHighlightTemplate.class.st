"
Spec scene kind erdHighlight: the diagram with white rings around the named entities or relationships and a caption written from the model. Parameters: nodes (list of names, required), heading, caption, seconds.
"
Class {
	#name : 'MKErdHighlightTemplate',
	#superclass : 'MKErdSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKErdHighlightTemplate class >> kind [
	^ #erdHighlight
]

{ #category : 'accessing' }
MKErdHighlightTemplate >> names [
	^ scene at: 'nodes' ifAbsent: [ self error: 'erdHighlight needs a nodes list' ]
]

{ #category : 'accessing' }
MKErdHighlightTemplate >> defaultCaption [
	^ (self names collect: [:n | (self model entityNamed: n) notNil ifTrue: [ self model captionForEntity: n ] ifFalse: [ self model captionForRelationship: n ] ]) first
]

{ #category : 'timing' }
MKErdHighlightTemplate >> autoSeconds [
	^ (MKAutoTiming readSeconds: (scene at: 'caption' ifAbsent: [ self defaultCaption ])) + 1.5
]

{ #category : 'building' }
MKErdHighlightTemplate >> build [
	| tl v info |
	tl := MKTimeline new.
	self heading: (scene at: 'heading' ifAbsent: [ 'Look at: ', (self names inject: '' into: [:s :n | s isEmpty ifTrue: [ n ] ifFalse: [ s, ', ', n ] ]) ]) to: tl.
	v := self visualOn: tl gap: 0 start: 0.
	info := v build.
	self names do: [:n | (v nodeIdsOf: n withOwned: false) do: [:id | self ringAround: id in: info to: tl from: 0.8 ] ].
	self caption: (scene at: 'caption' ifAbsent: [ self defaultCaption ]) to: tl.
	^ tl sceneSeconds: self plannedSeconds
]
