"
Spec scene kind flow: one or more flow diagrams. Parameters: flows (list of {nodes: [[id, label, shape]], edges: [[from, to, label]], at, size, start, gap}), heading, texts, caption, seconds (default 7).
"
Class {
	#name : 'MKFlowSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKFlowSceneTemplate class >> kind [
	^ #flow
]

{ #category : 'timing' }
MKFlowSceneTemplate >> autoSeconds [
	^ 7
]

{ #category : 'building' }
MKFlowSceneTemplate >> build [
	| tl D |
	tl := MKTimeline new.
	self decorate: tl.
	D := Smalltalk at: #MKDiagrams.
	(scene at: 'flows') do: [:f | | p |
		p := f at: 'at' ifAbsent: [ { 960. 400 } ].
		D flow: tl nodes: ((f at: 'nodes') collect: [:n | { n at: 1. n at: 2. (n at: 3 ifAbsent: [ 'box' ]) asSymbol } ]) asArray edges: ((f at: 'edges') collect: [:e | e asArray ]) asArray at: (p at: 1) @ (p at: 2) size: (f at: 'size' ifAbsent: [ 36 ]) start: (f at: 'start' ifAbsent: [ 0.6 ]) gap: (f at: 'gap' ifAbsent: [ 0.8 ]) ].
	^ tl sceneSeconds: self plannedSeconds
]
