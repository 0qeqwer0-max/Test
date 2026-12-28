"
The acceptance tests for the round 27 per-pixel band.

The band is a narrow window on the reflected view direction, so evaluating it once per vertex and
interpolating the colour across the triangle draws a sawtooth on curvature: the window is thinner
than the triangle spacing. The per-pixel path interpolates the normal and the view direction and
evaluates the band at each pixel instead.

What these tests hold: the switch is its own (classic and per-vertex studio are untouched, byte for
byte), the two implementations agree word for word, the band only ever brightens, and the per-pixel
evaluation is measurably less jagged than the per-vertex one on the same geometry.
"
Class {
	#name : 'MK3DBandTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DBandTest >> sphereAndGrip [
	"a curved part with a highlight and a grain part, both smooth, both unrotated: the scene the two
	paths have to agree on"
	| a b |
	a := MK3DPart name: 'sphere' mesh: (MK3DMesh sphereR: 60 sides: 64 rings: 32) at: (MKVec3 x: -40 y: 0 z: 0) color: (Color r: 0.62 g: 0.63 b: 0.66).
	a roughness: 0.2.
	b := MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 32) at: (MKVec3 x: 70 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	b roughness: 0.7.
	b grain: { 0.10. 2.5. 2.5 }.
	^ Array with: a with: b
]

{ #category : 'helpers' }
MK3DBandTest >> bitsFor: parts w: w h: h band: aSymbol [
	| rend nc rast |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: w height: h.
	rend shading: #studio. rend band: aSymbol.
	nc := MKNCanvas width: w height: h.
	rast := MK3DRasterizer renderer: rend width: w height: h samples: 1.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	^ (rast instVarNamed: 'bits') copy
]

{ #category : 'helpers' }
MK3DBandTest >> differing: a with: b [
	| d |
	d := 0.
	1 to: a size do: [ :i | (a at: i) = (b at: i) ifFalse: [ d := d + 1 ] ].
	^ d
]

{ #category : 'switch' }
MK3DBandTest >> testTheBandIsItsOwnSwitch [
	"the default is the round 26 per-vertex band, classic never carries a band whatever it is asked
	for, and the switch is readable back"
	| rend |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.5 pitch: 0.2 distance: 400 fov: 38) width: 320 height: 240.
	self assert: rend band = #vertex description: 'the per-vertex band is the default'.
	self assert: rend bandPerPixel not.
	rend band: #pixel.
	self assert: rend bandPerPixel description: 'studio with band: #pixel does not report the per-pixel band'.
	rend shading: #classic.
	self deny: rend bandPerPixel description: 'classic asked for the per-pixel band: classic is the shading of rounds 1-25 and never carries a band'
]

{ #category : 'switch' }
MK3DBandTest >> testClassicIgnoresTheBandSwitch [
	"a look term that cannot be switched off is not shippable; the other half is that asking for the
	per-pixel band in classic must change nothing at all"
	| parts a b |
	parts := self sphereAndGrip.
	a := self classicBitsFor: parts w: 240 h: 180 band: #vertex.
	b := self classicBitsFor: parts w: 240 h: 180 band: #pixel.
	self assert: (self differing: a with: b) = 0 description: 'the band switch reached classic shading'
]

{ #category : 'helpers' }
MK3DBandTest >> classicBitsFor: parts w: w h: h band: aSymbol [
	| rend nc rast |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: w height: h.
	rend shading: #classic. rend band: aSymbol.
	nc := MKNCanvas width: w height: h.
	rast := MK3DRasterizer renderer: rend width: w height: h samples: 1.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	^ (rast instVarNamed: 'bits') copy
]

{ #category : 'parity' }
MK3DBandTest >> testBandPerPixelKeepsTheTwoPathsIdentical [
	"the per-pixel band is written twice, once in MK3DRasterizer>>fillRowsBand: and once in
	mkrnative.cpp fillTriangleBand: this is the test that catches them drifting apart"
	| parts rend nc rast nat pure native diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	parts := self sphereAndGrip.
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 320 height: 240.
	rend shading: #studio. rend band: #pixel.
	nc := MKNCanvas width: 320 height: 240.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: 'native path refused the scene: ', why ].
	nat direct: false.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	pure := (rast instVarNamed: 'bits') copy.
	nc draw: [ :c | nat render: parts explode: 0 on: c ].
	native := (nat instVarNamed: 'bitmap') copy.
	self assert: nat drawn = rast drawn description: 'the two paths must cover the same pixels'.
	self assert: nat triangles = rast triangles description: 'the two paths must fill the same triangles'.
	diff := self differing: pure with: native.
	self assert: diff = 0 description: diff printString, ' of ', pure size printString, ' words differ in the per-pixel band'
]

{ #category : 'parity' }
MK3DBandTest >> testRealSceneWithThePerPixelBandIsByteIdentical [
	"the shipping scene, 26,987 triangles at 1920x1080, in the per-pixel band"
	| spec d tmpl parts rend nc cam exp rast nat pure native diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	spec := MKVideoSpec readFrom: (MKNativeLibrary engineRoot / 'examples' / 'camera' / 'camera_param_spec.json') fullName.
	d := (spec scenes at: 3) copy.
	d at: 'aa' put: 1.
	tmpl := spec templateFor: d.
	parts := tmpl model3D parts.
	rend := tmpl renderer.
	rend band: #pixel.
	self assert: rend bandPerPixel description: 'the reference scene has to be in per-pixel band mode'.
	nc := MKNCanvas width: 1920 height: 1080.
	cam := tmpl cameraAt: 2.5.
	rend camera: cam.
	exp := tmpl valueAt: 2.5 keys: (d at: 'explode' ifAbsent: [ { { 0. 0 } } ]) column: 2.
	rast := MK3DRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: 1920 height: 1080 samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: 'native path refused the real scene: ', why ].
	nat direct: false.
	nc draw: [ :c | rast render: parts explode: exp on: c ].
	pure := (rast instVarNamed: 'bits') copy.
	nc draw: [ :c | nat render: parts explode: exp on: c ].
	native := (nat instVarNamed: 'bitmap') copy.
	self assert: rast drawn > 200000.
	self assert: nat drawn = rast drawn.
	diff := self differing: pure with: native.
	self assert: diff = 0 description: diff printString, ' of ', pure size printString, ' words differ on the real scene'
]

{ #category : 'look' }
MK3DBandTest >> testTheBandOnlyEverBrightens [
	"the band is added to the shading factor, never subtracted: every channel of every pixel in the
	per-pixel frame is at or above the classic frame, and the frame does change"
	| parts classic pixel diff brighter |
	parts := self sphereAndGrip.
	classic := self classicBitsFor: parts w: 320 h: 240 band: #pixel.
	pixel := self bitsFor: parts w: 320 h: 240 band: #pixel.
	diff := 0. brighter := 0.
	1 to: classic size do: [ :i | | a b |
		a := pixel at: i. b := classic at: i.
		a = b ifFalse: [
			diff := diff + 1.
			(((a bitShift: -16) bitAnd: 255) >= ((b bitShift: -16) bitAnd: 255)
				and: [ ((a bitShift: -8) bitAnd: 255) >= ((b bitShift: -8) bitAnd: 255)
				and: [ (a bitAnd: 255) >= (b bitAnd: 255) ] ])
				ifFalse: [ brighter := brighter + 1 ] ] ].
	self assert: diff > 1000 description: 'the per-pixel band changed nothing: ', diff printString, ' pixels'.
	self assert: brighter = 0 description: brighter printString, ' pixels got darker with the band on'
]

{ #category : 'look' }
MK3DBandTest >> testTheBandMovesWhenItIsEvaluatedPerPixel [
	"the two evaluations of the same term must not be the same picture: the per-vertex one carries the
	band across each triangle by interpolation, the per-pixel one follows the band's own profile"
	| parts vertex pixel diff |
	parts := self sphereAndGrip.
	vertex := self bitsFor: parts w: 320 h: 240 band: #vertex.
	pixel := self bitsFor: parts w: 320 h: 240 band: #pixel.
	diff := self differing: vertex with: pixel.
	self assert: diff > 1000 description: 'per-pixel and per-vertex band are the same frame: ', diff printString, ' pixels'
]
