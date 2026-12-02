"
A product as parts. named: 'camera' builds the demo product procedurally from boxes, cylinders and
rings: body shell, top plate and dials, lens mount, barrel with its rings, three glass elements, the
aperture, sensor and its board, the shutter, the main board with chips, the battery and the grip.
Every part carries the direction it travels when the model explodes, so one amount from 0 to 1
drives the whole disassembly. Units are millimetres; the lens looks down +z.
"
Class {
	#name : 'MK3DModel',
	#superclass : 'Object',
	#instVars : [ 'parts', 'name' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DModel class >> named: aString [
	aString = 'camera' ifTrue: [ ^ self camera ].
	self error: 'unknown 3D model ', aString printString, ' (known: camera)'
]

{ #category : 'instance creation' }
MK3DModel class >> camera [
	| m dark metal glass body |
	m := self new.
	dark := Color r: 0.24 g: 0.25 b: 0.29.
	body := Color r: 0.36 g: 0.37 b: 0.41.
	metal := Color r: 0.66 g: 0.68 b: 0.73.
	glass := Color r: 0.55 g: 0.72 b: 0.88.
	m add: 'shell' mesh: (MK3DMesh boxW: 260 h: 170 d: 92) at: (MKVec3 x: 0 y: 0 z: 0) color: body explode: (MKVec3 x: 0 y: 105 z: 0).
	m add: 'grip' mesh: (MK3DMesh boxW: 62 h: 150 d: 50) at: (MKVec3 x: -108 y: -8 z: 44) color: (Color r: 0.24 g: 0.25 b: 0.29) explode: (MKVec3 x: 0 y: 116 z: 0).
	m add: 'topPlate' mesh: (MK3DMesh boxW: 264 h: 10 d: 94) at: (MKVec3 x: 0 y: 90 z: 0) color: dark explode: (MKVec3 x: 0 y: 182 z: 0).
	m add: 'dialLeft' mesh: (MK3DMesh cylinderR: 26 from: -7 to: 7 sides: 28) at: (MKVec3 x: -78 y: 98 z: 0) color: metal explode: (MKVec3 x: 0 y: 237 z: 0).
	(m partNamed: 'dialLeft') rotation: (MKVec3 x: Float pi / 2 y: 0 z: 0).
	m add: 'dialRight' mesh: (MK3DMesh cylinderR: 20 from: -6 to: 6 sides: 24) at: (MKVec3 x: 84 y: 98 z: 0) color: metal explode: (MKVec3 x: 0 y: 237 z: 0).
	(m partNamed: 'dialRight') rotation: (MKVec3 x: Float pi / 2 y: 0 z: 0).
	m add: 'shutterButton' mesh: (MK3DMesh cylinderR: 11 from: -5 to: 6 sides: 20) at: (MKVec3 x: 108 y: 92 z: 26) color: (Color r: 0.75 g: 0.62 b: 0.30) explode: (MKVec3 x: 0 y: 220 z: 0).
	(m partNamed: 'shutterButton') rotation: (MKVec3 x: Float pi / 2 y: 0 z: 0).
	m add: 'mount' mesh: (MK3DMesh ringOuter: 66 inner: 48 from: 40 to: 54 sides: 36) at: (MKVec3 x: 0 y: 0 z: 0) color: metal explode: (MKVec3 x: 0 y: 0 z: 38).
	m add: 'barrel' mesh: (MK3DMesh cylinderR: 54 from: 54 to: 112 sides: 36) at: (MKVec3 x: 0 y: 0 z: 0) color: dark explode: (MKVec3 x: 0 y: 0 z: 82).
	m add: 'focusRing' mesh: (MK3DMesh cylinderR: 58 from: 64 to: 82 sides: 36) at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.24 g: 0.25 b: 0.28) explode: (MKVec3 x: 0 y: 0 z: 118).
	m add: 'zoomRing' mesh: (MK3DMesh cylinderR: 58 from: 88 to: 106 sides: 36) at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.24 g: 0.25 b: 0.28) explode: (MKVec3 x: 0 y: 0 z: 154).
	m add: 'frontRing' mesh: (MK3DMesh ringOuter: 58 inner: 46 from: 112 to: 124 sides: 36) at: (MKVec3 x: 0 y: 0 z: 0) color: metal explode: (MKVec3 x: 0 y: 0 z: 190).
	m add: 'glass1' mesh: (MK3DMesh cylinderR: 43 from: 58 to: 63 sides: 32) at: (MKVec3 x: 0 y: 0 z: 0) color: glass explode: (MKVec3 x: 0 y: 0 z: 223).
	(m partNamed: 'glass1') alpha: 0.55.
	m add: 'glass2' mesh: (MK3DMesh cylinderR: 34 from: 74 to: 79 sides: 32) at: (MKVec3 x: 0 y: 0 z: 0) color: glass explode: (MKVec3 x: 0 y: 0 z: 258).
	(m partNamed: 'glass2') alpha: 0.55.
	m add: 'glass3' mesh: (MK3DMesh cylinderR: 39 from: 94 to: 99 sides: 32) at: (MKVec3 x: 0 y: 0 z: 0) color: glass explode: (MKVec3 x: 0 y: 0 z: 294).
	(m partNamed: 'glass3') alpha: 0.55.
	m add: 'aperture' mesh: (MK3DMesh ringOuter: 36 inner: 20 from: 84 to: 90 sides: 28) at: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.07 g: 0.07 b: 0.08) explode: (MKVec3 x: 0 y: 0 z: 102).
	m add: 'shutter' mesh: (MK3DMesh boxW: 56 h: 44 d: 3) at: (MKVec3 x: 0 y: 0 z: -4) color: (Color r: 0.10 g: 0.10 b: 0.12) explode: (MKVec3 x: 0 y: 0 z: -28).
	m add: 'sensor' mesh: (MK3DMesh boxW: 50 h: 38 d: 6) at: (MKVec3 x: 0 y: 0 z: -12) color: (Color r: 0.10 g: 0.38 b: 0.28) explode: (MKVec3 x: 0 y: 0 z: -58).
	m add: 'sensorBoard' mesh: (MK3DMesh boxW: 74 h: 60 d: 4) at: (MKVec3 x: 0 y: 0 z: -18) color: (Color r: 0.07 g: 0.18 b: 0.11) explode: (MKVec3 x: 0 y: 0 z: -91).
	m add: 'pcb' mesh: (MK3DMesh boxW: 176 h: 124 d: 4) at: (MKVec3 x: 0 y: -6 z: -38) color: (Color r: 0.09 g: 0.28 b: 0.18) explode: (MKVec3 x: 0 y: 0 z: -132).
	m add: 'chip1' mesh: (MK3DMesh boxW: 42 h: 32 d: 8) at: (MKVec3 x: -44 y: -6 z: -44) color: (Color r: 0.06 g: 0.06 b: 0.07) explode: (MKVec3 x: 0 y: 0 z: -173).
	m add: 'chip2' mesh: (MK3DMesh boxW: 26 h: 26 d: 6) at: (MKVec3 x: 24 y: -22 z: -44) color: (Color r: 0.06 g: 0.06 b: 0.07) explode: (MKVec3 x: 0 y: 0 z: -173).
	m add: 'battery' mesh: (MK3DMesh boxW: 124 h: 62 d: 24) at: (MKVec3 x: 46 y: -34 z: -30) color: (Color r: 0.20 g: 0.22 b: 0.28) explode: (MKVec3 x: 0 y: 0 z: -215).
	m add: 'viewfinder' mesh: (MK3DMesh boxW: 74 h: 26 d: 60) at: (MKVec3 x: 0 y: 108 z: -14) color: dark explode: (MKVec3 x: 0 y: 260 z: 0).
	m add: 'hotshoe' mesh: (MK3DMesh boxW: 54 h: 6 d: 40) at: (MKVec3 x: 0 y: 122 z: -14) color: metal explode: (MKVec3 x: 0 y: 300 z: 0).
	m add: 'accent' mesh: (MK3DMesh boxW: 8 h: 96 d: 4) at: (MKVec3 x: -136 y: -6 z: 46) color: (Color r: 0.78 g: 0.16 b: 0.14) explode: (MKVec3 x: 0 y: 0 z: 26).
	m add: 'frontPlate' mesh: (MK3DMesh boxW: 250 h: 160 d: 4) at: (MKVec3 x: 0 y: 0 z: 46) color: (Color r: 0.29 g: 0.30 b: 0.34) explode: (MKVec3 x: 0 y: 0 z: 26).
	^ m
]

{ #category : 'initialization' }
MK3DModel >> initialize [
	super initialize.
	parts := OrderedCollection new
]

{ #category : 'accessing' }
MK3DModel >> parts [ ^ parts ]

{ #category : 'accessing' }
MK3DModel >> names [ ^ parts collect: [:p | p name ] ]

{ #category : 'accessing' }
MK3DModel >> partNamed: aString [
	^ parts detect: [:p | p name = aString ] ifNone: [ self error: 'no part ', aString printString, ' (parts: ', self names asArray printString, ')' ]
]

{ #category : 'building' }
MK3DModel >> add: aName mesh: aMesh at: aPoint color: aColor explode: aVector [
	| part |
	part := MK3DPart name: aName mesh: aMesh at: aPoint color: aColor.
	part explode: aVector.
	parts add: part.
	^ part
]

{ #category : 'accessing' }
MK3DModel >> faceCount [
	^ parts inject: 0 into: [:a :p | a + p mesh faces size ]
]

{ #category : 'accessing' }
MK3DModel >> vertexCount [
	^ parts inject: 0 into: [:a :p | a + p mesh vertices size ]
]

{ #category : 'instance creation' }
MK3DModel class >> boundsOf: groupPairs [
	"the bounds of a whole imported model, so every group is centred and scaled the same way"
	| lo hi |
	lo := nil. hi := nil.
	groupPairs do: [:a | | b |
		a value vertices isEmpty ifFalse: [
			b := a value bounds.
			lo isNil ifTrue: [ lo := b first. hi := b last ] ifFalse: [
				lo := MKVec3 x: (lo x min: (b first) x) y: (lo y min: (b first) y) z: (lo z min: (b first) z).
				hi := MKVec3 x: (hi x max: (b last) x) y: (hi y max: (b last) y) z: (hi z max: (b last) z) ] ] ].
	lo isNil ifTrue: [ self error: 'no geometry to import' ].
	^ { lo. hi }
]

{ #category : 'instance creation' }
MK3DModel class >> fromObj: aPath scale: aSize [
	"a real mesh: one part per usemtl/o/g group, centred on the origin and scaled so the longest side
	is aSize. The caller sets colours and explode directions (MK3DSceneTemplate reads them from the spec)."
	^ self fromGroups: (MKObjLoader groupsFromFile: aPath) scale: aSize
]

{ #category : 'instance creation' }
MK3DModel class >> fromGroups: groups scale: aSize [
	"the same as fromObj:scale: for groups already in memory (name -> MK3DMesh), e.g. after MK3DMeshEditor edits"
	| b lo hi c ext k m |
	b := self boundsOf: groups.
	lo := b first. hi := b last.
	c := (lo + hi) * 0.5.
	ext := hi - lo.
	k := aSize / ((ext x max: (ext y max: ext z)) max: 0.0001).
	m := self new.
	groups do: [:a | | mesh |
		mesh := ((a value translatedBy: c negated) scaledBy: k).
		m add: a key mesh: mesh at: (MKVec3 x: 0 y: 0 z: 0) color: (self paletteFor: a key) explode: (MKVec3 x: 0 y: 0 z: 0) ].
	m name: 'imported'.
	^ m
]

{ #category : 'instance creation' }
MK3DModel class >> paletteFor: aName [
	| n |
	n := aName asLowercase.
	(n includesSubstring: 'strap') ifTrue: [ ^ Color r: 0.42 g: 0.26 b: 0.16 ].
	(n includesSubstring: 'leather') ifTrue: [ ^ Color r: 0.30 g: 0.20 b: 0.14 ].
	(n includesSubstring: 'lens') ifTrue: [ ^ Color r: 0.20 g: 0.21 b: 0.24 ].
	(n includesSubstring: 'glass') ifTrue: [ ^ Color r: 0.55 g: 0.72 b: 0.88 ].
	(n includesSubstring: 'metal') ifTrue: [ ^ Color r: 0.66 g: 0.68 b: 0.73 ].
	^ Color r: 0.36 g: 0.37 b: 0.41
]

{ #category : 'accessing' }
MK3DModel >> name: aString [
	name := aString
]
