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
	^ Color r: 0.95 g: 0.78 b: 0.3
]

{ #category : 'accessing' }
MKSceneTemplate >> grey [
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
	| l |
	l := MKToolkit label: aString size: px color: col at: aPoint.
	tl add: l. MKToolkit fade: l tl: tl from: t to: nil. ^ l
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
