"
Tests for MK3DMeshEditor: selectors, subdivide, exact plane clipping (the fix for ragged centroid cuts), panels,
cylinder walls, move/tint splitting shared vertices, and the JSON recipe runner. Pure geometry, no rendering.
"
Class {
	#name : 'MK3DMeshEditorTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DMeshEditorTest >> j: aString [ ^ STONJSON fromString: aString ]

{ #category : 'helpers' }
MK3DMeshEditorTest >> stripEditor [
	"a 1 x 0.1 flat strip (z = 0) made of 20 long thin triangles, all labelled 'leather', normal +z, with colours"
	| v f n |
	v := OrderedCollection new. f := OrderedCollection new.
	n := 10.
	0 to: n do: [:i | v add: (MKVec3 x: i / n y: 0 z: 0). v add: (MKVec3 x: i / n y: 0.1 z: 0) ].
	1 to: n do: [:i | | a b c d |
		a := (i - 1) * 2 + 1. b := a + 1. c := a + 2. d := a + 3.
		f add: { a. c. d }. f add: { a. d. b } ].
	^ MK3DMeshEditor fromMesh: ((MK3DMesh vertices: v asArray faces: f asArray) colors: (v collect: [:p | { p x. 0. 0 } ]) asArray; yourself) label: 'leather'
]

{ #category : 'helpers' }
MK3DMeshEditorTest >> area: ed [
	| s |
	s := 0.
	1 to: ed triangleCount do: [:i | | t a b c |
		t := ed triangleAt: i. a := ed vertexAt: (t at: 1). b := ed vertexAt: (t at: 2). c := ed vertexAt: (t at: 3).
		s := s + (((b - a) cross: (c - a)) length / 2) ].
	^ s
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testSubdivideQuadruplesAndKeepsArea [
	| ed a0 |
	ed := self stripEditor. a0 := self area: ed.
	ed subdivide: (ed select: (self j: '{"label":"leather"}')) times: 2.
	self assert: ed triangleCount equals: 20 * 16.
	self assert: ((self area: ed) - a0) abs < 1e-9
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testCentroidCutIsRaggedButPlaneClipIsExact [
	| ed lab maxX |
	"without clipping a box cut at x = 0.35 keeps whole triangles whose corners reach beyond it"
	ed := self stripEditor.
	ed label: (ed select: (self j: '{"box":[-1,-1,-1,0.35,1,1]}')) as: 'cut'.
	maxX := 0.
	1 to: ed triangleCount do: [:i | (ed labelAt: i) = 'cut' ifTrue: [ (ed triangleAt: i) do: [:k | maxX := maxX max: (ed vertexAt: k) x ] ] ].
	self assert: maxX > 0.36.
	"with plane clipping the same cut ends exactly on the plane"
	ed := self stripEditor.
	self assert: (ed splitAtPlane: 'x' at: 0.35) > 0.
	ed label: (ed select: (self j: '{"box":[-1,-1,-1,0.35,1,1]}')) as: 'cut'.
	maxX := 0.
	1 to: ed triangleCount do: [:i | (ed labelAt: i) = 'cut' ifTrue: [ (ed triangleAt: i) do: [:k | maxX := maxX max: (ed vertexAt: k) x ] ] ].
	self assert: (maxX - 0.35) abs < 1e-9.
	lab := ed labelCounts. self assert: (lab at: 'cut') > 0. self assert: (lab at: 'leather') > 0
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testPlaneClipKeepsAreaNormalsAndInterpolatesColours [
	| ed a0 |
	ed := self stripEditor. a0 := self area: ed.
	ed splitAtPlane: 'x' at: 0.35.
	self assert: ((self area: ed) - a0) abs < 1e-9.
	1 to: ed triangleCount do: [:i | self assert: (ed normalOf: i) z > 0.99 ].
	"a vertex created on the plane has red = x"
	1 to: ed vertexCount do: [:k | | v | v := ed vertexAt: k. self assert: ((ed colorAt: k) at: 1) - v x < 1e-9 ]
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testFacingAndDiscAndNotSelectors [
	| ed sel |
	ed := MK3DMeshEditor fromMesh: (MK3DMesh boxW: 2 h: 2 d: 2) label: 'box'.
	self assert: ed triangleCount equals: 12.
	sel := ed select: (self j: '{"facing":["z",0.9]}'). self assert: (sel count: [:x | x ]) equals: 2.
	sel := ed select: (self j: '{"facing":["z",-0.9]}'). self assert: (sel count: [:x | x ]) equals: 2.
	sel := ed select: (self j: '{"not":{"facing":["z",0.9]}}'). self assert: (sel count: [:x | x ]) equals: 10.
	sel := ed select: (self j: '{"all":[{"facing":["z",0.9]},{"box":[-2,-2,0,2,2,2]}]}'). self assert: (sel count: [:x | x ]) equals: 2.
	sel := ed select: (self j: '{"any":[{"facing":["z",0.9]},{"facing":["z",-0.9]}]}'). self assert: (sel count: [:x | x ]) equals: 4.
	sel := ed select: (self j: '{"disc":["z",0,0,0,5]}'). self assert: (sel count: [:x | x ]) equals: 12.
	sel := ed select: (self j: '{"fplane":["x",0.5,"pos"]}'). self assert: (sel count: [:x | x ]) equals: 6
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testRemoveAndLabel [
	| ed |
	ed := MK3DMeshEditor fromMesh: (MK3DMesh boxW: 2 h: 2 d: 2) label: 'box'.
	ed label: (ed select: (self j: '{"facing":["z",0.9]}')) as: 'front'.
	self assert: (ed labelCounts at: 'front') equals: 2.
	ed remove: (ed select: (self j: '{"label":"front"}')).
	self assert: ed triangleCount equals: 10.
	self assert: (ed labelCounts includesKey: 'front') not
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testMoveSplitsSharedVertices [
	| ed sel |
	ed := MK3DMeshEditor fromMesh: (MK3DMesh boxW: 2 h: 2 d: 2) label: 'box'.
	sel := ed select: (self j: '{"facing":["z",0.9]}').
	ed move: sel by: (MKVec3 x: 0 y: 0 z: 5).
	"the +z face moved, the side faces still touch the old corners: the box is not stretched"
	self assert: ed vertexCount > 8.
	1 to: ed triangleCount do: [:i | (sel at: i) ifFalse: [ self assert: (ed centroidOf: i) z < 1.01 ] ].
	sel := ed select: (self j: '{"facing":["z",0.9]}').
	1 to: ed triangleCount do: [:i | (sel at: i) ifTrue: [ self assert: (ed centroidOf: i) z > 5.9 ] ]
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testFlatPanelFacesRequestedWay [
	| ed |
	ed := MK3DMeshEditor new.
	ed addPanel: (self j: '{"axis":"z","at":1.0,"lo":[-1,-1],"hi":[1,1],"facing":1,"label":"floor"}').
	ed addPanel: (self j: '{"axis":"z","at":-1.0,"lo":[-1,-1],"hi":[1,1],"facing":-1,"label":"ceil"}').
	self assert: ed triangleCount equals: 4.
	1 to: 2 do: [:i | self assert: (ed normalOf: i) z > 0.99 ].
	3 to: 4 do: [:i | self assert: (ed normalOf: i) z < -0.99 ]
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testCylinderWallFacesTheAxis [
	| ed |
	ed := MK3DMeshEditor new.
	ed addPanel: (self j: '{"shape":"cyl","axis":"z","c":[0,0],"r":2,"lo":0,"hi":3,"n":16,"rings":3,"label":"tube"}').
	self assert: ed triangleCount equals: 16 * 3 * 2.
	1 to: ed triangleCount do: [:i | | c n |
		c := ed centroidOf: i. n := ed normalOf: i.
		self assert: (n x * c x) + (n y * c y) < 0 ]
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testRecipeRunnerAndRoundTripToGroups [
	| ed groups |
	ed := self stripEditor.
	ed recipe: (self j: '[{"op":"split_plane","axis":"x","at":0.35},{"op":"label","select":{"box":[-1,-1,-1,0.35,1,1]},"name":"left"},{"op":"tint","select":{"label":"left"},"rgb":[0,1,0],"mix":1}]').
	groups := ed asGroups.
	self assert: groups size equals: 2.
	self assert: (groups collect: [:a | a key ]) asSet equals: #('left' 'leather') asSet.
	groups do: [:a | self assert: a value colors size equals: a value vertices size ].
	"tint only reached the left part: every colour of the left group is green, none of the other is"
	self assert: ((groups detect: [:a | a key = 'left' ]) value colors allSatisfy: [:c | (c at: 2) = 1 ]).
	self assert: ((groups detect: [:a | a key = 'leather' ]) value colors allSatisfy: [:c | (c at: 2) = 0 ])
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testDiagnoseLabelsGivesEachLabelItsOwnColour [
	| ed groups cols |
	ed := self stripEditor.
	ed recipe: (self j: '[{"op":"label","select":{"box":[-9,-9,-9,0.5,9,9]},"name":"left"},{"op":"diagnose_labels"}]').
	groups := ed asGroups.
	self assert: groups size equals: 2.
	cols := groups collect: [:g | g value colors first ].
	self deny: cols first = cols last.
	groups do: [:g | self assert: (g value colors allSatisfy: [:c | c = g value colors first ]) ]
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testRotateTurnsSelectionAboutItsCentre [
	| ed bb |
	ed := self stripEditor.
	ed recipe: (self j: '[{"op":"rotate","select":{"box":[-9,-9,-9,9,9,9]},"axis":"z","degrees":90}]').
	bb := ed bounds.
	"a 1 x 0.1 strip turned by 90 degrees is 0.1 wide and 1 tall"
	self assert: ((bb last at: 1) - (bb first at: 1)) closeTo: 0.1.
	self assert: ((bb last at: 2) - (bb first at: 2)) closeTo: 1
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testDropSmallRemovesFloatingFragments [
	| ed before |
	ed := self stripEditor.
	before := ed triangleCount.
	ed recipe: (self j: '[{"op":"panel","axis":"z","at":5,"lo":[0,0],"hi":[1,1],"facing":1,"label":"frag"},{"op":"drop_small","min_tris":5}]').
	self assert: ed triangleCount equals: before.
	self assert: (ed labelCounts includesKey: 'frag') not
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testWeldJoinsDuplicatedVerticesSoComponentsMerge [
	| ed a b |
	ed := self stripEditor.
	ed recipe: (self j: '[{"op":"move","select":{"box":[-1,-1,-1,0.5,1,1]},"by":[0,0,0]}]').
	"move split the shared vertices: two components until weld"
	a := ed componentIds asSet size.
	ed weld.
	b := ed componentIds asSet size.
	self assert: a > b.
	self assert: b equals: 1
]

{ #category : 'tests' }
MK3DMeshEditorTest >> testDiscPanelFacesTheRequestedSide [
	| ed area |
	ed := MK3DMeshEditor new.
	ed recipe: (self j: '[{"op":"panel","shape":"disc","axis":"z","at":0,"c":[0,0],"r":1,"rmin":0.5,"n":32,"facing":-1,"label":"ring"}]').
	self assert: ed triangleCount equals: 64.
	1 to: ed triangleCount do: [:i | self assert: (ed normalOf: i) z < 0 ].
	area := self area: ed.
	self assert: (area - (Float pi * 0.75)) abs < 0.1
]
