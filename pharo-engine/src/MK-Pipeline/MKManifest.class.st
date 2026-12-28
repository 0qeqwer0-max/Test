"
The provenance manifest of one rendered video: which spec file, which engine sources, which output file, and a digest of every frame that was encoded. MKSpecRenderJob writes one next to its output (out.mp4.build.json); check: re-hashes the tree and the output and fails when a source, the spec or the video no longer matches what the manifest says, or when the frame list has been edited (the chain digest covers every entry). The same manifest also drives the strict render mode: with MK_STRICT=1 a second render compares each frame against the recorded digest and stops at the first frame that is not in the manifest.
"
Class {
	#name : 'MKManifest',
	#superclass : 'Object',
	#instVars : [
		'format',
		'version',
		'generated',
		'engine',
		'specPath',
		'specHash',
		'sources',
		'outputPath',
		'outputHash',
		'outputBytes',
		'frameHashes',
		'frameCount',
		'frameAlgorithm',
		'chain'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKManifest class >> forSpec: aSpecPath output: anOutputPath [
	^ self new
		setSpec: aSpecPath;
		setOutput: anOutputPath;
		yourself
]

{ #category : 'reading' }
MKManifest class >> readFrom: aPath [
	| d m |
	d := STON fromString: aPath asFileReference contents.
	m := self new.
	m fromDictionary: d.
	^ m
]

{ #category : 'checking' }
MKManifest class >> check: aPath [
	"answers a Dictionary: 'path', 'ok', 'problems', 'frames', 'sources'"
	| m problems d |
	problems := OrderedCollection new.
	d := Dictionary new.
	d at: 'path' put: aPath asString.
	(aPath asFileReference exists)
		ifFalse: [
			d at: 'ok' put: false.
			d at: 'problems' put: (Array with: 'manifest not found: ', aPath asString).
			^ d ].
	m := [ self readFrom: aPath ]
		on: Error
		do: [ :e |
			d at: 'ok' put: false.
			d at: 'problems' put: (Array with: 'manifest unreadable: ', e messageText).
			^ d ].
	problems := m problemsAgainstDisk.
	d at: 'ok' put: problems isEmpty.
	d at: 'problems' put: problems asArray.
	d at: 'frames' put: m frames size.
	d at: 'sources' put: m sources size.
	d at: 'output' put: m outputPath.
	^ d
]

{ #category : 'accessing' }
MKManifest >> format [ ^ format ]
{ #category : 'accessing' }
MKManifest >> version [ ^ version ]
{ #category : 'accessing' }
MKManifest >> generated [ ^ generated ]
{ #category : 'accessing' }
MKManifest >> engine [ ^ engine ]
{ #category : 'accessing' }
MKManifest >> engine: aPath [ engine := aPath ifNotNil: [ :p | p asString ] ]
{ #category : 'accessing' }
MKManifest >> specPath [ ^ specPath ]
{ #category : 'accessing' }
MKManifest >> specHash [ ^ specHash ]
{ #category : 'accessing' }
MKManifest >> sources [ ^ sources ifNil: [ sources := OrderedCollection new ] ]
{ #category : 'accessing' }
MKManifest >> outputPath [ ^ outputPath ]
{ #category : 'accessing' }
MKManifest >> outputHash [ ^ outputHash ]
{ #category : 'accessing' }
MKManifest >> outputBytes [ ^ outputBytes ]
{ #category : 'accessing' }
MKManifest >> frames [ ^ frameHashes ifNil: [ frameHashes := OrderedCollection new ] ]
{ #category : 'accessing' }
MKManifest >> frameAlgorithm [ ^ frameAlgorithm ]
{ #category : 'accessing' }
MKManifest >> frameCount [ ^ frameCount ]

{ #category : 'accessing' }
MKManifest >> chain [ ^ chain ]

{ #category : 'initialization' }
MKManifest >> initialize [
	super initialize.
	format := 'mk-manifest'.
	version := 1.
	generated := DateAndTime now printString.
	frameHashes := OrderedCollection new.
	sources := OrderedCollection new.
	frameAlgorithm := MKFrameHash algorithm
]

{ #category : 'building' }
MKManifest >> setSpec: aPath [
	specPath := aPath ifNotNil: [ :p | p asString ].
	specHash := self class fileHash: specPath.
	^ self
]

{ #category : 'building' }
MKManifest >> setOutput: aPath [
	outputPath := aPath ifNotNil: [ :p | p asString ].
	^ self
]

{ #category : 'building' }
MKManifest >> hashSourcesFrom: aRoot [
	"every .st under aRoot/src, relative paths, sorted, one digest each"
	| root files |
	root := aRoot ifNil: [ MKNativeLibrary engineRoot ] ifNotNil: [ :r | r asFileReference ].
	root ifNil: [ ^ self ].
	engine := root fullName.
	files := self class stFilesUnder: root / 'src'.
	files := files asSortedCollection: [ :a :b | a fullName <= b fullName ].
	sources := OrderedCollection new.
	files do: [ :f | | rel |
		rel := self class relativePathOf: f under: root.
		sources add: (Array with: rel with: (self class fileHash: f fullName)) ].
	^ self
]

{ #category : 'building' }
MKManifest >> addFrame: aByteArray [
	"one entry per encoded frame; nil bytes records nothing and is refused"
	aByteArray ifNil: [ ^ self ].
	frameHashes add: (MKFrameHash hashBytes: aByteArray using: frameAlgorithm).
	^ self
]

{ #category : 'building' }
MKManifest >> frameCount: anInteger [
	frameCount := anInteger
]

{ #category : 'building' }
MKManifest >> seal [
	"hash the output file and the frame list as they stand now"
	chain := self frameChain.
	outputHash := self class fileHash: outputPath.
	outputBytes := (outputPath notNil and: [ outputPath asFileReference exists ])
		ifTrue: [ outputPath asFileReference size ]
		ifFalse: [ nil ].
	^ self
]

{ #category : 'testing' }
MKManifest >> frameChain [
	^ MKFrameHash chain: (self frames select: [ :h | h notNil ])
]

{ #category : 'testing' }
MKManifest >> verifyFrame: aByteArray index: anInteger [
	"strict render: answers nil when the frame matches the manifest, or a problem string"
	| h want |
	frameAlgorithm = 'none' ifTrue: [ ^ nil ].
	anInteger > self frames size ifTrue: [ ^ 'frame ', anInteger printString, ' is not in the manifest (it has ', self frames size printString, ')' ].
	h := MKFrameHash hashBytes: aByteArray using: frameAlgorithm.
	want := self frames at: anInteger.
	^ h = want
		ifTrue: [ nil ]
		ifFalse: [ 'frame ', anInteger printString, ' differs: manifest ', want printString, ' rendered ', h printString ]
]

{ #category : 'testing' }
MKManifest >> problemsAgainstDisk [
	| problems root |
	problems := OrderedCollection new.
	format = 'mk-manifest' ifFalse: [ problems add: 'not a mk-manifest: ', format printString ].
	version = 1 ifFalse: [ problems add: 'unsupported manifest version ', version printString ].
	specPath ifNotNil: [
		(specPath asFileReference exists)
			ifFalse: [ problems add: 'spec missing: ', specPath ]
			ifTrue: [ (self class fileHash: specPath) = specHash ifFalse: [ problems add: 'spec changed: ', specPath ] ] ].
	root := engine ifNil: [ nil ] ifNotNil: [ :p | p asFileReference ].
	(root isNil or: [ root exists not ]) ifTrue: [ root := MKNativeLibrary engineRoot ].
	self sources do: [ :pair | | path full |
		path := pair first. full := root isNil ifTrue: [ path ] ifFalse: [ (root / path) fullName ].
		(full asFileReference exists)
			ifFalse: [ problems add: 'source missing: ', path ]
			ifTrue: [ (self class fileHash: full) = pair second ifFalse: [ problems add: 'source changed: ', path ] ] ].
	outputPath ifNotNil: [
		(outputPath asFileReference exists)
			ifFalse: [ problems add: 'output missing: ', outputPath ]
			ifTrue: [ (self class fileHash: outputPath) = outputHash ifFalse: [ problems add: 'output changed: ', outputPath ] ] ].
	frameCount ifNotNil: [
		frameCount = self frames size ifFalse: [
			problems add: 'frame count ', frameCount printString, ' but ', self frames size printString, ' frame hashes' ] ].
	(frameHashes notEmpty and: [ self frameChain isNil ]) ifTrue: [
		problems add: 'frame hashes present but the chain cannot be computed' ].
	(chain notNil and: [ self frameChain notNil and: [ chain ~= self frameChain ] ]) ifTrue: [
		problems add: 'frame list edited: chain ', chain printString, ' but the hashes give ', self frameChain printString ].
	^ problems
]

{ #category : 'converting' }
MKManifest >> asDictionary [
	^ MKJsonSafe of: (OrderedDictionary new
		at: 'format' put: format;
		at: 'version' put: version;
		at: 'generated' put: generated;
		at: 'engine' put: engine;
		at: 'spec' put: (OrderedDictionary new
			at: 'path' put: specPath;
			at: 'sha256' put: specHash;
			yourself);
		at: 'sources' put: (self sources collect: [ :pair |
			OrderedDictionary new at: 'path' put: pair first; at: 'sha256' put: pair second; yourself ]);
		at: 'output' put: (OrderedDictionary new
			at: 'path' put: outputPath;
			at: 'bytes' put: outputBytes;
			at: 'sha256' put: outputHash;
			yourself);
		at: 'frames' put: (OrderedDictionary new
			at: 'count' put: (frameCount ifNil: [ self frames size ]);
			at: 'algorithm' put: frameAlgorithm;
			at: 'chain' put: (chain ifNil: [ self frameChain ]);
			at: 'hashes' put: self frames asArray;
			yourself);
		yourself)
]

{ #category : 'converting' }
MKManifest >> fromDictionary: d [
	format := d at: 'format' ifAbsent: [ nil ].
	version := d at: 'version' ifAbsent: [ nil ].
	generated := d at: 'generated' ifAbsent: [ nil ].
	engine := d at: 'engine' ifAbsent: [ nil ].
	specPath := (d at: 'spec' ifAbsent: [ Dictionary new ]) at: 'path' ifAbsent: [ nil ].
	specHash := (d at: 'spec' ifAbsent: [ Dictionary new ]) at: 'sha256' ifAbsent: [ nil ].
	sources := OrderedCollection new.
	((d at: 'sources' ifAbsent: [ #() ]) ifNil: [ #() ]) do: [ :e |
		sources add: (Array with: (e at: 'path' ifAbsent: [ nil ]) with: (e at: 'sha256' ifAbsent: [ nil ])) ].
	outputPath := (d at: 'output' ifAbsent: [ Dictionary new ]) at: 'path' ifAbsent: [ nil ].
	outputHash := (d at: 'output' ifAbsent: [ Dictionary new ]) at: 'sha256' ifAbsent: [ nil ].
	outputBytes := (d at: 'output' ifAbsent: [ Dictionary new ]) at: 'bytes' ifAbsent: [ nil ].
	frameCount := (d at: 'frames' ifAbsent: [ Dictionary new ]) at: 'count' ifAbsent: [ nil ].
	frameAlgorithm := (d at: 'frames' ifAbsent: [ Dictionary new ]) at: 'algorithm' ifAbsent: [ 'none' ].
	chain := (d at: 'frames' ifAbsent: [ Dictionary new ]) at: 'chain' ifAbsent: [ nil ].
	frameHashes := OrderedCollection new.
	(((d at: 'frames' ifAbsent: [ Dictionary new ]) at: 'hashes' ifAbsent: [ #() ]) ifNil: [ #() ])
		do: [ :h | frameHashes add: h ].
	^ self
]

{ #category : 'writing' }
MKManifest >> writeTo: aPath [
	| f |
	f := aPath asFileReference.
	f parent ensureCreateDirectory.
	f writeStreamDo: [ :s | s nextPutAll: (STON toJsonStringPretty: self asDictionary) ].
	^ f fullName
]

{ #category : 'printing' }
MKManifest >> printOn: aStream [
	super printOn: aStream.
	aStream nextPutAll: ' (', self frames size printString, ' frames, ', self sources size printString, ' sources)'
]

{ #category : 'private' }
MKManifest class >> fileHash: aPath [
	| bytes |
	aPath ifNil: [ ^ nil ].
	aPath asFileReference exists ifFalse: [ ^ nil ].
	bytes := aPath asFileReference binaryReadStreamDo: [ :s | s upToEnd ].
	^ MKFrameHash hashBytes: bytes
]

{ #category : 'private' }
MKManifest class >> relativePathOf: aFile under: aRoot [
	| full base |
	full := aFile fullName.
	base := aRoot fullName.
	^ (full beginsWith: base, '/')
		ifTrue: [ full copyFrom: base size + 2 to: full size ]
		ifFalse: [ full ]
]

{ #category : 'private' }
MKManifest class >> stFilesUnder: aDirectory [
	"every .st file below aDirectory, recursively"
	| out walk |
	out := OrderedCollection new.
	walk := nil.
	walk := [ :dir | | children |
		children := [ dir children ] on: Error do: [ :e | #() ].
		children do: [ :f |
			f isDirectory
				ifTrue: [ walk value: f ]
				ifFalse: [ f extension = 'st' ifTrue: [ out add: f ] ] ] ].
	(aDirectory exists) ifTrue: [ walk value: aDirectory ].
	^ out
]
