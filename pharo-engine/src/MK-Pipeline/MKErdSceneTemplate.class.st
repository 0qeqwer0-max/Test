"
Base of the ER scene kinds: builds an MKErdVisual from the spec model with the base positions file, and draws highlight rings.
"
Class {
	#name : 'MKErdSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'accessing' }
MKErdSceneTemplate >> layoutName [
	^ spec layout
]

{ #category : 'accessing' }
MKErdSceneTemplate >> baseFile [
	^ spec basePositionsPath
]

{ #category : 'building' }
MKErdSceneTemplate >> visualOn: tl gap: g start: t [
	"MKErdVisual for the model. Positions: the base positions file when it exists (so hand edits stick; delete it to lay out again), otherwise the auto layout, which is then saved as the base file."
	| v |
	v := (MKErdVisual on: tl) model: spec model; layout: spec layout; start: t; gap: g.
	self baseFile asFileReference exists
		ifTrue: [ v positions: self baseFile ]
		ifFalse: [ v savePositionsTo: self baseFile ].
	^ v
]

{ #category : 'building' }
MKErdSceneTemplate >> ensureBaseFile [
	"the base positions file must exist before a scene reads it: when it does not, the auto layout is computed once and saved (a throw-away visual, nothing is drawn)"
	self baseFile asFileReference exists ifTrue: [ ^ self ].
	(MKErdVisual on: MKTimeline new) model: spec model; layout: spec layout; savePositionsTo: self baseFile; build
]

{ #category : 'building' }
MKErdSceneTemplate >> ringAround: id in: info to: tl from: t [
	| f r |
	f := info at: id.
	r := MKMob circle: ((f at: 2) max: (f at: 3)) / 2 + 12. r at: f first. r stroke: Color white. r width: 4.
	tl add: r. MKToolkit fade: r tl: tl from: t to: nil. ^ r
]
