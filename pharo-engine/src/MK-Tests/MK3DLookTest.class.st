"
The acceptance tests for the round 26 look terms: the baked ambient occlusion, the template contact
shadow and the background grid.

Each one asserts a property that a plausible-but-wrong implementation would fail. The AO tests are the
ones that matter: a bake that darkens a convex sphere or a flat face is the failure this round must not
ship, and a bake that leaves a torus hole at 1.0 is the other one. The shadow tests check that the
footprint is the object's own and that the shadow reaches the canvas on both the depth path and the
painter path.
"
Class {
	#name : 'MK3DLookTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DLookTest >> specAt: aPath [
	^ MKVideoSpec readFrom: (MKNativeLibrary engineRoot / aPath) fullName
]

{ #category : 'helpers' }
MK3DLookTest >> stats: m [
	"answers {min. max. mean} of a mesh's baked AO"
	| a lo hi sum |
	a := m ambientOcclusion.
	lo := 1.0. hi := 0.0. sum := 0.0.
	1 to: a size do: [ :i | | v | v := a at: i. lo := lo min: v. hi := hi max: v. sum := sum + v ].
	^ { lo. hi. sum / a size }
]

{ #category : 'helpers' }
MK3DLookTest >> bitsFor: parts w: w h: h shading: shade ao: aoOn [
	"the depth path's frame for these parts, as a WordArray of packed ARGB words"
	| rend nc rast |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.5 pitch: 0.42 distance: 250 fov: 38) width: w height: h.
	rend shading: shade. rend ao: aoOn.
	nc := MKNCanvas width: w height: h.
	rast := MK3DRasterizer renderer: rend width: w height: h samples: 1.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	^ (rast instVarNamed: 'bits') copy
]

{ #category : 'helpers' }
MK3DLookTest >> channel: aWord shift: s [
	^ (aWord bitShift: 0 - s) bitAnd: 255
]

{ #category : 'ao bake' }
MK3DLookTest >> testFlatFacesAndConvexSolidsBakeToFullAmbient [
	"a flat face and a convex solid have nothing above them: if the bake darkens either, the term is
	wrong and no amount of tuning saves it. A box, a sphere and a cylinder must be exactly 1.0"
	self assert: (self stats: (MK3DMesh boxW: 100 h: 60 d: 40)) first = 1.0 description: 'a box was darkened'.
	self assert: (self stats: (MK3DMesh sphereR: 46 sides: 64 rings: 32)) first = 1.0 description: 'a sphere was darkened: a convex surface occluded itself'.
	self assert: (self stats: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24)) first = 1.0 description: 'a cylinder was darkened'
]

{ #category : 'ao bake' }
MK3DLookTest >> testACreaseBakesDarker [
	"a torus hole is the crease the term exists for: its inner equator sees the far side of the ring"
	| s |
	s := self stats: (MK3DMesh torusR: 46 r: 24 sides: 64 rings: 32).
	self assert: s first < 0.5 description: 'the torus hole did not darken: min ', s first printString.
	self assert: s third < 0.95 description: 'the torus did not darken on average: mean ', s third printString
]

{ #category : 'ao bake' }
MK3DLookTest >> testTheBakeIsDeterministic [
	"no trig and no random numbers: the same mesh bakes to the same numbers every run"
	| a b |
	a := (MK3DMesh torusR: 46 r: 24 sides: 32 rings: 16) ambientOcclusion.
	b := (MK3DMesh torusR: 46 r: 24 sides: 32 rings: 16) ambientOcclusion.
	self assert: a size = b size.
	1 to: a size do: [ :i | self assert: (a at: i) = (b at: i) ]
]

{ #category : 'ao in the frame' }
MK3DLookTest >> testAoLeavesAConvexSphereUntouched [
	"the same test as the bake, at the pixel level: AO on and AO off must be the same frame for a
	sphere, word for word, which also proves the ambient multiply is exact at ao = 1.0"
	| part on off diff |
	part := MK3DPart name: 'sphere' mesh: (MK3DMesh sphereR: 46 sides: 48 rings: 24) at: MKVec3 zero color: (Color r: 0.62 g: 0.63 b: 0.66).
	on := self bitsFor: (Array with: part) w: 320 h: 240 shading: #studio ao: true.
	off := self bitsFor: (Array with: part) w: 320 h: 240 shading: #studio ao: false.
	diff := 0.
	1 to: on size do: [ :i | (on at: i) = (off at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff = 0 description: diff printString, ' pixels of a convex sphere changed with AO on'
]

{ #category : 'ao in the frame' }
MK3DLookTest >> testAoDarkensACreaseAndNeverBrightens [
	"the torus has to change, and every pixel that changes has to get darker: an AO term that can
	brighten a pixel is a sign error somewhere"
	| parts on off diff brighter |
	parts := Array with: (MK3DPart name: 'torus' mesh: (MK3DMesh torusR: 46 r: 24 sides: 64 rings: 32) at: MKVec3 zero color: (Color r: 0.58 g: 0.59 b: 0.62)).
	on := self bitsFor: parts w: 320 h: 240 shading: #studio ao: true.
	off := self bitsFor: parts w: 320 h: 240 shading: #studio ao: false.
	diff := 0. brighter := 0.
	1 to: on size do: [ :i | | a b |
		a := on at: i. b := off at: i.
		a = b ifFalse: [
			diff := diff + 1.
			((self channel: a shift: 16) <= (self channel: b shift: 16)
				and: [ (self channel: a shift: 8) <= (self channel: b shift: 8)
				and: [ (self channel: a shift: 0) <= (self channel: b shift: 0) ] ])
				ifFalse: [ brighter := brighter + 1 ] ] ].
	self assert: diff > 200 description: 'AO did not change the torus: ', diff printString, ' pixels'.
	self assert: brighter = 0 description: brighter printString, ' pixels got brighter with AO on'
]

{ #category : 'ao in the frame' }
MK3DLookTest >> testAoIsItsOwnSwitch [
	"studio with AO off, and classic with AO asked for, both have to be reachable: a look term that
	cannot be turned off is not shippable"
	| rend |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.5 pitch: 0.2 distance: 400 fov: 38) width: 320 height: 240.
	self assert: rend ao description: 'AO is on by default'.
	rend ao: false.
	self deny: rend aoActive description: 'studio with AO off still reports AO active'.
	rend ao: true.
	self assert: rend aoActive.
	rend shading: #classic.
	self deny: rend aoActive description: 'classic asked for AO: classic is the shading of rounds 1-25 and never carries it'
]

{ #category : 'contact shadow' }
MK3DLookTest >> testShadowFootprintIsTheObjectsOwn [
	"rounds 1-25 drew a fixed 300 x 62 ellipse at 960 @ 790 whatever the object was. The footprint now
	comes from the parts: a 40 mm box casts a 40 mm shadow, a 400 mm one casts a 400 mm shadow"
	| spec d tmpl small big bs bb |
	spec := self specAt: 'examples/look/shadow_spec.json'.
	d := (spec scenes first) copy.
	tmpl := spec templateFor: d.
	small := Array with: (MK3DPart name: 's' mesh: (MK3DMesh boxW: 40 h: 40 d: 40) at: MKVec3 zero color: Color white).
	big := Array with: (MK3DPart name: 'b' mesh: (MK3DMesh boxW: 400 h: 40 d: 400) at: MKVec3 zero color: Color white).
	bs := tmpl shadowBox: small explode: 0.
	bb := tmpl shadowBox: big explode: 0.
	self assert: ((bs last) x - (bs first) x) = 40 description: 'the small box footprint is not its own width'.
	self assert: ((bb last) x - (bb first) x) = 400 description: 'the large box footprint is not its own width'.
	self assert: ((bs last) z - (bs first) z) = 40.
	self assert: ((bb last) z - (bb first) z) = 400
]

{ #category : 'contact shadow' }
MK3DLookTest >> testShadowMovesWithTheProduct [
	"the explode amount moves the parts, so the footprint has to move with them: this is what keeps the
	shadow under a product that comes apart"
	| spec d tmpl parts a b |
	spec := self specAt: 'examples/look/shadow_spec.json'.
	d := (spec scenes first) copy.
	tmpl := spec templateFor: d.
	parts := Array with: ((MK3DPart name: 'p' mesh: (MK3DMesh boxW: 40 h: 40 d: 40) at: MKVec3 zero color: Color white) explode: (MKVec3 x: 0 y: 200 z: 0); yourself).
	a := tmpl shadowBox: parts explode: 0.
	b := tmpl shadowBox: parts explode: 1.
	self assert: ((b first) y - (a first) y) = 200 description: 'the shadow plane did not follow the part'
]

{ #category : 'helpers' }
MK3DLookTest >> canvasBytes: aScene w: w h: h [
	| nc ba |
	nc := MKNCanvas width: w height: h.
	"the templates author at 1920x1080, so the test scales like MKSpecRenderJob does"
	nc draw: [ :c | c pathTransform restoreAfter: [
		c pathTransform scaleX: w / 1920.0 Y: h / 1080.0.
		aScene paint value: c value: nc value: 0 ] ].
	ba := ByteArray new: w * h * 4.
	LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w * h * 4.
	^ ba
]

{ #category : 'contact shadow' }
MK3DLookTest >> testShadowReachesTheCanvasOnBothPaths [
	"the depth path and the painter path both draw the shadow on the canvas before the product, so both
	have to change when the switch does"
	#('depth' 'painter') do: [ :path | | spec dOn dOff on off diff |
		spec := self specAt: 'examples/look/shadow_spec.json'.
		dOn := (spec scenes first) copy. dOn at: 'renderer' put: path. dOn at: 'shadow' put: true.
		dOff := (spec scenes first) copy. dOff at: 'renderer' put: path. dOff at: 'shadow' put: false.
		on := self canvasBytes: (spec templateFor: dOn) build w: 640 h: 360.
		off := self canvasBytes: (spec templateFor: dOff) build w: 640 h: 360.
		diff := 0.
		1 to: on size do: [ :i | (on at: i) = (off at: i) ifFalse: [ diff := diff + 1 ] ].
		self assert: diff > 500 description: path, ': the contact shadow did not reach the canvas (', diff printString, ' bytes differ)' ]
]

{ #category : 'background grid' }
MK3DLookTest >> testTheGridIsOffUnlessAskedFor [
	"the grid is a look term: with no key the frame is the gradient alone, with the key it changes"
	| spec dOff dOn on off diff |
	spec := self specAt: 'examples/look/studio_still_spec.json'.
	dOff := (spec scenes first) copy. dOff removeKey: 'grid' ifAbsent: [ nil ].
	dOn := (spec scenes first) copy. dOn at: 'grid' put: true.
	on := self canvasBytes: (spec templateFor: dOn) build w: 640 h: 360.
	off := self canvasBytes: (spec templateFor: dOff) build w: 640 h: 360.
	diff := 0.
	1 to: on size do: [ :i | (on at: i) = (off at: i) ifFalse: [ diff := diff + 1 ] ].
	self assert: diff > 200 description: 'grid true and no grid key rendered the same frame'
]
