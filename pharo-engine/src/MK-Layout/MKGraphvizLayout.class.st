"
Layout strategy that asks Graphviz (dot, neato, fdp or sfdp) for node positions through -Tplain. Writes a temporary dot file, runs the program with LibC, parses the plain text and converts inches / y-up to pixels / y-down once (parsePlain:). Answers nil from layout when Graphviz is missing, so MKLayoutEngine can fall back. dotWithPositions: writes the reverse direction (points, y up, pos with !) for neato -n2.
"
Class {
	#name : 'MKGraphvizLayout',
	#superclass : 'Object',
	#instVars : [
		'engine',
		'ids',
		'edges',
		'sizes',
		'labels'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKGraphvizLayout class >> engine: aSymbol [
	^ self new engine: aSymbol; yourself
]

{ #category : 'instance creation' }
MKGraphvizLayout class >> fdp [
	^ self engine: #fdp
]

{ #category : 'instance creation' }
MKGraphvizLayout class >> dot [
	^ self engine: #dot
]

{ #category : 'instance creation' }
MKGraphvizLayout class >> neato [
	^ self engine: #neato
]

{ #category : 'instance creation' }
MKGraphvizLayout class >> sfdp [
	^ self engine: #sfdp
]

{ #category : 'testing' }
MKGraphvizLayout class >> isAvailable: aSymbol [
	"true when the Graphviz program is on the PATH (runs `command -v`)"
	| out |
	out := [ LibC resultOfCommand: 'command -v ', aSymbol asString ] on: Error do: [:e | '' ].
	^ out notNil and: [ out trimBoth notEmpty ]
]

{ #category : 'parsing' }
MKGraphvizLayout class >> tokensOf: aLine [
	"plain-format tokens: words separated by spaces, double quoted words keep their spaces (and backslash escapes)"
	| out rs w q |
	out := OrderedCollection new. rs := aLine readStream.
	[ rs atEnd ] whileFalse: [
		rs peek = Character space
			ifTrue: [ rs next ]
			ifFalse: [
				w := WriteStream on: String new.
				rs peek = $"
					ifTrue: [ rs next. [ rs atEnd or: [ rs peek = $" ] ] whileFalse: [ q := rs next. (q = $\ and: [ rs peek = $" ]) ifTrue: [ q := rs next ]. w nextPut: q ]. rs atEnd ifFalse: [ rs next ] ]
					ifFalse: [ [ rs atEnd or: [ rs peek = Character space ] ] whileFalse: [ w nextPut: rs next ] ].
				out add: w contents ] ].
	^ out
]

{ #category : 'parsing' }
MKGraphvizLayout class >> parsePlain: aString [
	"Graphviz -Tplain -> MKLayoutResult. CONVERSION: plain is in INCHES with y UP and the origin at the lower left of the drawing (line `graph scale width height`). x_px = x * 72, y_px = (height - y) * 72, so the result is in points/pixels, y DOWN, origin at the top-left of the drawing. Edge control points get the same conversion. Raises an error when the text has no `graph` line."
	| res height lines sawGraph |
	res := MKLayoutResult new. height := 0. sawGraph := false.
	lines := aString lines.
	lines do: [:ln | | t |
		t := self tokensOf: ln.
		t isEmpty ifFalse: [
			t first = 'graph' ifTrue: [ sawGraph := true. height := (t at: 4) asNumber ].
			t first = 'node' ifTrue: [ | id |
				id := t at: 2.
				res at: id put: ((t at: 3) asNumber * 72) @ ((height - (t at: 4) asNumber) * 72) size: ((t at: 5) asNumber * 72) @ ((t at: 6) asNumber * 72) ].
			t first = 'edge' ifTrue: [ | n pts |
				n := (t at: 4) asInteger. pts := OrderedCollection new.
				0 to: n - 1 do: [:i | pts add: ((t at: 5 + (i * 2)) asNumber * 72) @ ((height - (t at: 6 + (i * 2)) asNumber) * 72) ].
				res routes at: (res routeKey: (t at: 2) to: (t at: 3)) put: pts asArray ] ] ].
	sawGraph ifFalse: [ self error: 'not a Graphviz plain drawing' ].
	^ res
]

{ #category : 'accessing' }
MKGraphvizLayout >> engine [
	^ engine
]

{ #category : 'accessing' }
MKGraphvizLayout >> engine: aSymbol [
	engine := aSymbol
]

{ #category : 'accessing' }
MKGraphvizLayout >> name [
	^ engine asString
]

{ #category : 'accessing' }
MKGraphvizLayout >> ids: aCollection [
	ids := aCollection
]

{ #category : 'accessing' }
MKGraphvizLayout >> edges: aCollection [
	"collection of {fromId. toId} or {fromId. toId. wantedLengthInPixels}; the length is the spring length for neato and sfdp (written as len); dot and fdp ignore it (fdp gave many edge crossings with len in the school example)"
	edges := aCollection
]

{ #category : 'accessing' }
MKGraphvizLayout >> sizes: aDictionary [
	"id -> width @ height in pixels (points); nodes are written fixedsize"
	sizes := aDictionary
]

{ #category : 'accessing' }
MKGraphvizLayout >> labels: aDictionary [
	"id -> display text; only used by dotWithPositions:"
	labels := aDictionary
]

{ #category : 'dot' }
MKGraphvizLayout >> quote: aString [
	^ '"', (aString copyReplaceAll: '"' with: '\"'), '"'
]

{ #category : 'dot' }
MKGraphvizLayout >> dotSource [
	"graph (undirected) for neato / fdp / sfdp, digraph for dot. Node names are the (quoted) ids, so spaces in labels never split a node."
	| s directed |
	directed := engine = #dot.
	s := WriteStream on: String new.
	s nextPutAll: (directed ifTrue: [ 'digraph' ] ifFalse: [ 'graph' ]); nextPutAll: ' mk {'; lf.
	s nextPutAll: ' node [shape=box fixedsize=true label=""];'; lf.
	(engine = #neato or: [ engine = #sfdp ]) ifTrue: [ s nextPutAll: ' overlap=false;'; lf ].
	ids do: [:id | | sz |
		sz := sizes at: id ifAbsent: [ 100 @ 50 ].
		s nextPutAll: ' '; nextPutAll: (self quote: id); nextPutAll: ' [width='; nextPutAll: (sz x / 72) asFloat printString; nextPutAll: ' height='; nextPutAll: (sz y / 72) asFloat printString; nextPutAll: '];'; lf ].
	edges do: [:e |
		s nextPutAll: ' '; nextPutAll: (self quote: e first); nextPutAll: (directed ifTrue: [ ' -> ' ] ifFalse: [ ' -- ' ]); nextPutAll: (self quote: (e at: 2)).
		(e size > 2 and: [ (e at: 3) isNumber and: [ directed not and: [ engine ~= #fdp ] ] ]) ifTrue: [ s nextPutAll: ' [len='; nextPutAll: ((e at: 3) / 72) asFloat printString; nextPut: $] ].
		s nextPut: $;; lf ].
	s nextPut: $}; lf.
	^ s contents
]

{ #category : 'dot' }
MKGraphvizLayout >> dotWithPositions: aResult [
	"dot text for `neato -n2` that reproduces a layout: pos is in POINTS with y UP, so pos = x, -y (same convention as the user\'s ERDGraph export, but with 1 decimal instead of truncation). EVERY node needs a pos (neato -n2 fails with `has no position` otherwise), so ids missing from aResult raise an error here."
	| s |
	s := WriteStream on: String new.
	s nextPutAll: 'graph mk {'; lf; nextPutAll: ' node [shape=box fixedsize=true];'; lf.
	ids do: [:id | | p sz |
		p := aResult at: id. sz := aResult sizeOf: id.
		s nextPutAll: ' '; nextPutAll: (self quote: id); nextPutAll: ' [label='; nextPutAll: (self quote: (labels isNil ifTrue: [ id ] ifFalse: [ labels at: id ifAbsent: [ id ] ])); nextPutAll: ' width='; nextPutAll: (sz x / 72) asFloat printString; nextPutAll: ' height='; nextPutAll: (sz y / 72) asFloat printString; nextPutAll: ' pos="'; nextPutAll: (p x asFloat roundTo: 0.1) printString; nextPut: $,; nextPutAll: (p y negated asFloat roundTo: 0.1) printString; nextPutAll: '!"];'; lf ].
	edges do: [:e | s nextPutAll: ' '; nextPutAll: (self quote: e first); nextPutAll: ' -- '; nextPutAll: (self quote: (e at: 2)); nextPutAll: ';'; lf ].
	s nextPut: $}; lf.
	^ s contents
]

{ #category : 'running' }
MKGraphvizLayout >> layout [
	"runs the engine and answers an MKLayoutResult, or nil when the program is missing or fails (the caller decides about the fallback)"
	| dir file out res |
	(self class isAvailable: engine) ifFalse: [ ^ nil ].
	dir := FileLocator temp. file := dir / ('mk_layout_', UUID new asString36, '.dot').
	^ [ [ file ensureCreateFile. file writeStreamDo: [:w | w nextPutAll: self dotSource ].
		out := LibC resultOfCommand: engine asString, ' -Tplain "', file fullName, '"'.
		res := self class parsePlain: out.
		res name: engine asString.
		(ids allSatisfy: [:id | res includesId: id ]) ifFalse: [ nil ] ifTrue: [ res ] ]
			on: Error do: [:e | nil ] ]
			ensure: [ file ensureDelete ]
]

{ #category : 'running' }
MKGraphvizLayout >> render: aResult labels: aLabelDictionary to: aPath [
	"neato -n2 -Tpng picture of aResult (a check picture, not the video render). Answers true when the file was written."
	| file |
	labels := aLabelDictionary.
	file := FileLocator temp / ('mk_pos_', UUID new asString36, '.dot').
	^ [ file ensureCreateFile. file writeStreamDo: [:w | w nextPutAll: (self dotWithPositions: aResult) ].
		LibC resultOfCommand: 'neato -n2 -Tpng "', file fullName, '" -o "', aPath, '"'.
		aPath asFileReference exists ] ensure: [ file ensureDelete ]
]
