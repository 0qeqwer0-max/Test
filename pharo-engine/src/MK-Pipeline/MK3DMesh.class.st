"
A polygon mesh in model space: vertices (MKVec3) and faces (arrays of three or more 1-based vertex
indices, counter-clockwise seen from outside, so the normal of a face points out of the solid).
boxW:h:d:, cylinderR:from:to:sides: and discR:at:sides: build the simple solids a product can be
assembled from, so no CAD file is needed; MKObjLoader reads a real OBJ file into the same shape.
"
Class {
	#name : 'MK3DMesh',
	#superclass : 'Object',
	#instVars : [ 'vertices', 'faces' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DMesh class >> vertices: v faces: f [
	^ self new setVertices: v faces: f
]

{ #category : 'initialization' }
MK3DMesh >> setVertices: v faces: f [
	vertices := v. faces := f
]

{ #category : 'accessing' }
MK3DMesh >> vertices [ ^ vertices ]

{ #category : 'accessing' }
MK3DMesh >> faces [ ^ faces ]

{ #category : 'accessing' }
MK3DMesh >> triangleCount [
	"triangles if every face is split into a fan (one fewer than its vertex count)"
	^ faces inject: 0 into: [:a :f | a + f size - 2 ]
]

{ #category : 'building' }
MK3DMesh class >> boxW: w h: h d: d [
	"axis aligned box centred on the origin, six quads"
	| x y z v f q |
	x := w / 2.0. y := h / 2.0. z := d / 2.0.
	v := { MKVec3 x: x negated y: y negated z: z negated. MKVec3 x: x y: y negated z: z negated.
		MKVec3 x: x y: y z: z negated. MKVec3 x: x negated y: y z: z negated.
		MKVec3 x: x negated y: y negated z: z. MKVec3 x: x y: y negated z: z.
		MKVec3 x: x y: y z: z. MKVec3 x: x negated y: y z: z }.
	f := OrderedCollection new.
	q := [:a :b :c :e | f add: { a. b. c. e } ].
	q value: 5 value: 6 value: 7 value: 8.
	q value: 1 value: 4 value: 3 value: 2.
	q value: 4 value: 8 value: 7 value: 3.
	q value: 1 value: 2 value: 6 value: 5.
	q value: 2 value: 3 value: 7 value: 6.
	q value: 1 value: 5 value: 8 value: 4.
	^ self vertices: v faces: f asArray
]

{ #category : 'building' }
MK3DMesh class >> cylinderR: r from: z0 to: z1 sides: n [
	"a cylinder along z from z0 to z1, open in the middle and closed by two fans: n quads plus 2n triangles"
	| v f |
	v := OrderedCollection new.
	1 to: n do: [:i | | a | a := (i - 1) / n * 2 * Float pi. v add: (MKVec3 x: (a cos * r) y: (a sin * r) z: z0) ].
	1 to: n do: [:i | | a | a := (i - 1) / n * 2 * Float pi. v add: (MKVec3 x: (a cos * r) y: (a sin * r) z: z1) ].
	f := OrderedCollection new.
	1 to: n do: [:i | | j |
		j := i \\ n + 1.
		f add: { i. j. n + j. n + i } ].
	v add: (MKVec3 x: 0 y: 0 z: z0). v add: (MKVec3 x: 0 y: 0 z: z1).
	1 to: n do: [:i | | j k |
		j := i \\ n + 1. k := v size.
		f add: { k - 1. j. i }. f add: { k. n + i. n + j } ].
	^ self vertices: v asArray faces: f asArray
]

{ #category : 'building' }
MK3DMesh class >> discR: r at: z sides: n [
	"a flat disc in the xy plane, normal +z"
	| v f |
	v := OrderedCollection new.
	1 to: n do: [:i | | a | a := (i - 1) / n * 2 * Float pi. v add: (MKVec3 x: (a cos * r) y: (a sin * r) z: z) ].
	v add: (MKVec3 x: 0 y: 0 z: z).
	f := OrderedCollection new.
	1 to: n do: [:i | f add: { i. i \\ n + 1. n + 1 } ].
	^ self vertices: v asArray faces: f asArray
]

{ #category : 'building' }
MK3DMesh class >> ringOuter: ro inner: ri from: z0 to: z1 sides: n [
	"a tube (ring): outer wall, inner wall, and two flat rims, so it can stand in for a lens ring"
	| v f |
	v := OrderedCollection new.
	#(outerBottom innerBottom outerTop innerTop) do: [:k | | r z |
		r := (k = #outerBottom or: [ k = #outerTop ]) ifTrue: [ ro ] ifFalse: [ ri ].
		z := (k = #outerBottom or: [ k = #innerBottom ]) ifTrue: [ z0 ] ifFalse: [ z1 ].
		1 to: n do: [:i | | a | a := (i - 1) / n * 2 * Float pi. v add: (MKVec3 x: (a cos * r) y: (a sin * r) z: z) ] ].
	f := OrderedCollection new.
	1 to: n do: [:i | | j |
		j := i \\ n + 1.
		f add: { i. j. n + j. n + i }.
		f add: { (2 * n) + i. (2 * n) + j. (3 * n) + j. (3 * n) + i }.
		f add: { i. (2 * n) + i. (2 * n) + j. j }.
		f add: { n + i. n + j. (3 * n) + j. (3 * n) + i } ].
	^ self vertices: v asArray faces: f asArray
]

{ #category : 'transforming' }
MK3DMesh >> scaledBy: s [
	^ MK3DMesh vertices: (vertices collect: [:v | v * s ]) faces: faces
]

{ #category : 'transforming' }
MK3DMesh >> translatedBy: t [
	^ MK3DMesh vertices: (vertices collect: [:v | v + t ]) faces: faces
]

{ #category : 'accessing' }
MK3DMesh >> bounds [
	"answers {min. max} as two MKVec3"
	| lo hi |
	lo := vertices first. hi := vertices first.
	vertices do: [:v |
		lo := MKVec3 x: (lo x min: v x) y: (lo y min: v y) z: (lo z min: v z).
		hi := MKVec3 x: (hi x max: v x) y: (hi y max: v y) z: (hi z max: v z) ].
	^ { lo. hi }
]

{ #category : 'transforming' }
MK3DMesh >> centeredScaledTo: size [
	"centre on the origin and scale the longest side to size: an imported mesh lands the same size as
	the procedural parts whatever units the CAD file used"
	| b lo hi c extent k |
	b := self bounds. lo := b first. hi := b last.
	c := (lo + hi) * 0.5.
	extent := (hi - lo).
	k := size / ((extent x max: (extent y max: extent z)) max: 0.0001).
	^ ((self translatedBy: c negated) scaledBy: k)
]
