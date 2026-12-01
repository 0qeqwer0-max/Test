"
Tests for the software 3D layer in MK-Pipeline: vector arithmetic and rotation, the procedural meshes,
the camera projection and depth, back-face culling and painter ordering in the renderer, the parts and
the procedural camera model, the OBJ reader, the scene3D template keys and the validator's scene3D
schema. Nothing here renders a video; the geometry is checked numerically.
"
Class {
	#name : 'MK3DTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MK3DTest >> testVectorArithmetic [
	| a b |
	a := MKVec3 x: 1 y: 2 z: 3. b := MKVec3 x: 4 y: 5 z: 6.
	self assert: (a + b) x equals: 5.
	self assert: (b - a) z equals: 3.
	self assert: (a * 2) y equals: 4.
	self assert: (a dot: b) equals: 32.
	self assert: (a cross: b) x equals: -3.
	self assert: (a cross: b) y equals: 6.
	self assert: (a cross: b) z equals: -3.
	self assert: (MKVec3 x: 3 y: 4 z: 0) length equals: 5.
	self assert: (MKVec3 x: 0 y: 0 z: 0) normalized x equals: 0
]

{ #category : 'tests' }
MK3DTest >> testRotationQuarterTurnAroundY [
	| r v |
	r := MKVec3 x: 0 y: Float pi / 2 z: 0.
	v := (MKVec3 x: 1 y: 0 z: 0) rotatedBy: r.
	self assert: v x abs < 1e-9.
	self assert: v y abs < 1e-9.
	self assert: (v z + 1) abs < 1e-9
]

{ #category : 'tests' }
MK3DTest >> testBoxMesh [
	| m |
	m := MK3DMesh boxW: 10 h: 20 d: 30.
	self assert: m vertices size equals: 8.
	self assert: m faces size equals: 6.
	self assert: (m faces allSatisfy: [:f | f size = 4 ]).
	self assert: m triangleCount equals: 12
]

{ #category : 'tests' }
MK3DTest >> testCylinderAndRingMeshes [
	| c r |
	c := MK3DMesh cylinderR: 5 from: 0 to: 10 sides: 12.
	self assert: c vertices size equals: 26.
	self assert: c faces size equals: 36.
	r := MK3DMesh ringOuter: 10 inner: 6 from: 0 to: 4 sides: 12.
	self assert: r vertices size equals: 48.
	self assert: r faces size equals: 48
]

{ #category : 'tests' }
MK3DTest >> testCameraProjectsTargetToTheCentre [
	| cam |
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0.7 pitch: 0.3 distance: 500 fov: 38.
	cam prepareFor: 1920 height: 1080.
	self assert: ((cam project: (MKVec3 x: 0 y: 0 z: 0)) - (960 @ 540)) r < 1e-6.
	self assert: (cam lastDepth - 500) abs < 1e-6
]

{ #category : 'tests' }
MK3DTest >> testCameraRejectsPointsBehindIt [
	| cam |
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0 pitch: 0 distance: 100 fov: 38.
	cam prepareFor: 1920 height: 1080.
	self assert: (cam project: (MKVec3 x: 0 y: 0 z: 400)) isNil.
	self assert: (cam project: (MKVec3 x: 0 y: 0 z: 0)) notNil
]

{ #category : 'tests' }
MK3DTest >> testNearerFacesHaveSmallerDepth [
	| cam |
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0 pitch: 0 distance: 200 fov: 38.
	cam prepareFor: 1920 height: 1080.
	cam project: (MKVec3 x: 0 y: 0 z: 50).
	self assert: cam lastDepth < 200.
	cam project: (MKVec3 x: 0 y: 0 z: -50).
	self assert: cam lastDepth > 200
]

{ #category : 'tests' }
MK3DTest >> testRendererCullsBackFacesAndSortsByDepth [
	| cam r part nc |
	cam := MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0.6 pitch: 0.2 distance: 600 fov: 38.
	r := MK3DRenderer camera: cam width: 1920 height: 1080.
	part := MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 100 d: 100) at: (MKVec3 zero) color: (Color r: 0.5 g: 0.5 b: 0.5).
	nc := MKNCanvas width: 1920 height: 1080.
	nc draw: [:c | r render: { part } explode: 0 on: c ].
	self assert: r painted equals: 3.
	self assert: r culled equals: 3.
	self assert: (r faces allSatisfy: [:f | f depth > 0 ]).
	self assert: ((1 to: r faces size - 1) allSatisfy: [:i | (r faces at: i) depth >= (r faces at: i + 1) depth ])
]

{ #category : 'tests' }
MK3DTest >> testPartExplodeMovesTheAnchor [
	| part |
	part := MK3DPart name: 'p' mesh: (MK3DMesh boxW: 10 h: 10 d: 10) at: (MKVec3 x: 5 y: 0 z: 0) color: Color white.
	part explode: (MKVec3 x: 0 y: 0 z: 100).
	self assert: (part anchor: 0) x equals: 5.
	self assert: (part anchor: 0.5) z equals: 50.
	self assert: (part anchor: 1) z equals: 100
]

{ #category : 'tests' }
MK3DTest >> testProceduralCameraModel [
	| m |
	m := MK3DModel named: 'camera'.
	self assert: m parts size equals: 26.
	self assert: m faceCount > 1000.
	self assert: (m names includes: 'barrel').
	self assert: ((m partNamed: 'glass2') alpha) < 1.
	self should: [ m partNamed: 'no such part' ] raise: Error.
	self should: [ MK3DModel named: 'teapot' ] raise: Error
]

{ #category : 'tests' }
MK3DTest >> testObjLoader [
	| m |
	m := MKObjLoader fromString: 'v 0 0 0
v 1 0 0
v 1 1 0
v 0 1 0
vt 0 0
vn 0 0 1
f 1/1/1 2/1/1 3/1/1 4/1/1'.
	self assert: m vertices size equals: 4.
	self assert: m faces size equals: 1.
	self assert: (m faces first) size equals: 4.
	m := MKObjLoader fromString: 'v 0 0 0
v 2 0 0
v 0 2 0
f -3 -2 -1'.
	self assert: (m faces first) asArray equals: #(1 2 3).
	self should: [ MKObjLoader fromString: 'vn 0 0 1' ] raise: Error
]

{ #category : 'tests' }
MK3DTest >> testMeshCenteredScaledTo [
	| m b |
	m := (MKObjLoader fromString: 'v 10 10 10
v 20 10 10
v 20 20 10
f 1 2 3') centeredScaledTo: 100.
	b := m bounds.
	self assert: ((b first) x + (b last) x) abs < 1e-9.
	self assert: (((b last) x - (b first) x) - 100) abs < 1e-6
]

{ #category : 'tests' }
MK3DTest >> testSceneTemplateKeys [
	| sc tmpl |
	sc := OrderedDictionary new.
	sc at: 'kind' put: 'scene3D'.
	sc at: 'seconds' put: 6.
	sc at: 'camera' put: { { 0. 0. 0. 1000 }. { 6. 1. 0. 500 } }.
	sc at: 'explode' put: { { 0. 0 }. { 3. 1 } }.
	tmpl := MKSceneTemplate forKind: #scene3D.
	self assert: tmpl == MK3DSceneTemplate.
	tmpl := tmpl spec: MKVideoSpec new scene: sc.
	self assert: tmpl plannedSeconds equals: 6.
	self assert: (tmpl valueAt: 0 keys: (sc at: 'camera') column: 4) equals: 1000.
	self assert: (tmpl valueAt: 6 keys: (sc at: 'camera') column: 4) equals: 500.
	self assert: ((tmpl valueAt: 3 keys: (sc at: 'camera') column: 2) - 0.5) abs < 1e-9.
	self assert: (tmpl valueAt: 1.5 keys: (sc at: 'explode') column: 2) equals: 0.5.
	self assert: (tmpl valueAt: 99 keys: (sc at: 'explode') column: 2) equals: 1
]

{ #category : 'tests' }
MK3DTest >> testScene3DValidates [
	| d v |
	d := Dictionary new.
	d at: 'format' put: 'mk-video-spec'.
	d at: 'version' put: 1.
	d at: 'scenes' put: { (OrderedDictionary new
		at: 'kind' put: 'scene3D';
		at: 'seconds' put: 4;
		at: 'model' put: 'camera';
		at: 'camera' put: { { 0. 0.5. 0.2. 900 } };
		at: 'labels' put: { (OrderedDictionary new at: 'text' put: 'Sensor'; at: 'part' put: 'sensor'; at: 'at' put: { 1400. 300 }; yourself) };
		yourself) }.
	v := MKSpecValidator new validate: d.
	self assert: v errors isEmpty.
	self assert: v totalSeconds equals: 4.
	d := Dictionary new.
	d at: 'format' put: 'mk-video-spec'.
	d at: 'version' put: 1.
	d at: 'scenes' put: { (OrderedDictionary new at: 'kind' put: 'scene3D'; at: 'seconds' put: 0; yourself) }.
	v := MKSpecValidator new validate: d.
	self assert: v errors notEmpty
]
