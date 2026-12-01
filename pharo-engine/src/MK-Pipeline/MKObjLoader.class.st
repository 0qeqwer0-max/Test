"
Reads a Wavefront OBJ file into an MK3DMesh: v lines become vertices, f lines become faces of any
vertex count (quads and n-gons are kept as they are, which suits the renderer), negative indices are
resolved the way the OBJ format defines them, and texture/normal/material lines are ignored. This is
the door to real CAD exports: a mesh modelled elsewhere can be dropped into a scene3D spec.
"
Class {
	#name : 'MKObjLoader',
	#superclass : 'Object',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'reading' }
MKObjLoader class >> fromFile: aPath [
	^ self fromString: aPath asFileReference contents
]

{ #category : 'reading' }
MKObjLoader class >> fromString: aString [
	| verts faces |
	verts := OrderedCollection new.
	faces := OrderedCollection new.
	aString lines do: [:line | | t |
		t := line trimBoth.
		(t beginsWith: 'v ') ifTrue: [
			| p |
			p := t substrings.
			p size >= 4 ifTrue: [ verts add: (MKVec3 x: (p at: 2) asNumber y: (p at: 3) asNumber z: (p at: 4) asNumber) ] ].
		(t beginsWith: 'f ') ifTrue: [
			| idx |
			idx := (t substrings allButFirst collect: [:tok | (tok findTokens: '/') first asInteger ]) asArray.
			idx size >= 3 ifTrue: [ faces add: idx ] ] ].
	verts isEmpty ifTrue: [ self error: 'OBJ has no v lines' ].
	faces isEmpty ifTrue: [ self error: 'OBJ has no f lines' ].
	^ MK3DMesh vertices: verts asArray faces: (faces collect: [:f | f collect: [:i | i > 0 ifTrue: [ i ] ifFalse: [ verts size + i + 1 ] ] ]) asArray
]

{ #category : 'reading' }
MKObjLoader class >> fromString: aString scale: s [
	^ (self fromString: aString) scaledBy: s
]
