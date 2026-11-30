"
Spec scene kind erdBuildUp: the diagram appears shape by shape. Parameters: heading, caption, gap, seconds (all optional; defaults from the model and MKAutoTiming).
"
Class {
	#name : 'MKErdBuildUpTemplate',
	#superclass : 'MKErdSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKErdBuildUpTemplate class >> kind [
	^ #erdBuildUp
]

{ #category : 'accessing' }
MKErdBuildUpTemplate >> gap [
	^ scene at: 'gap' ifAbsent: [ MKAutoTiming gapForNodes: self model nodeCount ]
]

{ #category : 'timing' }
MKErdBuildUpTemplate >> autoSeconds [
	^ MKAutoTiming buildSecondsNodes: self model nodeCount gap: self gap
]

{ #category : 'building' }
MKErdBuildUpTemplate >> build [
	| tl existed |
	tl := MKTimeline new.
	existed := self baseFile asFileReference exists.
	self heading: (scene at: 'heading' ifAbsent: [ existed ifTrue: [ '1. Layout from the positions file' ] ifFalse: [ '1. Auto layout (', self layoutName asString, ')' ] ]) to: tl.
	(self visualOn: tl gap: self gap start: 0.3) build.
	self caption: (scene at: 'caption' ifAbsent: [ self model summary ]) to: tl.
	^ tl sceneSeconds: self plannedSeconds
]
