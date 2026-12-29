"
The round 34 scene asset: the rig kit and the spec built on it.

These are guards on the asset, not on the engine. The kit is geometry the engine did not have before
and the spec is what the round's numbers were measured on, so a change to either one that moves the
triangle count, the part names or the scene count invalidates the record in
docs/ROUND34_NEW_SCENES.md without failing anything else. The numbers below are the ones the note
states: 119,828 triangles in 15 parts, eight scenes.
"
Class {
	#name : 'MK3DRigTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DRigTest >> spec [
	^ MKVideoSpec readFrom: (MKNativeLibrary engineRoot / 'examples' / 'round34' / 'rig_gauntlet_spec.json') fullName
]

{ #category : 'tests' }
MK3DRigTest >> testTheRigKitIsTheGeometryTheNoteMeasured [
	| m tris |
	m := MK3DKit build: 'rig'.
	self assert: m parts size equals: 15.
	tris := m parts inject: 0 into: [ :a :p | a + p mesh triangleCount ].
	self assert: tris equals: 119828.
	self assert: (m partNamed: 'ringA') notNil.
	self assert: (m partNamed: 'probeTip') notNil.
	"the gauge is the one part with texture coordinates, which is what scene 5 refuses on"
	self assert: (m partNamed: 'gauge') mesh uvs notNil
]

{ #category : 'tests' }
MK3DRigTest >> testTheRound34SpecIsTheAssetTheNoteDescribes [
	| s |
	s := self spec.
	self assert: s scenes size equals: 8.
	self assert: (s scenes first at: 'kit') equals: 'rig'.
	self assert: (s scenes first at: 'aa') equals: 1.
	self assert: ((s scenes at: 2) at: 'aa') equals: 2.
	self assert: (((s scenes at: 4) at: 'parts') anySatisfy: [ :p | p includesKey: 'rotation' ]).
	self assert: (((s scenes at: 5) at: 'parts') anySatisfy: [ :p | p includesKey: 'texture' ]).
	self assert: (((s scenes at: 6) at: 'parts') anySatisfy: [ :p | p includesKey: 'alpha' ]).
	self assert: ((s scenes at: 7) at: 'extras') size equals: 3.
	self assert: ((s scenes at: 8) at: 'renderer') equals: 'painter'
]
