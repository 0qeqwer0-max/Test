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

{ #category : 'reading' }
MKObjLoader class >> groupsFromFile: aPath [
	^ self groupsFromString: aPath asFileReference contents
]

{ #category : 'reading' }
MKObjLoader class >> groupsFromString: aString [
	"one mesh per usemtl / o / g name, each with its own vertex array so a part can be moved alone"
	| verts groups current cols vts vtOf |
	vts := OrderedCollection new.
	vtOf := Dictionary new.
	verts := OrderedCollection new.
	cols := OrderedCollection new.
	groups := OrderedDictionary new.
	current := 'default'.
	groups at: current put: OrderedCollection new.
	aString lines do: [:line | | t |
		t := line trimBoth.
		t isEmpty ifFalse: [
			(t beginsWith: 'v ') ifTrue: [ | p |
				p := t substrings.
				p size >= 4 ifTrue: [
					verts add: (MKVec3 x: (p at: 2) asNumber y: (p at: 3) asNumber z: (p at: 4) asNumber).
					cols add: (p size >= 7 ifTrue: [ { (p at: 5) asNumber. (p at: 6) asNumber. (p at: 7) asNumber } ] ifFalse: [ nil ]) ] ].
			((t beginsWith: 'usemtl ') or: [ (t beginsWith: 'o ') or: [ t beginsWith: 'g ' ] ]) ifTrue: [ | name |
				name := (t copyFrom: (t indexOf: Character space) + 1 to: t size) trimBoth.
				name isEmpty ifFalse: [
					current := name.
					groups at: current ifAbsent: [ groups at: current put: OrderedCollection new ] ] ].
			(t beginsWith: 'vt ') ifTrue: [ | p |
				p := t substrings.
				p size >= 3 ifTrue: [ vts add: { (p at: 2) asNumber. (p at: 3) asNumber } ] ].
			(t beginsWith: 'f ') ifTrue: [ | idx |
				idx := (t substrings allButFirst collect: [:tok | | parts k |
					parts := tok findTokens: '/'.
					k := parts first asInteger.
					(parts size >= 2 and: [ (parts at: 2) isEmpty not ]) ifTrue: [ vtOf at: k ifAbsentPut: [ (parts at: 2) asInteger ] ].
					k ]) asArray.
				idx size >= 3 ifTrue: [ (groups at: current) add: idx ] ] ] ].
	verts isEmpty ifTrue: [ self error: 'OBJ has no v lines' ].
	^ (groups associations select: [:a | a value notEmpty ]) collect: [:a | | map v f cv uv |
		uv := OrderedCollection new.
		map := Dictionary new.
		v := OrderedCollection new.
		cv := OrderedCollection new.
		f := OrderedCollection new.
		a value do: [:idx |
			f add: (idx collect: [:i | | k |
				k := i > 0 ifTrue: [ i ] ifFalse: [ verts size + i + 1 ].
				map at: k ifAbsent: [ v add: (verts at: k). cv add: (cols at: k). uv add: ((vtOf includesKey: k) ifTrue: [ vts at: (vtOf at: k) ] ifFalse: [ nil ]). map at: k put: v size ].
				map at: k ]) ].
		a key -> ((MK3DMesh vertices: v asArray faces: f asArray) colors: ((cv anySatisfy: [:x | x isNil ]) ifTrue: [ nil ] ifFalse: [ cv asArray ]); uvs: ((uv anySatisfy: [:x | x isNil ]) ifTrue: [ nil ] ifFalse: [ uv asArray ]); yourself) ]
]
