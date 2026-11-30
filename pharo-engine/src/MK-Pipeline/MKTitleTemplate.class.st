"
Spec scene kind title: big text (default: the spec title) and a subtitle (default: the model summary).
"
Class {
	#name : 'MKTitleTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKTitleTemplate class >> kind [
	^ #title
]

{ #category : 'timing' }
MKTitleTemplate >> autoSeconds [
	^ (MKAutoTiming readSeconds: (scene at: 'text' ifAbsent: [ spec title ]), (scene at: 'subtitle' ifAbsent: [ self defaultSubtitle ])) max: 3
]

{ #category : 'building' }
MKTitleTemplate >> build [
	| tl t sub |
	tl := MKTimeline new.
	self decorate: tl.
	t := scene at: 'text' ifAbsent: [ spec title ]. sub := scene at: 'subtitle' ifAbsent: [ self defaultSubtitle ].
	self addLabel: t size: (t size > 24 ifTrue: [ 80 ] ifFalse: [ 100 ]) color: self gold at: 960 @ 450 to: tl from: 0.
	self addLabel: sub size: 44 color: self grey at: 960 @ 580 to: tl from: 0.4.
	^ tl sceneSeconds: self plannedSeconds
]

{ #category : 'accessing' }
MKTitleTemplate >> defaultSubtitle [
	^ spec model isNil ifTrue: [ '' ] ifFalse: [ spec model summary ]
]
