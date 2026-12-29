"
One video described by data: a title, an MKErdModel, layout and positions file paths, output path, frame size, fps and a list of scenes (kind plus its parameters). It builds the scenes through MKSceneTemplate and renders them with MKNRenderTool, so a video is written as a small JSON file that can be edited and rendered again: writeTo:, readFrom:, describe, timelines (build only, for tests), render. Format mk-video-spec, version 1.
"
Class {
	#name : 'MKVideoSpec',
	#superclass : 'Object',
	#instVars : [
		'title',
		'model',
		'layout',
		'basePath',
		'pinnedPath',
		'outPath',
		'width',
		'height',
		'fps',
		'defaultPath',
		'defaultAa',
		'scenes',
		'sourceDir'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKVideoSpec class >> forErd: aModel [
	"a complete default video for an ER model: title, build-up, highlight of the first relationship, a numeric move, the pinned file, outro"
	| s |
	s := self new.
	s model: aModel.
	s title: 'ER diagram'.
	aModel relationships notEmpty ifTrue: [ s addScene: (OrderedDictionary new at: 'kind' put: 'erdHighlight'; at: 'nodes' put: { aModel relationships first first }; yourself) ].
	aModel entityNames notEmpty ifTrue: [ s addScene: (OrderedDictionary new at: 'kind' put: 'erdMove'; at: 'moves' put: { OrderedDictionary new at: 'node' put: aModel entityNames first; at: 'by' put: { 140. -30 }; yourself }; yourself) ].
	s addScene: (OrderedDictionary new at: 'kind' put: 'erdPinned'; yourself).
	s addScene: (OrderedDictionary new at: 'kind' put: 'outro'; yourself).
	^ s
]

{ #category : 'instance creation' }
MKVideoSpec class >> new [
	^ super new initSpec
]

{ #category : 'initialization' }
MKVideoSpec >> initSpec [
	| sc |
	title := 'ER diagram'. layout := #sfdp.
	basePath := 'erd_positions.json'. pinnedPath := 'erd_positions_pinned.json'.
	outPath := 'erd_video.mp4'. width := 1920. height := 1080. fps := 20.
	sc := OrderedCollection new.
	sc add: (OrderedDictionary new at: 'kind' put: 'title'; yourself).
	sc add: (OrderedDictionary new at: 'kind' put: 'erdBuildUp'; yourself).
	scenes := sc. sourceDir := ''
]

{ #category : 'accessing' }
MKVideoSpec >> title [
	^ title
]

{ #category : 'accessing' }
MKVideoSpec >> title: aString [
	title := aString
]

{ #category : 'accessing' }
MKVideoSpec >> model [
	^ model
]

{ #category : 'accessing' }
MKVideoSpec >> model: aModel [
	model := aModel
]

{ #category : 'accessing' }
MKVideoSpec >> layout [
	^ layout
]

{ #category : 'accessing' }
MKVideoSpec >> layout: aSymbol [
	layout := aSymbol
]

{ #category : 'accessing' }
MKVideoSpec >> basePositionsPath [
	^ basePath
]

{ #category : 'accessing' }
MKVideoSpec >> basePositionsPath: aPath [
	basePath := aPath
]

{ #category : 'accessing' }
MKVideoSpec >> pinnedPositionsPath [
	^ pinnedPath
]

{ #category : 'accessing' }
MKVideoSpec >> pinnedPositionsPath: aPath [
	pinnedPath := aPath
]

{ #category : 'accessing' }
MKVideoSpec >> outputPath [
	^ outPath
]

{ #category : 'accessing' }
MKVideoSpec >> outputPath: aPath [
	outPath := aPath
]

{ #category : 'accessing' }
MKVideoSpec >> width [
	^ width
]

{ #category : 'accessing' }
MKVideoSpec >> height [
	^ height
]

{ #category : 'accessing' }
MKVideoSpec >> fps [
	^ fps
]

{ #category : 'accessing' }
MKVideoSpec >> scenes [
	^ scenes
]

{ #category : 'accessing' }
MKVideoSpec >> scenes: aCollection [
	scenes := aCollection asOrderedCollection
]

{ #category : 'scenes' }
MKVideoSpec >> addScene: aDictionary [
	scenes add: aDictionary. ^ aDictionary
]

{ #category : 'scenes' }
MKVideoSpec >> sceneKindAt: i [
	^ (scenes at: i) at: 'kind' ifAbsent: [ 'title' ]
]

{ #category : 'building' }
MKVideoSpec >> templateFor: aDictionary [
	"the project's defaults are the scene's unless the scene names its own: `path` and `aa` at the top of
	the spec are what a whole project renders with, and any scene dictionary overrides either one"
	| d |
	d := aDictionary.
	defaultPath ifNotNil: [ d := d copy. d at: 'path' ifAbsent: [ d at: 'path' put: defaultPath ] ].
	defaultAa ifNotNil: [ d := d copy. d at: 'aa' ifAbsent: [ d at: 'aa' put: defaultAa ] ].
	^ (MKSceneTemplate forKind: ((d at: 'kind' ifAbsent: [ 'title' ]) asSymbol)) spec: self scene: d
]

{ #category : 'building' }
MKVideoSpec >> timelines [
	"builds every scene without rendering, so it can be tested and timed"^ scenes collect: [:d | (self templateFor: d) build ]
]

{ #category : 'building' }
MKVideoSpec >> plannedSeconds [
	^ scenes inject: 0 into: [:s :d | s + (self templateFor: d) plannedSeconds ]
]

{ #category : 'reporting' }
MKVideoSpec >> describe [
	| s t |
	s := WriteStream on: String new.
	s nextPutAll: 'mk-video-spec 1: ', self scenes size printString, ' scenes, ', (self plannedSeconds roundTo: 0.1) printString, ' s, ', width printString, 'x', height printString, ' at ', fps printString, ' fps'; nextPut: Character lf.
	t := 0.
	scenes doWithIndex: [:d :i | | sec |
		sec := (self templateFor: d) plannedSeconds.
		s nextPutAll: '  ', i printString, '. ', (d at: 'kind' ifAbsent: [ 'title' ]), '  ', (sec roundTo: 0.1) printString, ' s  (starts ', (t roundTo: 0.1) printString, ' s)'.
		(d at: 'nodes' ifAbsent: [ nil ]) ifNotNil: [:n | s nextPutAll: '  nodes ', n printString ].
		(d at: 'moves' ifAbsent: [ nil ]) ifNotNil: [:mv |
		s nextPutAll: '  moves ', (mv inject: '' into: [:acc :m | | by |
			by := m at: 'by'.
			acc isEmpty
				ifTrue: [ (m at: 'node'), ' by ', (by at: 1) printString, ' @ ', (by at: 2) printString ]
				ifFalse: [ acc, '; ', (m at: 'node'), ' by ', (by at: 1) printString, ' @ ', (by at: 2) printString ] ]) ].
		s nextPut: Character lf.
		t := t + sec ].
	s nextPutAll: '  output ', outPath.
	^ s contents
]

{ #category : 'rendering' }
MKVideoSpec >> render [
	"builds the scenes and renders the video; answers the output path"
	| tls |
	tls := self timelines.
	Stdio stdout nextPutAll: self describe; nextPut: Character lf; flush.
	MKNRenderTool new render: tls asArray w: width h: height fps: fps to: (self resolvePath: outPath).
	^ outPath
]

{ #category : 'json' }
MKVideoSpec >> asDictionary [
	| d |
	d := OrderedDictionary new
		at: 'format' put: 'mk-video-spec'; at: 'version' put: 1;
		at: 'title' put: title;
		at: 'layout' put: layout asString;
		at: 'positions' put: basePath;
		at: 'pinned' put: pinnedPath;
		at: 'output' put: outPath;
		at: 'width' put: width; at: 'height' put: height; at: 'fps' put: fps;
		yourself.
	model ifNotNil: [ d at: 'model' put: model asDictionary ].
	defaultPath ifNotNil: [ d at: 'path' put: defaultPath ].
	defaultAa ifNotNil: [ d at: 'aa' put: defaultAa ].
	d at: 'scenes' put: scenes asArray.
	^ d
]

{ #category : 'json' }
MKVideoSpec >> json [
	^ STON toJsonStringPretty: (MKJsonSafe of: self asDictionary)
]

{ #category : 'json' }
MKVideoSpec >> writeTo: aPath [
	| f |
	f := aPath asFileReference. f parent ensureCreateDirectory. f ensureDelete. f ensureCreateFile.
	f writeStreamDo: [:w | w nextPutAll: self json; nextPut: Character lf ].
	^ f
]

{ #category : 'json' }
MKVideoSpec class >> fromDictionary: d [
	| s |
	(d at: 'format' ifAbsent: [ nil ]) = 'mk-video-spec' ifFalse: [ self error: 'not an mk-video-spec file' ].
	((d at: 'version' ifAbsent: [ 0 ]) between: 1 and: 1) ifFalse: [ self error: 'unsupported mk-video-spec version' ].
	s := self new.
	s title: (d at: 'title' ifAbsent: [ 'ER diagram' ]).
	s layout: (d at: 'layout' ifAbsent: [ 'sfdp' ]) asSymbol.
	s basePositionsPath: (d at: 'positions' ifAbsent: [ 'erd_positions.json' ]).
	s pinnedPositionsPath: (d at: 'pinned' ifAbsent: [ 'erd_positions_pinned.json' ]).
	s outputPath: (d at: 'output' ifAbsent: [ 'erd_video.mp4' ]).
	(d at: 'model' ifAbsent: [ nil ]) ifNotNil: [:md | s model: (MKErdModel fromDictionary: md) ].
	s width: (d at: 'width' ifAbsent: [ 1920 ]); height: (d at: 'height' ifAbsent: [ 1080 ]); fps: (d at: 'fps' ifAbsent: [ 20 ]).
	s path: (d at: 'path' ifAbsent: [ nil ]).
	s aa: (d at: 'aa' ifAbsent: [ nil ]).
	s scenes: (d at: 'scenes' ifAbsent: [ #() ]).
	^ s
]

{ #category : 'json' }
MKVideoSpec class >> readFrom: aPath [
	| s |
	s := self fromDictionary: (STON fromString: aPath asFileReference contents).
	s sourceDir: aPath asFileReference parent fullName.
	^ s
]

{ #category : 'files' }
MKVideoSpec >> sourceDir [
	^ sourceDir
]

{ #category : 'files' }
MKVideoSpec >> sourceDir: aString [
	sourceDir := aString
]

{ #category : 'files' }
MKVideoSpec >> resolvePath: aString [
	"a relative path in the spec is relative to the folder of the spec file; an absolute one stays"
	^ (aString beginsWith: '/') | sourceDir isEmpty ifTrue: [ aString ] ifFalse: [ (sourceDir asFileReference resolve: aString) fullName ]
]

{ #category : 'instance creation' }
MKVideoSpec class >> forScenes: aCollection [
	"a video with no model: only the scenes that need none (title, outro, codeTour, diff, flow, table, terminal)"
	^ self new scenes: aCollection; yourself
]

{ #category : 'accessing' }
MKVideoSpec >> path [
	"the project's path default ('native', 'pure', or nil for the automatic choice); a scene that names its own wins"
	^ defaultPath
]

{ #category : 'accessing' }
MKVideoSpec >> path: aString [
	defaultPath := aString
]

{ #category : 'accessing' }
MKVideoSpec >> aa [
	"the project's sample count, inherited by every scene that does not name its own"
	^ defaultAa
]

{ #category : 'accessing' }
MKVideoSpec >> aa: n [
	defaultAa := n
]

{ #category : 'accessing' }
MKVideoSpec >> width: n [
	width := n
]

{ #category : 'accessing' }
MKVideoSpec >> height: n [
	height := n
]

{ #category : 'accessing' }
MKVideoSpec >> fps: n [
	fps := n
]

{ #category : 'rendering' }
MKVideoSpec >> renderStill [
	"Render the first scene as one still PNG at the spec's own width and height. The scene is laid out for that canvas (no 1920x1080 scaling), so a large poster stays legible. Answers the output path."
	^ self renderStill: nil
]

{ #category : 'rendering' }
MKVideoSpec >> renderStill: pathOrNil [
	| target |
	scenes isEmpty ifTrue: [ ^ self error: 'no scene to render' ].
	target := self resolvePath: (pathOrNil ifNil: [ self stillPath ]).
	MKNRenderTool new
		renderStill: (self templateFor: scenes first) build
		w: width
		h: height
		to: target.
	^ target
]

{ #category : 'accessing' }
MKVideoSpec >> stillPath [
	"the still target: the spec's own output path with a .png extension"
	| p |
	p := outPath ifNil: [ ^ 'still.png' ].
	^ (p copyUpToLast: $.), '.png'
]
