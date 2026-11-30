"
Spec scene kind table: a table of rows with optional highlighted cells. Parameters: rows (list of lists, first row is the header), at, colW, size, start, gap, highlight (list of [row, column]), heading, texts, caption, seconds (default 8).
"
Class {
	#name : 'MKTableSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKTableSceneTemplate class >> kind [
	^ #table
]

{ #category : 'timing' }
MKTableSceneTemplate >> autoSeconds [
	^ 8
]

{ #category : 'building' }
MKTableSceneTemplate >> build [
	| tl |
	tl := MKTimeline new.
	self decorate: tl.
	(Smalltalk at: #MKDiagrams) table: tl rows: ((scene at: 'rows') collect: [:r | r asArray ]) asArray at: (self pointAt: 'at' default: 100 @ 270) colW: (scene at: 'colW' ifAbsent: [ 440 ]) size: (scene at: 'size' ifAbsent: [ 34 ]) start: (scene at: 'start' ifAbsent: [ 0.5 ]) gap: (scene at: 'gap' ifAbsent: [ 0.5 ]) highlight: ((scene at: 'highlight' ifAbsent: [ #() ]) collect: [:h | h asArray ]) asArray.
	^ tl sceneSeconds: self plannedSeconds
]
