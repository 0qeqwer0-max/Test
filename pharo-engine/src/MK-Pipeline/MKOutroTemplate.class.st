"
Spec scene kind outro: one closing line.
"
Class {
	#name : 'MKOutroTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKOutroTemplate class >> kind [
	^ #outro
]

{ #category : 'timing' }
MKOutroTemplate >> autoSeconds [
	^ (MKAutoTiming readSeconds: (scene at: 'text' ifAbsent: [ self defaultText ])) max: 3
]

{ #category : 'accessing' }
MKOutroTemplate >> defaultText [
	^ 'Edit the spec file, render again'
]

{ #category : 'building' }
MKOutroTemplate >> build [
	| tl |
	tl := MKTimeline new.
	self decorate: tl.
	self addLabel: (scene at: 'text' ifAbsent: [ self defaultText ]) size: 64 color: self gold at: 960 @ 500 to: tl from: 0.
	^ tl sceneSeconds: self plannedSeconds
]
