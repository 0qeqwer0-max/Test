"
Spec scene kind erdMove: nodes moved by numbers (nudge: by:) and pinned. The base positions file is read, the moves are applied, and the result goes to the PINNED file, which every later render reads, so the video is the same each time. Parameters: moves (list of {node name. by: {dx. dy}}, required), heading, caption, seconds.
"
Class {
	#name : 'MKErdMoveTemplate',
	#superclass : 'MKErdSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKErdMoveTemplate class >> kind [
	^ #erdMove
]

{ #category : 'accessing' }
MKErdMoveTemplate >> moves [
	^ scene at: 'moves' ifAbsent: [ self error: 'erdMove needs a moves list: { node name. by: { dx. dy } }' ]
]

{ #category : 'accessing' }
MKErdMoveTemplate >> idsFor: aName [
	"ids of the node and of the attributes that hang on it (found on a throw-away visual, nothing is drawn)"
	| probe |
	probe := (MKErdVisual on: MKTimeline new) model: spec model; collectNodes.
	^ probe nodeIdsOf: aName withOwned: true
]

{ #category : 'timing' }
MKErdMoveTemplate >> autoSeconds [
	^ 5
]

{ #category : 'accessing' }
MKErdMoveTemplate >> defaultCaption [
	^ 'moved: ', (self moves inject: '' into: [:s :mv | | by |
		by := mv at: 'by'.
		s isEmpty ifTrue: [ (mv at: 'node'), ' by ', (by at: 1) printString, ' @ ', (by at: 2) printString ]
			ifFalse: [ s, '; ', (mv at: 'node'), ' by ', (by at: 1) printString, ' @ ', (by at: 2) printString ] ]), ' - saved in the pinned file, so every render draws the same' 
]

{ #category : 'building' }
MKErdMoveTemplate >> build [
	| tl file v info |
	tl := MKTimeline new.
	self ensureBaseFile.
	file := MKPositionsFile readFrom: self baseFile.
	self moves do: [:mv | | by ids |
		by := mv at: 'by'.
		ids := self idsFor: (mv at: 'node').
		ids isEmpty ifTrue: [ self error: 'erdMove: no node named ', (mv at: 'node') printString ].
		ids do: [:id | file nudge: id by: ((by at: 1) @ (by at: 2)) ] ].
	file writeTo: spec pinnedPositionsPath.
	self heading: (scene at: 'heading' ifAbsent: [ '2. Move by numbers (pinned)' ]) to: tl.
	v := (MKErdVisual on: tl) model: spec model; layout: spec layout; start: 0; gap: 0; positions: file.
	info := v build.
	self moves do: [:mv | (v nodeIdsOf: (mv at: 'node') withOwned: true) do: [:id | self ringAround: id in: info to: tl from: 0.8 ] ].
	self caption: (scene at: 'caption' ifAbsent: [ self defaultCaption ]) to: tl.
	^ tl sceneSeconds: self plannedSeconds
]
