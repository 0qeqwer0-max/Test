"
A scene made from the spec: one subclass per kind (title, erdBuildUp, erdHighlight, erdMove, erdPinned, outro), looked up by kind. A template reads its parameters from the scene dictionary of the spec, fills every missing one from the model (captions, timing, node names) and answers a built scene. Add a kind by subclassing and answering kind.
"
Class {
	#name : 'MKSceneTemplate',
	#superclass : 'Object',
	#instVars : [
		'spec',
		'scene'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKSceneTemplate class >> kind [
	"symbol used as kind in a spec file; subclasses answer their own"
	^ nil
]

{ #category : 'instance creation' }
MKSceneTemplate class >> forKind: aSymbol [
	^ self allSubclasses detect: [:c | c kind = aSymbol ] ifNone: [ self error: 'unknown scene kind ', aSymbol printString, '; known: ', (self allSubclasses collect: [:c | c kind ]) asArray printString ]
]

{ #category : 'instance creation' }
MKSceneTemplate class >> spec: aSpec scene: aDictionary [
	^ self new setSpec: aSpec scene: aDictionary
]

{ #category : 'initialization' }
MKSceneTemplate >> setSpec: aSpec scene: aDictionary [
	spec := aSpec. scene := aDictionary
]

{ #category : 'accessing' }
MKSceneTemplate >> param: aKey default: aValue [
	^ scene at: aKey ifAbsent: [ aValue ]
]

{ #category : 'accessing' }
MKSceneTemplate >> model [
	^ spec model
]

{ #category : 'accessing' }
MKSceneTemplate >> gold [
	(scene at: 'light' ifAbsent: [ false ]) ifTrue: [ ^ Color r: 0.45 g: 0.27 b: 0.05 ].
	^ Color r: 0.95 g: 0.78 b: 0.3
]

{ #category : 'accessing' }
MKSceneTemplate >> grey [
	(scene at: 'light' ifAbsent: [ false ]) ifTrue: [ ^ Color r: 0.22 g: 0.24 b: 0.30 ].
	^ Color r: 0.7 g: 0.75 b: 0.9
]

{ #category : 'timing' }
MKSceneTemplate >> plannedSeconds [
	"scene length without building it (seconds entry wins)"
	^ scene at: 'seconds' ifAbsent: [ self autoSeconds ]
]

{ #category : 'timing' }
MKSceneTemplate >> autoSeconds [
	^ self subclassResponsibility
]

{ #category : 'building' }
MKSceneTemplate >> build [
	"answers the scene (timeline with its length) for MKNRenderTool"
	^ self subclassResponsibility
]

{ #category : 'helpers' }
MKSceneTemplate >> addLabel: aString size: px color: col at: aPoint to: tl from: t [
	^ self addLabel: aString size: px color: col at: aPoint to: tl from: t to: nil
]

{ #category : 'helpers' }
MKSceneTemplate >> addLabel: aString size: px color: col at: aPoint to: tl from: t to: t1 [
	"t1 nil = the label stays; a number = it leaves at t1"
	| l |
	l := (self hasArabic: aString)
		ifTrue: [ (Smalltalk at: #MKMob) arText: aString size: px ]
		ifFalse: [ MKToolkit label: aString size: px color: col at: aPoint ].
	"Arabic (Pango) text is anchored by its layout box, so at: would run it off the right edge; fitAt: centres the ink"
	(self hasArabic: aString) ifTrue: [ l fitAt: aPoint. l stroke: col ].
	tl addFixed: l. MKToolkit fade: l tl: tl from: t to: t1. ^ l
]

{ #category : 'helpers' }
MKSceneTemplate >> heading: aString to: tl [
	^ self addLabel: aString size: 46 color: self gold at: 960 @ 45 to: tl from: 0
]

{ #category : 'helpers' }
MKSceneTemplate >> caption: aString to: tl [
	"the bottom caption; anything that is not a String is printed first, so a wrong type shows as text instead of breaking the render"
	| text |
	text := aString isString ifTrue: [ aString ] ifFalse: [ aString printString ].
	^ self addLabel: text size: (text size > 80 ifTrue: [ 30 ] ifFalse: [ 34 ]) color: self grey at: 960 @ 1050 to: tl from: 0
]

{ #category : 'helpers' }
MKSceneTemplate >> hasArabic: aString [
	^ aString anySatisfy: [:c | c asInteger between: 16r600 and: 16r6FF ]
]

{ #category : 'helpers' }
MKSceneTemplate >> colorNamed: aKey [
	"a name (gold, green, red, grey, white) or {r. g. b} with 0..1 parts"
	aKey isString ifFalse: [ ^ Color r: (aKey at: 1) g: (aKey at: 2) b: (aKey at: 3) ].
	aKey = 'gold' ifTrue: [ ^ self gold ].
	aKey = 'green' ifTrue: [ ^ Color r: 0.3 g: 0.8 b: 0.5 ].
	aKey = 'red' ifTrue: [ ^ Color r: 1.0 g: 0.38 b: 0.35 ].
	aKey = 'grey' ifTrue: [ ^ Color r: 0.6 g: 0.65 b: 0.75 ].
	aKey = 'white' ifTrue: [ ^ Color white ].
	aKey = 'blue' ifTrue: [ ^ Color r: 0.4 g: 0.8 b: 1 ].
	aKey = 'bg' ifTrue: [ ^ Color r: 0.07 g: 0.09 b: 0.15 ].
	^ self error: 'unknown colour ', aKey printString, ' (gold, green, red, grey, white, blue, bg or [r,g,b])'
]

{ #category : 'helpers' }
MKSceneTemplate >> pointAt: aKey default: aPoint [
	| v |
	v := scene at: aKey ifAbsent: [ ^ aPoint ].
	^ (v at: 1) @ (v at: 2)
]

{ #category : 'helpers' }
MKSceneTemplate >> decorate: tl [
	"the parts every generic scene may carry: heading, texts (list of text/size/color/at/from) and caption"
	(scene at: 'heading' ifAbsent: [ nil ]) ifNotNil: [:h | self addLabel: h size: 52 color: self gold at: 960 @ 90 to: tl from: 0 ].
	(scene at: 'texts' ifAbsent: [ #() ]) do: [:t |
		self addLabel: (t at: 'text') size: (t at: 'size' ifAbsent: [ 44 ]) color: (self colorNamed: (t at: 'color' ifAbsent: [ 'white' ])) at: (t at: 'at' ifAbsent: [ { 960. 540 } ]) first @ (t at: 'at' ifAbsent: [ { 960. 540 } ]) last to: tl from: (t at: 'from' ifAbsent: [ 0 ]) ].
	(scene at: 'caption' ifAbsent: [ nil ]) ifNotNil: [:c | self addLabel: c size: 40 color: (self colorNamed: 'grey') at: 960 @ (scene at: 'captionY' ifAbsent: [ 920 ]) to: tl from: 0 ].
	(scene at: 'captions' ifAbsent: [ #() ]) do: [:c | | at |
		at := c at: 'at' ifAbsent: [ { 960. 1040 } ].
		self addLabel: (c at: 'text') size: (c at: 'size' ifAbsent: [ 34 ]) color: (self colorNamed: (c at: 'color' ifAbsent: [ 'grey' ])) at: (at at: 1) @ (at at: 2) to: tl from: (c at: 'from' ifAbsent: [ 0 ]) to: (c at: 'to' ifAbsent: [ nil ]) ].
	(scene at: 'chips' ifAbsent: [ #() ]) do: [:c | | at |
		at := c at: 'at' ifAbsent: [ { 960. 540 } ].
		(Smalltalk at: #MKDiagrams) chip: tl text: (c at: 'text') size: (c at: 'size' ifAbsent: [ 40 ]) color: (self colorNamed: (c at: 'color' ifAbsent: [ 'white' ])) stroke: (self colorNamed: (c at: 'stroke' ifAbsent: [ 'gold' ])) fill: (self colorNamed: (c at: 'fill' ifAbsent: [ 'bg' ])) at: (at at: 1) @ (at at: 2) from: (c at: 'from' ifAbsent: [ 0 ]) to: (c at: 'to' ifAbsent: [ nil ]) ]
]

{ #category : 'sources' }
MKSceneTemplate >> lineIn: lines matching: aString from: start [
	^ (start to: lines size) detect: [:i | (lines at: i) includesSubstring: aString ] ifNone: [ self error: 'no line contains ', aString printString ]
]

{ #category : 'sources' }
MKSceneTemplate >> sourceLines [
	"text lines of the scene: code (inline list) or file (relative to the spec file), cut with from (first line holding it) and until (the line before the first later line holding it, blank lines at the end dropped)"
	| all a b |
	all := (scene includesKey: 'code')
		ifTrue: [ (scene at: 'code') collect: [:l | l asString ] ]
		ifFalse: [ (spec resolvePath: (scene at: 'file' ifAbsent: [ self error: 'scene needs code (a list of lines) or file' ])) asFileReference contents lines asArray ].
	a := 1. b := all size.
	(scene at: 'from' ifAbsent: [ nil ]) ifNotNil: [:f | a := self lineIn: all matching: f from: 1 ].
	(scene at: 'until' ifAbsent: [ nil ]) ifNotNil: [:u |
		b := (self lineIn: all matching: u from: a) - 1.
		[ b > a and: [ (all at: b) trimBoth isEmpty ] ] whileTrue: [ b := b - 1 ] ].
	^ (all copyFrom: a to: b) asArray
]

{ #category : 'sources' }
MKSceneTemplate >> lineRef: ref in: lines [
	"a line number, or a text that the line holds"
	^ ref isInteger ifTrue: [ ref ] ifFalse: [ self lineIn: lines matching: ref from: 1 ]
]

{ #category : 'sources' }
MKSceneTemplate >> selection: ref in: lines [
	"which lines: a list of numbers, {block: name} (create table name up to the line that starts with a closing bracket), {find: text} (one line), {from: text, toEnd: true}"
	| a b |
	ref isString ifTrue: [ ^ { self lineRef: ref in: lines } ].
	ref isDictionary ifFalse: [ ^ ref asArray ].
	(ref includesKey: 'block') ifTrue: [
		a := self lineIn: lines matching: 'create table ', (ref at: 'block') from: 1.
		b := (a to: lines size) detect: [:i | ((lines at: i) beginsWith: ');') ] ifNone: [ lines size ].
		^ (a to: b) asArray ].
	(ref includesKey: 'find') ifTrue: [ ^ { self lineIn: lines matching: (ref at: 'find') from: 1 } ].
	(ref includesKey: 'from') ifTrue: [ ^ ((self lineIn: lines matching: (ref at: 'from') from: 1) to: lines size) asArray ].
	^ self error: 'lines: expected a list, block, find or from'
]
