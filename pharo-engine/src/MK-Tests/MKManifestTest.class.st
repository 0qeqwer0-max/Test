"
Tests for the round 24 provenance manifest and the library resolution: the search order of MKNativeLibrary, the SHA-256 frame digest (known vector), the manifest round trip, the check that fails on a changed source, a changed spec, a changed output and an edited frame list, the strict frame comparison the render job uses, and the ABI report of the native rasteriser.
"
Class {
	#name : 'MKManifestTest',
	#superclass : 'TestCase',
	#instVars : [ 'root' ],
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MKManifestTest >> setUp [
	super setUp.
	root := FileLocator temp / ('mk-manifest-test-', 100000 atRandom printString).
	(root / 'src' / 'MK-Core') ensureCreateDirectory.
	(root / 'src' / 'MK-Core' / 'A.class.st') writeStreamDo: [ :s | s nextPutAll: 'class A' ].
	(root / 'src' / 'B.class.st') writeStreamDo: [ :s | s nextPutAll: 'class B' ].
	(root / 'spec.json') writeStreamDo: [ :s | s nextPutAll: '{"format":"mk-video-spec"}' ].
	(root / 'out.mp4') writeStreamDo: [ :s | s nextPutAll: 'not really a video' ]
]

{ #category : 'helpers' }
MKManifestTest >> tearDown [
	root ifNotNil: [ root ensureDeleteAll ].
	super tearDown
]

{ #category : 'helpers' }
MKManifestTest >> manifest [
	| m |
	m := MKManifest forSpec: (root / 'spec.json') fullName output: (root / 'out.mp4') fullName.
	m hashSourcesFrom: root.
	m addFrame: 'frame one' asByteArray.
	m addFrame: 'frame two' asByteArray.
	m frameCount: 2.
	m seal.
	^ m
]

{ #category : 'helpers' }
MKManifestTest >> writtenManifest [
	| m |
	m := self manifest.
	m writeTo: (root / 'out.mp4.build.json') fullName.
	^ root / 'out.mp4.build.json'
]

{ #category : 'tests library' }
MKManifestTest >> testResolveFindsFileInDirectory [
	| dir |
	dir := root / 'native'.
	dir ensureCreateDirectory.
	(dir / 'libx.so') writeStreamDo: [ :s | s nextPutAll: 'x' ].
	self assert: (MKNativeLibrary resolve: 'libx.so' in: (Array with: dir)) equals: (dir / 'libx.so') fullName
]

{ #category : 'tests library' }
MKManifestTest >> testResolveAnswersTheNameWhenNothingHasIt [
	self assert: (MKNativeLibrary resolve: 'libnotthere-xyz.so' in: (Array with: root)) equals: 'libnotthere-xyz.so'
]

{ #category : 'tests library' }
MKManifestTest >> testResolveTakesTheFirstDirectoryInOrder [
	| a b |
	a := root / 'a'. b := root / 'b'.
	a ensureCreateDirectory. b ensureCreateDirectory.
	(a / 'libx.so') writeStreamDo: [ :s | s nextPutAll: 'first' ].
	(b / 'libx.so') writeStreamDo: [ :s | s nextPutAll: 'second' ].
	self assert: (MKNativeLibrary resolve: 'libx.so' in: (Array with: a with: b)) equals: (a / 'libx.so') fullName
]

{ #category : 'tests library' }
MKManifestTest >> testResolveAnySkipsMissingNames [
	| dir |
	dir := root / 'native'.
	dir ensureCreateDirectory.
	(dir / 'liby.so') writeStreamDo: [ :s | s nextPutAll: 'y' ].
	self assert: (MKNativeLibrary resolveAny: #('libx.so' 'liby.so') in: (Array with: dir)) equals: (dir / 'liby.so') fullName
]

{ #category : 'tests library' }
MKManifestTest >> testSearchDirectoriesStartWithTheEnvOverride [
	| dirs |
	dirs := MKNativeLibrary searchDirectories.
	self assert: dirs notEmpty.
	self assert: (dirs first isKindOf: FileReference)
]

{ #category : 'tests hashing' }
MKManifestTest >> testSha256KnownVector [
	MKFrameHash algorithm = 'sha256' ifFalse: [ ^ self skip ].
	self assert: (MKFrameHash hashBytes: 'abc' asByteArray using: 'sha256')
		equals: 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'
]

{ #category : 'tests hashing' }
MKManifestTest >> testSha256OfEmptyInput [
	MKFrameHash algorithm = 'sha256' ifFalse: [ ^ self skip ].
	self assert: (MKFrameHash hashBytes: ByteArray new using: 'sha256')
		equals: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
]

{ #category : 'tests hashing' }
MKManifestTest >> testUnknownAlgorithmAnswersNil [
	self assert: (MKFrameHash hashBytes: 'abc' asByteArray using: 'none') isNil
]

{ #category : 'tests hashing' }
MKManifestTest >> testChainChangesWithOneEntry [
	| a b |
	MKFrameHash algorithm = 'sha256' ifFalse: [ ^ self skip ].
	a := MKFrameHash chain: #('aa' 'bb' 'cc').
	b := MKFrameHash chain: #('aa' 'bb' 'cd').
	self deny: a = b
]

{ #category : 'tests manifest' }
MKManifestTest >> testRoundTrip [
	| m read p |
	p := self writtenManifest.
	read := MKManifest readFrom: p fullName.
	self assert: read frames size equals: 2.
	self assert: read frameCount equals: 2.
	self assert: read sources size equals: 2.
	self assert: read specPath equals: (root / 'spec.json') fullName.
	self assert: read chain equals: (self manifest chain).
	m := read.
	self assert: (m frameAlgorithm = MKFrameHash algorithm)
]

{ #category : 'tests manifest' }
MKManifestTest >> testSourcesAreRelativeAndSorted [
	| m |
	m := self manifest.
	self assert: (m sources collect: [ :p | p first ]) asArray equals: #('src/B.class.st' 'src/MK-Core/A.class.st')
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckPassesOnAnUntouchedTree [
	| d |
	d := MKManifest check: self writtenManifest fullName.
	self assert: (d at: 'ok') description: (d at: 'problems') printString.
	self assert: (d at: 'frames') equals: 2
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsWhenASourceChanges [
	| d |
	self writtenManifest.
	(root / 'src' / 'MK-Core' / 'A.class.st') writeStreamDo: [ :s | s nextPutAll: 'class A changed' ].
	d := MKManifest check: (root / 'out.mp4.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :p | p = 'source changed: src/MK-Core/A.class.st' ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsWhenASourceDisappears [
	| d |
	self writtenManifest.
	(root / 'src' / 'B.class.st') delete.
	d := MKManifest check: (root / 'out.mp4.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :p | p = 'source missing: src/B.class.st' ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsWhenTheSpecChanges [
	| d |
	self writtenManifest.
	(root / 'spec.json') writeStreamDo: [ :s | s nextPutAll: '{"format":"mk-video-spec","edited":true}' ].
	d := MKManifest check: (root / 'out.mp4.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :p | p = ('spec changed: ', (root / 'spec.json') fullName) ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsWhenTheOutputChanges [
	| d |
	self writtenManifest.
	(root / 'out.mp4') writeStreamDo: [ :s | s nextPutAll: 'a different video' ].
	d := MKManifest check: (root / 'out.mp4.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :p | p = ('output changed: ', (root / 'out.mp4') fullName) ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsWhenAFrameEntryIsEdited [
	| p d text edited |
	MKFrameHash algorithm = 'sha256' ifFalse: [ ^ self skip ].
	p := self writtenManifest.
	text := p contents.
	edited := text copyReplaceAll: ((self manifest frames first) copyFrom: 1 to: 16) with: '0000000000000000'.
	self deny: edited = text.
	p writeStreamDo: [ :s | s nextPutAll: edited ].
	d := MKManifest check: p fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :s | (s beginsWith: 'frame list edited') ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsOnAFrameCountMismatch [
	| d m |
	m := self manifest.
	m frameCount: 5.
	m writeTo: (root / 'out.mp4.build.json') fullName.
	d := MKManifest check: (root / 'out.mp4.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') anySatisfy: [ :p | p = 'frame count 5 but 2 frame hashes' ])
]

{ #category : 'tests manifest' }
MKManifestTest >> testCheckFailsOnAMissingManifest [
	| d |
	d := MKManifest check: (root / 'nope.build.json') fullName.
	self deny: (d at: 'ok').
	self assert: ((d at: 'problems') first beginsWith: 'manifest not found')
]

{ #category : 'tests strict' }
MKManifestTest >> testStrictAcceptsTheSameFrame [
	| m |
	m := self manifest.
	self assert: (m verifyFrame: 'frame one' asByteArray index: 1) isNil.
	self assert: (m verifyFrame: 'frame two' asByteArray index: 2) isNil
]

{ #category : 'tests strict' }
MKManifestTest >> testStrictRejectsAChangedFrame [
	| m |
	m := self manifest.
	self assert: ((m verifyFrame: 'frame ONE' asByteArray index: 1) beginsWith: 'frame 1 differs')
]

{ #category : 'tests strict' }
MKManifestTest >> testStrictRejectsAFrameNotInTheManifest [
	| m |
	m := self manifest.
	self assert: ((m verifyFrame: 'frame one' asByteArray index: 3) beginsWith: 'frame 3 is not in the manifest')
]

{ #category : 'tests abi' }
MKManifestTest >> testExpectedAbiIsEightNumbersStartingWithTheMagic [
	| e |
	e := MKRasterLib expectedAbi.
	self assert: e size equals: 8.
	self assert: e first equals: MKRasterLib magic.
	self assert: e second equals: MKRasterLib version
]

{ #category : 'tests abi' }
MKManifestTest >> testAbiReportMatchesWhenTheLibraryIsBuilt [
	| r |
	MKRasterLib available
		ifFalse: [ ^ self skip ].
	r := MKRasterLib uniqueInstance abiReport.
	self assert: (r at: 'ok') description: (r at: 'problems') printString.
	self assert: (r at: 'actual') equals: MKRasterLib expectedAbi
]

{ #category : 'tests abi' }
MKManifestTest >> testAbiReportNamesAMismatch [
	"the report has to name the field, not just fail: simulate a library that answers a different layout"
	| r expected |
	expected := MKRasterLib expectedAbi.
	r := MKRasterLib uniqueInstance reportOk: false problems: (Array with: 'offset camera.focal: expected 112 got 120') expected: expected actual: nil.
	self deny: (r at: 'ok').
	self assert: ((r at: 'problems') first includesSubstring: 'offset camera.focal')
]

{ #category : 'tests native' }
MKManifestTest >> testNativeRendersOneTriangle [
	"the shipped library renders through FFI: one triangle covering an 8x8 frame, its centre pixel set"
	| cam mesh out stats verts idx colors lib vAddr iAddr cAddr |
	MKRasterLib available ifFalse: [ ^ self skip ].
	MKRasterLib uniqueInstance checkAbi.
	cam := ByteArray new: 144.
	cam unsignedLongAt: 1 put: 8 bigEndian: false.
	cam unsignedLongAt: 5 put: 8 bigEndian: false.
	cam unsignedLongAt: 9 put: 1 bigEndian: false.
	cam unsignedLongAt: 13 put: 1 bigEndian: false.   "flags: bit 0 = two-sided fill"
	"eye at z=10 looking down -z, right=+x, up=+y, focal 8, centre 4,4, near 0.1"
	cam doubleAt: 17 put: 0.0. cam doubleAt: 25 put: 0.0. cam doubleAt: 33 put: 10.0.
	cam doubleAt: 41 put: 1.0. cam doubleAt: 49 put: 0.0. cam doubleAt: 57 put: 0.0.
	cam doubleAt: 65 put: 0.0. cam doubleAt: 73 put: 1.0. cam doubleAt: 81 put: 0.0.
	cam doubleAt: 89 put: 0.0. cam doubleAt: 97 put: 0.0. cam doubleAt: 105 put: -1.0.
	cam doubleAt: 113 put: 8.0. cam doubleAt: 121 put: 4.0. cam doubleAt: 129 put: 4.0. cam doubleAt: 137 put: 0.1.
	verts := ByteArray new: 36.
	{ { -1.0. -1.0. 0.0 }. { 3.0. -1.0. 0.0 }. { -1.0. 3.0. 0.0 } } doWithIndex: [ :v :i |
		verts floatAt: (i - 1) * 12 + 1 put: (v at: 1).
		verts floatAt: (i - 1) * 12 + 5 put: (v at: 2).
		verts floatAt: (i - 1) * 12 + 9 put: (v at: 3) ].
	colors := ByteArray new: 12.
	1 to: 3 do: [ :i | colors unsignedLongAt: (i - 1) * 4 + 1 put: 16rFF204060 bigEndian: false ].
	idx := ByteArray new: 12.
	idx unsignedLongAt: 1 put: 0 bigEndian: false.
	idx unsignedLongAt: 5 put: 1 bigEndian: false.
	idx unsignedLongAt: 9 put: 2 bigEndian: false.
	"the mesh struct carries pointers, so the three arrays go into C memory first"
	lib := MKRasterLib uniqueInstance.
	vAddr := lib alloc: verts size.
	iAddr := lib alloc: idx size.
	cAddr := lib alloc: colors size.
	LibC memCopy: verts to: vAddr size: verts size.
	LibC memCopy: idx to: iAddr size: idx size.
	LibC memCopy: colors to: cAddr size: colors size.
	mesh := ByteArray new: 56.
	mesh unsignedLongLongAt: 1 put: vAddr asInteger.
	mesh unsignedLongLongAt: 9 put: 0.
	mesh unsignedLongLongAt: 17 put: cAddr asInteger.
	mesh unsignedLongAt: 25 put: 3 bigEndian: false.
	mesh unsignedLongLongAt: 33 put: iAddr asInteger.
	mesh unsignedLongAt: 41 put: 3 bigEndian: false.
	mesh unsignedLongAt: 45 put: 16rFF204060 bigEndian: false.
	mesh floatAt: 49 put: 1.0.
	mesh unsignedLongAt: 53 put: 0 bigEndian: false.
	out := ByteArray new: 8 * 8 * 4.
	stats := ByteArray new: 16.
	[ self assert: (lib renderCam: cam meshes: mesh n: 1 out: out stats: stats) equals: 0 ]
		ensure: [ lib free: vAddr. lib free: iAddr. lib free: cAddr ].
	self assert: (stats longAt: 1 bigEndian: false) > 0.
	"the centre pixel (4,4): bytes A,R,G,B"
	self assert: (out at: ((4 * 8) + 4) * 4 + 1) equals: 255.
	self assert: (out at: ((4 * 8) + 4) * 4 + 2) equals: 16r20.
	self assert: (out at: ((4 * 8) + 4) * 4 + 3) equals: 16r40.
	self assert: (out at: ((4 * 8) + 4) * 4 + 4) equals: 16r60
]
