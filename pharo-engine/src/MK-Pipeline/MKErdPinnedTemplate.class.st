"
Spec scene kind erdPinned: shows the pinned entries of the positions file as JSON lines, generated from the file. Parameters: heading, caption, lines (overrides the generated lines), seconds.
"
Class {
	#name : 'MKErdPinnedTemplate',
	#superclass : 'MKErdSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKErdPinnedTemplate class >> kind [
	^ #erdPinned
]

{ #category : 'timing' }
MKErdPinnedTemplate >> autoSeconds [
	^ 5
]

{ #category : 'accessing' }
MKErdPinnedTemplate >> pinnedIds [
	"ids of the nodes the pinned file marks pinned, sorted"
	| d nodes |
	self pinnedPositionsPath asFileReference exists ifFalse: [ ^ #() ].
	d := MKPositionsFile readFrom: self pinnedPositionsPath.
	nodes := d asDictionary at: 'nodes'.
	^ (nodes keys select: [:k | ((nodes at: k) at: 'pinned') == true ]) asSortedCollection asArray
]

{ #category : 'accessing' }
MKErdPinnedTemplate >> lines [
	"the pinned entries of the positions file, as text lines"
	| d nodes ids all lines |
	self pinnedPositionsPath asFileReference exists ifFalse: [ ^ { 'no pinned file yet: the erdMove scene writes it' } ].
	d := MKPositionsFile readFrom: self pinnedPositionsPath.
	nodes := d asDictionary at: 'nodes'.
	all := nodes keys.
	ids := self pinnedIds.
	lines := OrderedCollection new.
	lines add: '"format": "mk-positions", "version": 1, "layout": "', (d layoutName ifNil: [ '' ]), '",'.
	ids do: [:id | | n |
		n := nodes at: id.
		lines add: '"', id, '": {"x":', (n at: 'x') printString, ', "y":', (n at: 'y') printString, ', "pinned": true},' ].
	lines add: '... ', (all size - ids size) printString, ' more nodes, "pinned": false'.
	^ lines asArray
]

{ #category : 'accessing' }
MKErdPinnedTemplate >> pinnedPositionsPath [
	^ spec pinnedPositionsPath
]

{ #category : 'building' }
MKErdPinnedTemplate >> build [
	| tl lines |
	tl := MKTimeline new.
	self heading: (scene at: 'heading' ifAbsent: [ '3. Pinned: the file keeps it' ]) to: tl.
	lines := scene at: 'lines' ifAbsent: [ self lines ].
	lines doWithIndex: [:ln :i | | m |
		m := MKToolkit mono: ln size: 34 color: Color white at: 150 @ (300 + (i * 72)).
		tl add: m. MKToolkit fade: m tl: tl from: 0.3 + (i * 0.35) to: nil ].
	self caption: (scene at: 'caption' ifAbsent: [ 'positions file -> drawn exactly as saved. Delete it to lay out again; edit x and y to move a node.' ]) to: tl.
	^ tl sceneSeconds: self plannedSeconds
]
