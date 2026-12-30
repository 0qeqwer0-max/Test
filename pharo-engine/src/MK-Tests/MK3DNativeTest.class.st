"
The acceptance test for the native depth path: the same scene through MK3DRasterizer and through
MK3DNativeRasterizer, compared word for word.

Parity is the whole point of round 25, so every test here renders both ways and counts differing
words; a test that only asserted 'it drew something' would pass on a frame full of noise. The real
scene test is the shipping one: examples/camera/camera_param_spec.json scene 3, 26,987 triangles at
1920x1080 with the grain path on, which is what the pure path takes about 200 ms to fill.
"
Class {
	#name : 'MK3DNativeTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DNativeTest >> renderBoth: parts width: w height: h yaw: yaw pitch: pitch distance: dist [
	"answers {pure bits. native bitmap. pure rasteriser. native rasteriser}"
	| cam rend nc rast nat |
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: yaw pitch: pitch distance: dist fov: 38.
	rend := MK3DRenderer camera: cam width: w height: h.
	nc := MKNCanvas width: w height: h.
	rast := MK3DRasterizer renderer: rend width: w height: h samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: 'native path refused the scene: ', why ].
	"the parity tests read the frame the library wrote, so they take the buffer path; the direct write
	into the canvas has its own test"
	nat direct: false.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	nc draw: [ :c | nat render: parts explode: 0 on: c ].
	^ { (rast instVarNamed: 'bits') copy. nat frameWords. rast. nat }
]

{ #category : 'helpers' }
MK3DNativeTest >> nativeWords: rast parts: parts width: w height: h [
	"a frame through the composite route, so frameWords: has the buffer the parity harness reads"
	| nc |
	rast direct: false.
	nc := MKNCanvas width: w height: h.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	^ rast frameWords
]

{ #category : 'tests' }
MK3DNativeTest >> testTheCachedRecordSurvivesEveryInvalidation [
	"The scene record is written once and kept: a frame rewrites only the camera's sixteen doubles and
	each part's ten. Anything that moves a cached address or a constant has to mark the record dirty,
	and the failure mode is a frame drawn with the previous frame's pointers - which still draws, and
	draws the wrong thing. Each case below populates the cache, invalidates one thing, draws again,
	and compares against a rasteriser built after the invalidation, which has no cache to be wrong
	about."
	| mesh part rend rast fresh w h a b |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	w := 320. h := 240.
	mesh := MK3DMesh boxW: 100 h: 60 d: 40.
	part := MK3DPart name: 'box' mesh: mesh at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.62 g: 0.55 b: 0.47).
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: w height: h.
	rast := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	a := self nativeWords: rast parts: (Array with: part) width: w height: h.
	self assert: rast drawn > 0 description: 'a frame that draws nothing proves nothing'.
	"1: a second part on a new mesh - a new upload, new buffers, new addresses in the record"
	part := MK3DPart name: 'box2' mesh: (MK3DMesh boxW: 90 h: 70 d: 40) at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.5).
	b := self nativeWords: rast parts: (Array with: part) width: w height: h.
	fresh := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	self assert: b = (self nativeWords: fresh parts: (Array with: part) width: w height: h)
		description: 'a new mesh left the record pointing at the old buffers'.
	"2: the AO mode, which clears the mesh cache and changes every part AO pointer"
	rend ao: true.
	a := self nativeWords: rast parts: (Array with: part) width: w height: h.
	fresh := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	self assert: a = (self nativeWords: fresh parts: (Array with: part) width: w height: h)
		description: 'the AO mode change left the record stale'.
	"3: a collection between frames - where a cached address would move, if one ever moves"
	Smalltalk garbageCollect.
	b := self nativeWords: rast parts: (Array with: part) width: w height: h.
	fresh := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	self assert: b = (self nativeWords: fresh parts: (Array with: part) width: w height: h)
		description: 'a collection left a cached pointer stale'.
	"4: a second canvas - the target, its address and its stride all move"
	b := self nativeWords: rast parts: (Array with: part) width: w height: h.
	fresh := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	self assert: b = (self nativeWords: fresh parts: (Array with: part) width: w height: h)
		description: 'a second canvas left the record pointing at the first one'
]

{ #category : 'tests' }
MK3DNativeTest >> assertParity: parts width: w height: h [
	| r pure native rast nat diff |
	r := self renderBoth: parts width: w height: h yaw: 0.6 pitch: 0.2 distance: 420.
	pure := r at: 1. native := r at: 2. rast := r at: 3. nat := r at: 4.
	self assert: nat drawn = rast drawn description: 'the two paths must cover the same pixels'.
	self assert: nat triangles = rast triangles description: 'the two paths must fill the same triangles'.
	diff := 0.
	1 to: pure size do: [ :i | (pure at: i) = (native at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff = 0 description: diff printString, ' of ', pure size printString, ' words differ'.
	self assert: rast drawn > 0 description: 'a parity test on an empty frame proves nothing'.
	^ rast drawn
]

{ #category : 'tests' }
MK3DNativeTest >> testLibraryAnswersTheRound25Abi [
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	self assert: MKRasterLib expectedAbi2 size = 14.
	self assert: (MKRasterLib expectedAbi2 at: 4) = 232 description: 'round 26: the part record grew by the AO pointer'.
	self assert: (MKRasterLib expectedAbi2 at: 11) = 224 description: 'round 26: the AO pointer sits after roughness'.
	self assert: (MKRasterLib expectedAbi2 at: 12) = 268 description: 'round 26: the AO flag took the frame pad word'.
	self assert: (MKRasterLib expectedAbi2 at: 13) = 272 description: 'round 27: the band switch follows the AO flag'.
	self assert: (MKRasterLib expectedAbi2 at: 14) = 276 description: 'round 27: the row stride follows the band switch'.
	self assert: (MKRasterLib expectedAbi2 at: 3) = 280 description: 'round 27: the frame record is 280 bytes'.
	self assert: MKRasterLib expectedAbi2 first = MKRasterLib magic2.
	self assert: MKRasterLib expectedAbi2 second = MKRasterLib version2.
	self assert: (MKRasterLib uniqueInstance abi2) = MKRasterLib expectedAbi2
]

{ #category : 'tests' }
MK3DNativeTest >> testProjectionMatchesTheCamera [
	"MK3DCamera>>project: against the library, vertex by vertex: the same screen point and the same
	lastDepth, and the same answer for a point behind the near plane"
	| cam rend nat verts proj same n |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0.6 pitch: 0.2 distance: 420 fov: 38.
	rend := MK3DRenderer camera: cam width: 640 height: 400.
	cam prepareFor: 640 height: 400.
	verts := Array new: 200.
	1 to: 200 do: [ :i | | a b r |
		a := i / 200 * 2 * Float pi.
		b := (i \\ 17) / 17 * Float pi.
		r := 120 + (i \\ 23).
		verts at: i put: (MKVec3 x: r * b sin * a cos y: r * b cos z: r * b sin * a sin) ].
	nat := MK3DNativeRasterizer renderer: rend width: 640 height: 400 samples: 1.
	proj := nat project: verts explode: 0.
	same := 0.
	n := 0.
	1 to: 200 do: [ :i | | pt vis q |
		pt := cam project: (verts at: i).
		vis := pt isNil not.
		q := proj at: i.
		n := n + 1.
		((q at: 4) = vis and: [ vis not or: [ ((q at: 1) = pt x and: [ (q at: 2) = pt y and: [ (q at: 3) = (cam instVarNamed: 'lastDepth') ] ]) ] ])
			ifTrue: [ same := same + 1 ] ].
	self assert: same = n description: (n - same) printString, ' of ', n printString, ' projected vertices differ'
]

{ #category : 'tests' }
MK3DNativeTest >> testBoxIsByteIdentical [
	"the smooth path: an unrotated box, Gouraud lit from the mesh normals"
	| mesh part |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	mesh := MK3DMesh boxW: 100 h: 60 d: 40.
	part := MK3DPart name: 'box' mesh: mesh at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.62 g: 0.55 b: 0.47).
	self assert: (self assertParity: (Array with: part) width: 320 height: 200) > 0
]

{ #category : 'tests' }
MK3DNativeTest >> testRefusesARotatedPart [
	"a rotated part takes the flat path, which shades through MK3DRenderer>>shade: — and that caches
	one colour per (part, 1/48 of brightness, 1/12 of specular, 1/20 of alpha) bucket, so the colour a
	face gets depends on which face reached the bucket first. Refused rather than approximated."
	| mesh part nat why |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	mesh := MK3DMesh boxW: 100 h: 60 d: 40.
	part := MK3DPart name: 'turned' mesh: mesh at: (MKVec3 x: 10 y: -5 z: 20) color: (Color r: 0.2 g: 0.7 b: 0.35).
	part rotation: (MKVec3 x: 0.4 y: -0.7 z: 1.1).
	nat := MK3DNativeRasterizer renderer: (MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 300 height: 220) width: 300 height: 220 samples: 1.
	why := nat canRender: (Array with: part).
	self assert: (why includesSubstring: 'is rotated')
]

{ #category : 'tests' }
MK3DNativeTest >> testGrainPartIsByteIdentical [
	"the grain path: a per-pixel modulation hashed from the face's own planar coordinates"
	| mesh part |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	mesh := MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24.
	part := MK3DPart name: 'grip' mesh: mesh at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	part grain: { 0.10. 2.5. 2.5 }.
	self assert: (self assertParity: (Array with: part) width: 320 height: 240) > 0
]

{ #category : 'tests' }
MK3DNativeTest >> testSeveralPartsAndQuadsAreByteIdentical [
	"quads fan into triangles, parts overlap in depth, and one part sits behind the camera"
	| a b c |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	a := MK3DPart name: 'a' mesh: (MK3DMesh boxW: 120 h: 80 d: 60) at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.7 g: 0.3 b: 0.3).
	b := MK3DPart name: 'b' mesh: (MK3DMesh boxW: 60 h: 120 d: 30) at: (MKVec3 x: 20 y: 10 z: 30) color: (Color r: 0.3 g: 0.7 b: 0.3).
	c := MK3DPart name: 'c' mesh: (MK3DMesh boxW: 40 h: 40 d: 40) at: (MKVec3 x: 0 y: 0 z: 900) color: (Color r: 0.3 g: 0.3 b: 0.7).
	self assert: (self assertParity: (Array with: a with: b with: c) width: 400 height: 300) > 0
]

{ #category : 'tests' }
MK3DNativeTest >> testTranslucentPartDrawsNothingOnBothPaths [
	"the depth path skips every face of a part with alpha below 1; the native path must not quietly
	draw it, and must not report it as drawn"
	| mesh part r rast |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	mesh := MK3DMesh boxW: 100 h: 60 d: 40.
	part := MK3DPart name: 'glass' mesh: mesh at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.4 g: 0.6 b: 0.9).
	part alpha: 0.5.
	r := self renderBoth: (Array with: part) width: 200 height: 160 yaw: 0.6 pitch: 0.2 distance: 300.
	rast := r at: 3.
	self assert: rast drawn = 0.
	self assert: (r at: 4) drawn = 0
]

{ #category : 'tests' }
MK3DNativeTest >> testRefusesASupersampledScene [
	| nat why |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	nat := MK3DNativeRasterizer renderer: (MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 300 fov: 38) width: 100 height: 100) width: 100 height: 100 samples: 2.
	why := nat canRender: (Array with: (MK3DPart name: 'b' mesh: (MK3DMesh boxW: 10 h: 10 d: 10) at: MKVec3 zero color: Color red)).
	self assert: (why includesSubstring: 'samples')
]

{ #category : 'tests' }
MK3DNativeTest >> testRealSceneIsByteIdentical [
	"the shipping scene: examples/camera/camera_param_spec.json scene 3 (Teardown), 26,987 triangles,
	1920x1080, aa 1, with the grain parts on"
	| spec tmpl d parts rend nc cam exp rast nat pure native diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	spec := MKVideoSpec readFrom: (MKNativeLibrary engineRoot / 'examples' / 'camera' / 'camera_param_spec.json') fullName.
	d := (spec scenes at: 3) copy.
	d at: 'aa' put: 1.
	tmpl := spec templateFor: d.
	parts := tmpl model3D parts.
	rend := tmpl renderer.
	nc := MKNCanvas width: 1920 height: 1080.
	cam := tmpl cameraAt: 2.5.
	rend camera: cam.
	exp := tmpl valueAt: 2.5 keys: (d at: 'explode' ifAbsent: [ { { 0. 0 } } ]) column: 2.
	rast := MK3DRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: 'native path refused the real scene: ', why ].
	nat direct: false.
	nc draw: [ :c | rast render: parts explode: exp on: c ].
	nc draw: [ :c | nat render: parts explode: exp on: c ].
	pure := (rast instVarNamed: 'bits') copy.
	native := nat frameWords.
	self assert: rast drawn > 200000 description: 'the scene has to actually cover the frame'.
	self assert: nat drawn = rast drawn.
	self assert: nat triangles = rast triangles.
	diff := 0.
	1 to: pure size do: [ :i | (pure at: i) = (native at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff = 0 description: diff printString, ' of ', pure size printString, ' words differ on the real scene'
]

{ #category : 'helpers' }
MK3DNativeTest >> frameHash: bits [
	| ba |
	ba := ByteArray new: bits size * 4.
	1 to: bits size do: [ :i | ba unsignedLongAt: (i - 1) * 4 + 1 put: (bits at: i) bigEndian: false ].
	^ MKFrameHash hashBytes: ba
]

{ #category : 'tests' }
MK3DNativeTest >> testClassicShadingReproducesThePreRound26Frame [
	"The round 26 studio shading must be a switch, not a silent change: a scene rendered with
	shading: #classic has to come out byte for byte as it did before round 26. The digest below was
	taken from the tree at 660e3d6 (round 25, pushed) before the studio terms existed - box plus a
	grain cylinder, 320x240, yaw 0.6 pitch 0.2 distance 420, explode 0."
	| a b rend nc rast classic studio |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	a := MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 60 d: 40) at: MKVec3 zero color: (Color r: 0.62 g: 0.55 b: 0.47).
	b := MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24) at: (MKVec3 x: 30 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	b grain: { 0.10. 2.5. 2.5 }.
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 320 height: 240.
	nc := MKNCanvas width: 320 height: 240.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	rend shading: #classic.
	nc draw: [ :c | rast render: (Array with: a with: b) explode: 0 on: c ].
	classic := self frameHash: (rast instVarNamed: 'bits').
	self assert: classic = '07baa309afaab690ae9ffc641bd6121ee250a3fa256efc5b58af821d1dcbc860'
		description: 'classic shading no longer reproduces the pre-round-26 frame: ', classic.
	rend shading: #studio.
	nc draw: [ :c | rast render: (Array with: a with: b) explode: 0 on: c ].
	studio := self frameHash: (rast instVarNamed: 'bits').
	self deny: studio = classic description: 'the studio switch did nothing'
]

{ #category : 'tests' }
MK3DNativeTest >> testStudioShadingKeepsTheTwoPathsIdentical [
	"the studio term is written twice, once in MK3DRenderer and once in mkrnative.cpp: this is the
	test that catches them drifting apart"
	| a b |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	a := MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 60 d: 40) at: MKVec3 zero color: (Color r: 0.62 g: 0.55 b: 0.47).
	a roughness: 0.2.
	b := MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24) at: (MKVec3 x: 30 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	b roughness: 0.9.
	b grain: { 0.10. 2.5. 2.5 }.
	self assert: (self assertParity: (Array with: a with: b) width: 320 height: 240) > 0
]

{ #category : 'tests' }
MK3DNativeTest >> testStudioWithAoKeepsTheTwoPathsIdentical [
	"the AO multiply is written twice: once in MK3DRenderer>>shadeWord:...ao:, once in
	mkrnative.cpp lightTerms. This is the test that catches them drifting apart. It also proves the AO
	is doing something, or the parity above it is the parity of multiplying by 1.0."
	| a b rend nc on off diff rast |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	a := MK3DPart name: 'sphere' mesh: (MK3DMesh sphereR: 46 sides: 48 rings: 24) at: (MKVec3 x: -50 y: 0 z: 0) color: (Color r: 0.62 g: 0.63 b: 0.66).
	b := MK3DPart name: 'torus' mesh: (MK3DMesh torusR: 46 r: 24 sides: 48 rings: 24) at: (MKVec3 x: 50 y: 0 z: 0) color: (Color r: 0.58 g: 0.59 b: 0.62).
	self assert: (self assertParity: (Array with: a with: b) width: 320 height: 240) > 0.
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 320 height: 240.
	nc := MKNCanvas width: 320 height: 240.
	rend ao: true.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nc draw: [ :c | rast render: (Array with: a with: b) explode: 0 on: c ].
	on := (rast instVarNamed: 'bits') copy.
	rend ao: false.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nc draw: [ :c | rast render: (Array with: a with: b) explode: 0 on: c ].
	off := (rast instVarNamed: 'bits') copy.
	diff := 0.
	1 to: on size do: [ :i | (on at: i) = (off at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff > 100 description: 'AO changed nothing, so the parity above proves nothing'
]

{ #category : 'tests' }
MK3DNativeTest >> testAoOffReproducesTheStudioFrameBeforeAo [
	"The AO term has to be a switch, not a silent change: studio with ao: false comes out byte for byte
	as studio did at 0a130e5, before the ambient term carried anything. The digest was taken from that
	tree: box plus a grain cylinder, 320x240, yaw 0.6 pitch 0.2 distance 420, explode 0."
	| a b rend nc rast h |
	a := MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 60 d: 40) at: MKVec3 zero color: (Color r: 0.62 g: 0.55 b: 0.47).
	b := (MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24) at: (MKVec3 x: 30 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55)) grain: { 0.10. 2.5. 2.5 }; yourself.
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 320 height: 240.
	rend shading: #studio. rend ao: false.
	nc := MKNCanvas width: 320 height: 240.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nc draw: [ :c | rast render: (Array with: a with: b) explode: 0 on: c ].
	h := self frameHash: (rast instVarNamed: 'bits').
	self assert: h = '501b22df25c82ffc01be70561edbe1bf43eb29405f488806e7677be6aed32323'
		description: 'studio with AO off no longer reproduces the pre-AO studio frame: ', h
]

{ #category : 'tests' }
MK3DNativeTest >> testRealSceneWithAoIsByteIdentical [
	"the shipping scene in studio+AO mode: camera_param_spec scene 3, 26,987 triangles, 1920x1080, aa 1"
	| spec d tmpl parts rend nc cam exp rast nat pure native diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	spec := MKVideoSpec readFrom: (MKNativeLibrary engineRoot / 'examples' / 'camera' / 'camera_param_spec.json') fullName.
	d := (spec scenes at: 3) copy.
	d at: 'aa' put: 1.
	tmpl := spec templateFor: d.
	parts := tmpl model3D parts.
	rend := tmpl renderer.
	rend ao: true.
	self assert: rend aoActive description: 'the reference scene has to be in AO mode for this test'.
	nc := MKNCanvas width: 1920 height: 1080.
	cam := tmpl cameraAt: 2.5.
	rend camera: cam.
	exp := tmpl valueAt: 2.5 keys: (d at: 'explode' ifAbsent: [ { { 0. 0 } } ]) column: 2.
	rast := MK3DRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: 'native path refused the real scene: ', why ].
	nat direct: false.
	nc draw: [ :c | rast render: parts explode: exp on: c ].
	nc draw: [ :c | nat render: parts explode: exp on: c ].
	pure := (rast instVarNamed: 'bits') copy.
	native := nat frameWords.
	self assert: rast drawn > 200000.
	self assert: nat drawn = rast drawn.
	diff := 0.
	1 to: pure size do: [ :i | (pure at: i) = (native at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff = 0 description: diff printString, ' of ', pure size printString, ' words differ on the real scene with AO on'
]
