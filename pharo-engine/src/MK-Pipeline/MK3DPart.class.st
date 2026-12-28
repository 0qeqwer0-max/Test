"
One solid of a product: a mesh, where it sits, how it is turned, the direction it travels when the
product explodes, and how it is painted. An alpha below 1 makes it see-through, which is how the
shell is opened for the interior shots.
"
Class {
	#name : 'MK3DPart',
	#superclass : 'Object',
	#instVars : [ 'name', 'mesh', 'position', 'rotation', 'explodeDir', 'color', 'alpha', 'meshCenter', 'grain', 'roughness', 'ao' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DPart class >> name: a mesh: m at: p color: c [
	^ self new setName: a mesh: m at: p color: c
]

{ #category : 'initialization' }
MK3DPart >> setName: a mesh: m at: p color: c [
	name := a. mesh := m. position := p. color := c.
	rotation := MKVec3 zero. explodeDir := MKVec3 zero. alpha := 1.0.
	roughness := 0.45. ao := true
]

{ #category : 'accessing' }
MK3DPart >> name [ ^ name ]

{ #category : 'accessing' }
MK3DPart >> mesh [ ^ mesh ]

{ #category : 'accessing' }
MK3DPart >> position [ ^ position ]

{ #category : 'accessing' }
MK3DPart >> position: p [ position := p ]

{ #category : 'accessing' }
MK3DPart >> color [ ^ color ]

{ #category : 'accessing' }
MK3DPart >> color: c [ color := c ]

{ #category : 'accessing' }
MK3DPart >> grain [ ^ grain ]

{ #category : 'accessing' }
MK3DPart >> grain: anArray [
	"surface grain for the depth path: {amount. cells per unit along u. cells per unit along v}; leather is
	{0.10. 2.5. 2.5}, brushed metal {0.06. 0.2. 5}"
	grain := anArray
]

{ #category : 'accessing' }
MK3DPart >> roughness [
	"0 polished .. 1 fully rough. The studio shading widens its reflection band with this and dims it;
	the classic shading ignores it, so a classic spec renders the same whatever the value."
	^ roughness ifNil: [ 0.45 ]
]

{ #category : 'accessing' }
MK3DPart >> roughness: r [ roughness := r asFloat ]

{ #category : 'accessing' }
MK3DPart >> ao [
	"whether this part takes the baked ambient occlusion. Off is for a part that should stay exactly as
	the classic shading had it - a glass element, or a surface whose bake the caller does not trust."
	^ ao ifNil: [ true ]
]

{ #category : 'accessing' }
MK3DPart >> ao: aBoolean [ ao := aBoolean ]

{ #category : 'geometry' }
MK3DPart >> aoArray [
	"the mesh's per vertex baked AO, or nil when this part asked for AO off"
	^ self ao ifTrue: [ mesh ambientOcclusion ] ifFalse: [ nil ]
]

{ #category : 'geometry' }
MK3DPart >> aoForFace: f [
	"a flat face has no single vertex: its AO is the mean of its vertices', or 1.0 when this part is off"
	^ self ao ifTrue: [ mesh aoForFace: f ] ifFalse: [ 1.0 ]
]

{ #category : 'accessing' }
MK3DPart >> alpha [ ^ alpha ]

{ #category : 'accessing' }
MK3DPart >> alpha: a [ alpha := a ]

{ #category : 'accessing' }
MK3DPart >> rotation [ ^ rotation ]

{ #category : 'accessing' }
MK3DPart >> rotation: r [ rotation := r ]

{ #category : 'accessing' }
MK3DPart >> explode: d [ explodeDir := d ]

{ #category : 'accessing' }
MK3DPart >> explodeDir [ ^ explodeDir ]

{ #category : 'geometry' }
MK3DPart >> worldVertices: explodeAmount [
	"mesh vertices turned, moved to the part position and pushed out by the explode amount"
	| off out |
	off := position + (explodeDir * explodeAmount).
	out := Array new: mesh vertices size.
	1 to: out size do: [:i | out at: i put: ((mesh vertices at: i) rotatedBy: rotation) + off ].
	^ out
]

{ #category : 'geometry' }
MK3DPart >> worldBounds: explodeAmount [
	"the part's mesh bounds turned and moved: {min. max} in world space. Eight corners of the box, not
	every vertex, so a contact shadow costs the same on a 74 vertex cylinder as on a 7,548 vertex shell."
	| b lo hi off corners |
	b := mesh bounds. lo := b first. hi := b last.
	off := position + (explodeDir * explodeAmount).
	corners := Array new: 8.
	1 to: 8 do: [ :i | | v |
		v := MKVec3
			x: ((i bitAnd: 1) = 0 ifTrue: [ lo x ] ifFalse: [ hi x ])
			y: ((i bitAnd: 2) = 0 ifTrue: [ lo y ] ifFalse: [ hi y ])
			z: ((i bitAnd: 4) = 0 ifTrue: [ lo z ] ifFalse: [ hi z ]).
		corners at: i put: ((v rotatedBy: rotation) + off) ].
	^ { (corners inject: corners first into: [ :a :v | MKVec3 x: (a x min: v x) y: (a y min: v y) z: (a z min: v z) ]).
		(corners inject: corners first into: [ :a :v | MKVec3 x: (a x max: v x) y: (a y max: v y) z: (a z max: v z) ]) }
]

{ #category : 'geometry' }
MK3DPart >> meshCenter [
	"the middle of the mesh in model space, cached: labels hang off it"
	| s |
	meshCenter ifNil: [
		s := MKVec3 zero.
		mesh vertices do: [:v | s := s + v ].
		meshCenter := s * (1.0 / mesh vertices size) ].
	^ meshCenter
]

{ #category : 'geometry' }
MK3DPart >> anchor: explodeAmount [
	"a point in the middle of the part where it sits now, for labels and leaders"
	^ position + ((self meshCenter) rotatedBy: rotation) + (explodeDir * explodeAmount)
]
