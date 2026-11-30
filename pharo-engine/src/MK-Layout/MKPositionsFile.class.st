"
The positions file: JSON that stores where every node of a drawing sits. Format mk-positions, version 1. Units: px, anchor: node centre, yAxis: down, origin: top-left of the frame (the same space the video draws in and Roassal uses, so no flip is needed between them). Holds layout name, canvas rectangle, and per node x, y, w, h, pinned. Renderers use it when present (mergedWith:ids: fills missing nodes from the auto layout, never leaving it partial); the editor writes it; move:to: edits it numerically.
"
Class {
	#name : 'MKPositionsFile',
	#superclass : 'Object',
	#instVars : [
		'result',
		'canvas',
		'layoutName',
		'pinned'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKPositionsFile class >> new [
	^ super new initFile
]

{ #category : 'instance creation' }
MKPositionsFile class >> fromResult: aResult canvas: aRectangle [
	^ self new result: aResult copyResult; canvas: aRectangle; yourself
]

{ #category : 'initialization' }
MKPositionsFile >> initFile [
	pinned := Set new. layoutName := ''. canvas := 0 @ 0 corner: 1920 @ 1080
]

{ #category : 'accessing' }
MKPositionsFile >> result [
	^ result
]

{ #category : 'accessing' }
MKPositionsFile >> result: aResult [
	result := aResult
]

{ #category : 'accessing' }
MKPositionsFile >> canvas [
	"frame rectangle the positions belong to"
	^ canvas
]

{ #category : 'accessing' }
MKPositionsFile >> canvas: aRect [
	canvas := aRect
]

{ #category : 'accessing' }
MKPositionsFile >> layoutName [
	^ (layoutName isEmpty and: [ result notNil ]) ifTrue: [ result name ] ifFalse: [ layoutName ]
]

{ #category : 'accessing' }
MKPositionsFile >> layoutName: aString [
	layoutName := aString
]

{ #category : 'accessing' }
MKPositionsFile >> pinned [
	^ pinned
]

{ #category : 'accessing' }
MKPositionsFile >> isPinned: id [
	^ pinned includes: id
]

{ #category : 'accessing' }
MKPositionsFile >> positionOf: id [
	^ result at: id
]

{ #category : 'editing' }
MKPositionsFile >> move: id to: aPoint [
	"numeric edit: sets the centre (frame pixels, y down) and pins the node"
	(result includesId: id) ifFalse: [ self error: 'unknown node ', id printString ].
	result at: id put: aPoint. pinned add: id
]

{ #category : 'editing' }
MKPositionsFile >> nudge: id by: aPoint [
	self move: id to: (result at: id) + aPoint
]

{ #category : 'editing' }
MKPositionsFile >> missingFrom: ids [
	"ids that the file does not hold"
	^ ids reject: [:id | result includesId: id ]
]

{ #category : 'editing' }
MKPositionsFile >> extraIn: ids [
	"ids in the file that the drawing does not have"
	^ result ids reject: [:id | ids includes: id ]
]

{ #category : 'editing' }
MKPositionsFile >> mergedWith: auto ids: ids [
	"complete result for ids: file positions where present, else the auto layout (never partial). Answers the merged result; its warning names the ids that came from auto."
	| out miss |
	out := auto copyResult. miss := OrderedCollection new.
	ids do: [:id |
		(result includesId: id)
			ifTrue: [ out at: id put: (result at: id) ]
			ifFalse: [ miss add: id ] ].
	out name: self layoutName.
	miss isEmpty ifFalse: [ out warning: 'positions file lacks ', miss size printString, ' node(s): ', (miss first: (3 min: miss size)) asArray printString, ' (auto layout used for them)' ].
	^ out
]

{ #category : 'json' }
MKPositionsFile >> asDictionary [
	| nodes canv |
	nodes := OrderedDictionary new.
	result ids sort do: [:id | | p s |
		p := result at: id. s := result sizeOf: id.
		nodes at: id put: (OrderedDictionary new at: 'x' put: (p x roundTo: 0.01) asFloat; at: 'y' put: (p y roundTo: 0.01) asFloat; at: 'w' put: (s x roundTo: 0.01) asFloat; at: 'h' put: (s y roundTo: 0.01) asFloat; at: 'pinned' put: (pinned includes: id); yourself) ].
	canv := OrderedDictionary new at: 'x' put: canvas left; at: 'y' put: canvas top; at: 'width' put: canvas width; at: 'height' put: canvas height; yourself.
	^ OrderedDictionary new
		at: 'format' put: 'mk-positions'; at: 'version' put: 1;
		at: 'layout' put: self layoutName;
		at: 'unit' put: 'px'; at: 'yAxis' put: 'down'; at: 'anchor' put: 'centre'; at: 'origin' put: 'frame top-left';
		at: 'canvas' put: canv; at: 'nodes' put: nodes; yourself
]

{ #category : 'json' }
MKPositionsFile >> json [
	^ STON toJsonStringPretty: self asDictionary
]

{ #category : 'json' }
MKPositionsFile >> writeTo: aPath [
	| f |
	f := aPath asFileReference. f ensureDelete. f ensureCreateFile.
	f writeStreamDo: [:w | w nextPutAll: self json; lf ].
	^ f
]

{ #category : 'json' }
MKPositionsFile class >> fromJson: aString [
	"parses and VALIDATES: format, version <= 1, yAxis down, unit px, anchor centre, canvas, numeric x / y for every node; errors name the problem"
	| d file nodes c |
	d := STON fromString: aString.
	(d isKindOf: Dictionary) ifFalse: [ self error: 'positions file: not a JSON object' ].
	(d at: 'format' ifAbsent: [ nil ]) = 'mk-positions' ifFalse: [ self error: 'positions file: format is not mk-positions' ].
	((d at: 'version' ifAbsent: [ 0 ]) between: 1 and: 1) ifFalse: [ self error: 'positions file: unsupported version ', (d at: 'version' ifAbsent: [ nil ]) printString ].
	(d at: 'yAxis' ifAbsent: [ nil ]) = 'down' ifFalse: [ self error: 'positions file: only yAxis down is supported' ].
	(d at: 'unit' ifAbsent: [ nil ]) = 'px' ifFalse: [ self error: 'positions file: only unit px is supported' ].
	(d at: 'anchor' ifAbsent: [ nil ]) = 'centre' ifFalse: [ self error: 'positions file: only anchor centre is supported' ].
	file := self new. c := d at: 'canvas' ifAbsent: [ self error: 'positions file: no canvas' ].
	file canvas: ((c at: 'x') @ (c at: 'y') extent: (c at: 'width') @ (c at: 'height')).
	file result: (MKLayoutResult new name: (d at: 'layout' ifAbsent: [ '' ]); yourself).
	file layoutName: (d at: 'layout' ifAbsent: [ '' ]).
	nodes := d at: 'nodes' ifAbsent: [ self error: 'positions file: no nodes' ].
	nodes keys sort do: [:id | | n |
		n := nodes at: id.
		((n at: 'x' ifAbsent: [ nil ]) isNumber and: [ (n at: 'y' ifAbsent: [ nil ]) isNumber ]) ifFalse: [ self error: 'positions file: node ', id printString, ' has no numeric x and y' ].
		file result at: id put: (n at: 'x') @ (n at: 'y') size: ((n at: 'w' ifAbsent: [ 0 ]) @ (n at: 'h' ifAbsent: [ 0 ])).
		(n at: 'pinned' ifAbsent: [ false ]) == true ifTrue: [ file pinned add: id ] ].
	^ file
]

{ #category : 'json' }
MKPositionsFile class >> readFrom: aPath [
	^ self fromJson: aPath asFileReference contents
]
