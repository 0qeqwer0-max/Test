"
Fallback layout strategy that needs no external program: force layout plus an overlap push-apart pass. Used by MKLayoutEngine when Graphviz is missing or fails.
"
Class {
	#name : 'MKNativeLayout',
	#superclass : 'Object',
	#instVars : [
		'ids',
		'edges',
		'sizes'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKNativeLayout class >> ids: ids edges: es sizes: sz [
	^ self new setIds: ids edges: es sizes: sz
]

{ #category : 'initialization' }
MKNativeLayout >> setIds: i edges: e sizes: s [
	ids := i. edges := e. sizes := s
]

{ #category : 'running' }
MKNativeLayout >> layout [
	"fallback with no external program: the existing force layout (springs + repulsion), then a push-apart pass so node boxes do not overlap. Deterministic for the same input."
	| res idx es snaps last pad |
	res := MKLayoutResult new name: 'native'.
	ids isEmpty ifTrue: [ ^ res ].
	idx := Dictionary new. ids doWithIndex: [:id :i | idx at: id put: i ].
	es := (edges select: [:e | (idx includesKey: e first) and: [ idx includesKey: (e at: 2) ] ]) collect: [:e | { idx at: e first. idx at: (e at: 2) } ].
	ids size = 1
		ifTrue: [ last := { 0 @ 0 } ]
		ifFalse: [ snaps := (MKForceLayout nodes: ids size edges: es radius: 260 every: 20) compute. last := snaps last ].
	ids doWithIndex: [:id :i | res at: id put: (last at: i) size: (sizes at: id ifAbsent: [ 100 @ 50 ]) ].
	res spreadApartBy: 24.
	^ res
]
