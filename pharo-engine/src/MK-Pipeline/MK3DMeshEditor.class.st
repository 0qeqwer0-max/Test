"
General triangle mesh editing inside the engine, the Smalltalk twin of scripts/mesh_edit.py and the panel
helpers of scripts/assemble.py. One editor holds vertices, triangles and a label per triangle (a label
becomes a part when the mesh is turned back into MK3DMeshes). Selections are Arrays of Booleans, one per
triangle, built from a spec Dictionary with the same schema as the Python recipes:
  box (x0 y0 z0 x1 y1 z1, face centroid) | plane (nx ny nz d, side pos|neg) | fplane (axis fraction pos|neg)
  facing (axis threshold, normal component) | disc (axis c1 c2 rmin rmax) | label | not | all | any.
Operations: subdivide:times:, splitAtPlane:at: (exact clipping, see below), label:as:, remove:, move:by:,
tint:rgb:mix:, addPanel:, addCylinderWall:, and recipe: to run a whole list of steps.
Why splitAtPlane:at: exists: box and fplane test the CENTROID of a triangle, so a cut through long thin
triangles is as ragged as half the triangle length (the sawtooth on the leather edge). Clipping every
triangle that crosses the plane first makes the later centroid test land exactly on the plane.
Colours and UVs (Arrays of {r g b} / {u v}) are carried through every operation when present.
"
Class {
	#name : 'MK3DMeshEditor',
	#superclass : 'Object',
	#instVars : [ 'verts', 'tris', 'labels', 'colors', 'uvs' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DMeshEditor class >> fromGroups: groupPairs [
	"groupPairs: Associations name -> MK3DMesh (what MKObjLoader groupsFromFile: answers); every face is fanned into triangles"
	| e |
	e := self new.
	groupPairs do: [:a | e addMesh: a value label: a key ].
	^ e
]

{ #category : 'instance creation' }
MK3DMeshEditor class >> fromMesh: aMesh label: aString [
	^ self new addMesh: aMesh label: aString; yourself
]

{ #category : 'initialization' }
MK3DMeshEditor >> initialize [
	super initialize.
	verts := OrderedCollection new.
	tris := OrderedCollection new.
	labels := OrderedCollection new.
	colors := nil.
	uvs := nil
]

{ #category : 'accessing' }
MK3DMeshEditor >> vertexCount [ ^ verts size ]

{ #category : 'accessing' }
MK3DMeshEditor >> triangleCount [ ^ tris size ]

{ #category : 'accessing' }
MK3DMeshEditor >> labelAt: i [ ^ labels at: i ]

{ #category : 'accessing' }
MK3DMeshEditor >> triangleAt: i [ ^ tris at: i ]

{ #category : 'accessing' }
MK3DMeshEditor >> vertexAt: i [ ^ verts at: i ]

{ #category : 'accessing' }
MK3DMeshEditor >> colorAt: i [ ^ colors at: i ]

{ #category : 'accessing' }
MK3DMeshEditor >> labelCounts [
	| d |
	d := Dictionary new.
	labels do: [:l | d at: l put: (d at: l ifAbsent: [ 0 ]) + 1 ].
	^ d
]

{ #category : 'building' }
MK3DMeshEditor >> addMesh: aMesh label: aString [
	| base hasC hasU |
	base := verts size.
	hasC := aMesh colors notNil. hasU := aMesh uvs notNil.
	(verts isEmpty and: [ tris isEmpty ]) ifFalse: [ hasC := hasC and: [ colors notNil ]. hasU := hasU and: [ uvs notNil ] ].
	verts addAll: aMesh vertices.
	hasC ifTrue: [ colors ifNil: [ colors := OrderedCollection new ]. colors addAll: aMesh colors ] ifFalse: [ colors := nil ].
	hasU ifTrue: [ uvs ifNil: [ uvs := OrderedCollection new ]. uvs addAll: aMesh uvs ] ifFalse: [ uvs := nil ].
	aMesh faces do: [:f |
		2 to: f size - 1 do: [:k |
			tris add: { (f at: 1) + base. (f at: k) + base. (f at: k + 1) + base }.
			labels add: aString ] ]
]

{ #category : 'geometry' }
MK3DMeshEditor >> centroidOf: i [
	| t a b c |
	t := tris at: i.
	a := verts at: (t at: 1). b := verts at: (t at: 2). c := verts at: (t at: 3).
	^ MKVec3 x: (a x + b x + c x) / 3.0 y: (a y + b y + c y) / 3.0 z: (a z + b z + c z) / 3.0
]

{ #category : 'geometry' }
MK3DMeshEditor >> normalOf: i [
	| t a b c |
	t := tris at: i.
	a := verts at: (t at: 1). b := verts at: (t at: 2). c := verts at: (t at: 3).
	^ ((b - a) cross: (c - a)) normalized
]

{ #category : 'geometry' }
MK3DMeshEditor >> axisIndex: aString [
	^ #('x' 'y' 'z') indexOf: aString asString asLowercase
]

{ #category : 'geometry' }
MK3DMeshEditor >> component: axis of: v [
	^ axis = 1 ifTrue: [ v x ] ifFalse: [ axis = 2 ifTrue: [ v y ] ifFalse: [ v z ] ]
]

{ #category : 'geometry' }
MK3DMeshEditor >> bounds [
	| lo hi |
	lo := (1 to: 3) collect: [:ax | verts inject: Float infinity into: [:m :v | m min: (self component: ax of: v) ] ].
	hi := (1 to: 3) collect: [:ax | verts inject: Float negativeInfinity into: [:m :v | m max: (self component: ax of: v) ] ].
	^ { lo. hi }
]

{ #category : 'selecting' }
MK3DMeshEditor >> select: spec [
	"answers an Array of Booleans, one per triangle; spec is a Dictionary (e.g. parsed from JSON)"
	| out |
	out := Array new: tris size withAll: false.
	(spec includesKey: 'box') ifTrue: [ | b |
		b := spec at: 'box'.
		1 to: tris size do: [:i | | c |
			c := self centroidOf: i.
			out at: i put: ((c x between: (b at: 1) and: (b at: 4)) and: [ (c y between: (b at: 2) and: (b at: 5)) and: [ c z between: (b at: 3) and: (b at: 6) ] ]) ].
		^ out ].
	(spec includesKey: 'plane') ifTrue: [ | p n d pos |
		p := spec at: 'plane'. n := MKVec3 x: (p at: 1) y: (p at: 2) z: (p at: 3). d := p at: 4.
		pos := (spec at: 'side' ifAbsent: [ 'pos' ]) = 'pos'.
		1 to: tris size do: [:i | | v | v := ((self centroidOf: i) dot: n) - d. out at: i put: (pos ifTrue: [ v >= 0 ] ifFalse: [ v < 0 ]) ].
		^ out ].
	(spec includesKey: 'fplane') ifTrue: [ | f ax bb cut |
		f := spec at: 'fplane'. ax := self axisIndex: (f at: 1). bb := self bounds.
		cut := (self component: ax of: (MKVec3 x: (bb first at: 1) y: (bb first at: 2) z: (bb first at: 3)))
			+ ((f at: 2) * ((bb last at: ax) - (bb first at: ax))).
		1 to: tris size do: [:i | | v | v := (self component: ax of: (self centroidOf: i)) - cut. out at: i put: ((f at: 3) = 'pos' ifTrue: [ v >= 0 ] ifFalse: [ v < 0 ]) ].
		^ out ].
	(spec includesKey: 'facing') ifTrue: [ | f ax t |
		f := spec at: 'facing'. ax := self axisIndex: (f at: 1). t := f at: 2.
		1 to: tris size do: [:i | | n | n := self component: ax of: (self normalOf: i). out at: i put: (t >= 0 ifTrue: [ n > t ] ifFalse: [ n < t ]) ].
		^ out ].
	(spec includesKey: 'disc') ifTrue: [ | f ax o1 o2 |
		f := spec at: 'disc'. ax := self axisIndex: (f at: 1).
		o1 := (#(2 1 1) at: ax). o2 := (#(3 3 2) at: ax).
		1 to: tris size do: [:i | | c r |
			c := self centroidOf: i.
			r := (((self component: o1 of: c) - (f at: 2)) squared + ((self component: o2 of: c) - (f at: 3)) squared) sqrt.
			out at: i put: (r >= (f at: 4) and: [ r <= (f at: 5) ]) ].
		^ out ].
	(spec includesKey: 'label') ifTrue: [
		1 to: tris size do: [:i | out at: i put: (labels at: i) = (spec at: 'label') ].
		^ out ].
	(spec includesKey: 'not') ifTrue: [ ^ (self select: (spec at: 'not')) collect: [:x | x not ] ].
	(spec includesKey: 'all') ifTrue: [ | sels |
		sels := (spec at: 'all') collect: [:s | self select: s ].
		^ (1 to: tris size) collect: [:i | sels allSatisfy: [:s | s at: i ] ] ].
	(spec includesKey: 'any') ifTrue: [ | sels |
		sels := (spec at: 'any') collect: [:s | self select: s ].
		^ (1 to: tris size) collect: [:i | sels anySatisfy: [:s | s at: i ] ] ].
	self error: 'bad selector ', spec printString
]

{ #category : 'editing' }
MK3DMeshEditor >> label: sel as: aString [
	1 to: tris size do: [:i | (sel at: i) ifTrue: [ labels at: i put: aString ] ]
]

{ #category : 'editing' }
MK3DMeshEditor >> remove: sel [
	| nt nl |
	nt := OrderedCollection new. nl := OrderedCollection new.
	1 to: tris size do: [:i | (sel at: i) ifFalse: [ nt add: (tris at: i). nl add: (labels at: i) ] ].
	tris := nt. labels := nl
]

{ #category : 'editing' }
MK3DMeshEditor >> tint: sel rgb: rgb mix: mix [
	"needs vertex colours; vertices shared with unselected triangles are split first so only the selection changes"
	| used |
	colors ifNil: [ ^ self ].
	self splitSharedVerticesFor: sel.
	used := Set new.
	1 to: tris size do: [:i | (sel at: i) ifTrue: [ (tris at: i) do: [:v | used add: v ] ] ].
	used do: [:v | | c |
		c := colors at: v.
		colors at: v put: { (c at: 1) * (1 - mix) + ((rgb at: 1) * mix). (c at: 2) * (1 - mix) + ((rgb at: 2) * mix). (c at: 3) * (1 - mix) + ((rgb at: 3) * mix) } ]
]

{ #category : 'editing' }
MK3DMeshEditor >> move: sel by: aVec [
	| used |
	self splitSharedVerticesFor: sel.
	used := Set new.
	1 to: tris size do: [:i | (sel at: i) ifTrue: [ (tris at: i) do: [:v | used add: v ] ] ].
	used do: [:v | verts at: v put: (verts at: v) + aVec ]
]

{ #category : 'editing' }
MK3DMeshEditor >> splitSharedVerticesFor: sel [
	"a vertex used by both selected and unselected triangles is duplicated for the selected ones"
	| selUsed otherUsed shared map |
	selUsed := Set new. otherUsed := Set new.
	1 to: tris size do: [:i | (sel at: i) ifTrue: [ selUsed addAll: (tris at: i) ] ifFalse: [ otherUsed addAll: (tris at: i) ] ].
	shared := selUsed select: [:v | otherUsed includes: v ].
	shared isEmpty ifTrue: [ ^ self ].
	map := Dictionary new.
	shared do: [:v |
		verts add: (verts at: v).
		colors ifNotNil: [ colors add: (colors at: v) ].
		uvs ifNotNil: [ uvs add: (uvs at: v) ].
		map at: v put: verts size ].
	1 to: tris size do: [:i | (sel at: i) ifTrue: [ tris at: i put: ((tris at: i) collect: [:v | map at: v ifAbsent: [ v ] ]) ] ]
]

{ #category : 'editing' }
MK3DMeshEditor >> subdivide: sel times: n [
	"split each selected triangle into 4 by its edge midpoints, n rounds; labels, colours and UVs carry over"
	| s |
	s := sel.
	n timesRepeat: [ | nt nl ns |
		nt := OrderedCollection new. nl := OrderedCollection new. ns := OrderedCollection new.
		1 to: tris size do: [:i | | t |
			t := tris at: i.
			(s at: i)
				ifFalse: [ nt add: t. nl add: (labels at: i). ns add: false ]
				ifTrue: [ | m01 m12 m20 a b c |
					a := t at: 1. b := t at: 2. c := t at: 3.
					m01 := self midpointOf: a and: b. m12 := self midpointOf: b and: c. m20 := self midpointOf: c and: a.
					{ { a. m01. m20 }. { m01. b. m12 }. { m20. m12. c }. { m01. m12. m20 } } do: [:q |
						nt add: q. nl add: (labels at: i). ns add: true ] ] ].
		tris := nt. labels := nl. s := ns asArray ]
]

{ #category : 'editing' }
MK3DMeshEditor >> midpointOf: a and: b [
	verts add: ((verts at: a) + (verts at: b)) * 0.5.
	colors ifNotNil: [ | ca cb | ca := colors at: a. cb := colors at: b.
		colors add: { ((ca at: 1) + (cb at: 1)) / 2. ((ca at: 2) + (cb at: 2)) / 2. ((ca at: 3) + (cb at: 3)) / 2 } ].
	uvs ifNotNil: [ | ua ub | ua := uvs at: a. ub := uvs at: b.
		uvs add: { ((ua at: 1) + (ub at: 1)) / 2. ((ua at: 2) + (ub at: 2)) / 2 } ].
	^ verts size
]

{ #category : 'editing' }
MK3DMeshEditor >> vertexOnEdge: a to: b distances: da and: db [
	"a new vertex where the edge a-b meets the plane (signed distances da, db have opposite signs)"
	| t |
	t := da / (da - db).
	verts add: (verts at: a) + (((verts at: b) - (verts at: a)) * t).
	colors ifNotNil: [ | ca cb | ca := colors at: a. cb := colors at: b.
		colors add: { (ca at: 1) + (((cb at: 1) - (ca at: 1)) * t). (ca at: 2) + (((cb at: 2) - (ca at: 2)) * t). (ca at: 3) + (((cb at: 3) - (ca at: 3)) * t) } ].
	uvs ifNotNil: [ | ua ub | ua := uvs at: a. ub := uvs at: b.
		uvs add: { (ua at: 1) + (((ub at: 1) - (ua at: 1)) * t). (ua at: 2) + (((ub at: 2) - (ua at: 2)) * t) } ].
	^ verts size
]

{ #category : 'editing' }
MK3DMeshEditor >> splitAtPlane: axisName at: value [
	"clip every triangle that crosses the plane axis = value into triangles that lie on one side each, so a
	later centroid based selection (box, fplane, plane) has an exactly straight boundary. Answers the number of
	triangles that were split. Labels, colours and UVs carry over (interpolated at the new vertices)."
	| ax nt nl split eps |
	ax := self axisIndex: axisName.
	eps := 1.0e-9.
	nt := OrderedCollection new. nl := OrderedCollection new. split := 0.
	1 to: tris size do: [:i | | t d pos neg |
		t := tris at: i.
		d := t collect: [:v | (self component: ax of: (verts at: v)) - value ].
		pos := d anySatisfy: [:x | x > eps ]. neg := d anySatisfy: [:x | x < eps negated ].
		(pos and: [ neg ])
			ifFalse: [ nt add: t. nl add: (labels at: i) ]
			ifTrue: [ | poly |
				split := split + 1.
				"Sutherland-Hodgman against the plane, keeping both sides: walk the edges, emit crossing vertices"
				poly := OrderedCollection new.
				1 to: 3 do: [:k | | a b da db |
					a := t at: k. b := t at: (k \\ 3) + 1. da := d at: k. db := d at: (k \\ 3) + 1.
					poly add: { a. da }.
					((da > eps and: [ db < eps negated ]) or: [ da < eps negated and: [ db > eps ] ])
						ifTrue: [ poly add: { self vertexOnEdge: a to: b distances: da and: db. 0.0 } ] ].
				"cut the polygon (3 to 5 vertices) into pieces that do not straddle: split at the zero vertices"
				self fanSplit: poly into: nt labels: nl label: (labels at: i) ] ].
	tris := nt. labels := nl.
	^ split
]

{ #category : 'editing' }
MK3DMeshEditor >> fanSplit: poly into: nt labels: nl label: aLabel [
	"poly: ordered {vertex. signedDistance} pairs; the zero distance entries are the two cut vertices. The
	polygon is cut along the segment between them into a positive and a negative part, each fanned into triangles."
	| zeros k1 k2 part1 part2 |
	zeros := (1 to: poly size) select: [:i | ((poly at: i) at: 2) abs < 1.0e-9 ].
	zeros size < 2 ifTrue: [ "a corner lies exactly on the plane: the triangle is already one-sided or touches; keep as a fan"
		self emitFan: (poly collect: [:p | p first ]) into: nt labels: nl label: aLabel. ^ self ].
	k1 := zeros first. k2 := zeros last.
	part1 := (k1 to: k2) collect: [:i | (poly at: i) first ].
	part2 := OrderedCollection new.
	k2 to: poly size do: [:i | part2 add: (poly at: i) first ].
	1 to: k1 do: [:i | part2 add: (poly at: i) first ].
	self emitFan: part1 into: nt labels: nl label: aLabel.
	self emitFan: part2 into: nt labels: nl label: aLabel
]

{ #category : 'editing' }
MK3DMeshEditor >> emitFan: vs into: nt labels: nl label: aLabel [
	2 to: vs size - 1 do: [:k |
		nt add: { vs first. (vs at: k). (vs at: k + 1) }.
		nl add: aLabel ]
]

{ #category : 'panels' }
MK3DMeshEditor >> addVertex: aVec [
	verts add: aVec.
	colors ifNotNil: [ colors add: { 0.5. 0.5. 0.5 } ].
	uvs ifNotNil: [ uvs add: { 0. 0 } ].
	^ verts size
]

{ #category : 'panels' }
MK3DMeshEditor >> addPanel: pn [
	"a flat quad (two triangles): axis x|y|z, at, lo {a b}, hi {a b} over the two other axes in order, facing 1 or -1
	(the side its normal points to; this rasteriser culls back faces), label. Same keys as assemble.py panels."
	| ax o1 o2 sg q idx flip n |
	(pn at: 'shape' ifAbsent: [ 'flat' ]) = 'cyl' ifTrue: [ ^ self addCylinderWall: pn ].
	(pn at: 'shape' ifAbsent: [ 'flat' ]) = 'disc' ifTrue: [ ^ self addDiscPanel: pn ].
	ax := self axisIndex: (pn at: 'axis'). o1 := #(2 1 1) at: ax. o2 := #(3 3 2) at: ax.
	sg := pn at: 'facing' ifAbsent: [ 1 ].
	q := { { (pn at: 'lo') at: 1. (pn at: 'lo') at: 2 }. { (pn at: 'hi') at: 1. (pn at: 'lo') at: 2 }.
		{ (pn at: 'hi') at: 1. (pn at: 'hi') at: 2 }. { (pn at: 'lo') at: 1. (pn at: 'hi') at: 2 } }.
	idx := q collect: [:ab | | c |
		c := Array new: 3. c at: ax put: (pn at: 'at'). c at: o1 put: ab first. c at: o2 put: ab last.
		self addVertex: (MKVec3 x: (c at: 1) y: (c at: 2) z: (c at: 3)) ].
	n := ((verts at: (idx at: 2)) - (verts at: (idx at: 1))) cross: ((verts at: (idx at: 3)) - (verts at: (idx at: 1))).
	flip := ((self component: ax of: n) * sg) < 0.
	flip
		ifTrue: [ tris add: { idx at: 1. idx at: 3. idx at: 2 }. tris add: { idx at: 1. idx at: 4. idx at: 3 } ]
		ifFalse: [ tris add: { idx at: 1. idx at: 2. idx at: 3 }. tris add: { idx at: 1. idx at: 3. idx at: 4 } ].
	2 timesRepeat: [ labels add: (pn at: 'label' ifAbsent: [ 'interior' ]) ]
]

{ #category : 'panels' }
MK3DMeshEditor >> addCylinderWall: pn [
	"an inward facing cylinder wall: axis, c {a b} centre on the other two axes, r, lo, hi along the axis, n sides, rings"
	| ax o1 o2 n k rows c lbl |
	ax := self axisIndex: (pn at: 'axis'). o1 := #(2 1 1) at: ax. o2 := #(3 3 2) at: ax.
	n := pn at: 'n' ifAbsent: [ 32 ]. k := pn at: 'rings' ifAbsent: [ 4 ].
	c := pn at: 'c'. lbl := pn at: 'label' ifAbsent: [ 'interior' ].
	rows := (0 to: k) collect: [:j | | z |
		z := (pn at: 'lo') + (((pn at: 'hi') - (pn at: 'lo')) * j / k).
		(1 to: n) collect: [:i | | a p |
			a := (i - 1) / n * 2 * Float pi. p := Array new: 3.
			p at: ax put: z. p at: o1 put: (c at: 1) + ((pn at: 'r') * a cos). p at: o2 put: (c at: 2) + ((pn at: 'r') * a sin).
			self addVertex: (MKVec3 x: (p at: 1) y: (p at: 2) z: (p at: 3)) ] ].
	1 to: k do: [:j | 1 to: n do: [:i | | i2 a b cc d |
		i2 := i \\ n + 1.
		a := (rows at: j) at: i. b := (rows at: j) at: i2. cc := (rows at: j + 1) at: i2. d := (rows at: j + 1) at: i.
		"wound so the normals point at the axis"
		tris add: { a. cc. b }. tris add: { a. d. cc }.
		2 timesRepeat: [ labels add: lbl ] ] ].
	self flipInwardCylinder: n * (k + 1) triangles: n * k * 2 axis: ax centre: c
]

{ #category : 'panels' }
MK3DMeshEditor >> flipInwardCylinder: nv triangles: nt axis: ax centre: c [
	"make sure the newest nt triangles face the cylinder axis (checked on the first one), flip them all if not"
	| first t mid cen n o1 o2 base |
	base := tris size - nt.
	o1 := #(2 1 1) at: ax. o2 := #(3 3 2) at: ax.
	first := base + 1. t := tris at: first.
	n := ((verts at: (t at: 2)) - (verts at: (t at: 1))) cross: ((verts at: (t at: 3)) - (verts at: (t at: 1))).
	mid := self centroidOf: first.
	cen := Array new: 3. cen at: ax put: (self component: ax of: mid). cen at: o1 put: (c at: 1). cen at: o2 put: (c at: 2).
	(n dot: (mid - (MKVec3 x: (cen at: 1) y: (cen at: 2) z: (cen at: 3)))) > 0 ifTrue: [
		first to: tris size do: [:i | | q | q := tris at: i. tris at: i put: { q at: 1. q at: 3. q at: 2 } ] ]
]

{ #category : 'editing' }
MK3DMeshEditor >> rotate: sel axis: axisName degrees: deg about: aboutOrNil [
	"rotates the vertices of the selected triangles about an axis through 'about' {x y z} (default: their centre).
	Vertices shared with unselected triangles are split first. Same convention as mesh_edit.py rotate."
	| used i j a cs sn c n |
	self splitSharedVerticesFor: sel.
	used := Set new.
	1 to: tris size do: [:t | (sel at: t) ifTrue: [ (tris at: t) do: [:v | used add: v ] ] ].
	used isEmpty ifTrue: [ ^ self ].
	n := used size.
	c := aboutOrNil
		ifNil: [ | sx sy sz | sx := 0. sy := 0. sz := 0.
			used do: [:v | | p | p := verts at: v. sx := sx + p x. sy := sy + p y. sz := sz + p z ].
			{ sx / n. sy / n. sz / n } ]
		ifNotNil: [:o | o ].
	i := { 2. 3. 1 } at: (self axisIndex: axisName). j := { 3. 1. 2 } at: (self axisIndex: axisName).
	a := deg degreesToRadians. cs := a cos. sn := a sin.
	used do: [:v | | p q ci cj |
		p := verts at: v. q := { p x - (c at: 1). p y - (c at: 2). p z - (c at: 3) }.
		ci := q at: i. cj := q at: j.
		q at: i put: (cs * ci) - (sn * cj). q at: j put: (sn * ci) + (cs * cj).
		verts at: v put: (MKVec3 x: (q at: 1) + (c at: 1) y: (q at: 2) + (c at: 2) z: (q at: 3) + (c at: 3)) ]
]

{ #category : 'editing' }
MK3DMeshEditor >> componentIds [
	"connected components over shared vertex indices: an Array, one component number per triangle"
	| parent find ids |
	parent := (1 to: verts size) asArray.
	find := nil.
	find := [:x | | r | r := x. [ (parent at: r) = r ] whileFalse: [ r := parent at: r ]. parent at: x put: r. r ].
	tris do: [:t | 1 to: 2 do: [:k | | ra rb |
		ra := find value: (t at: k). rb := find value: (t at: k + 1).
		ra = rb ifFalse: [ parent at: rb put: ra ] ] ].
	ids := tris collect: [:t | find value: (t at: 1) ].
	^ ids asArray
]

{ #category : 'editing' }
MK3DMeshEditor >> weld [
	"merges vertices at the same position (6 digits), so components and shared-edge logic see one surface"
	| map newIdx |
	map := Dictionary new. newIdx := Array new: verts size.
	1 to: verts size do: [:k | | p key |
		p := verts at: k.
		key := { (p x * 1000000) rounded. (p y * 1000000) rounded. (p z * 1000000) rounded }.
		newIdx at: k put: (map at: key ifAbsentPut: [ k ]) ].
	tris := tris collect: [:t | { newIdx at: (t at: 1). newIdx at: (t at: 2). newIdx at: (t at: 3) } ]
]

{ #category : 'editing' }
MK3DMeshEditor >> dropSmall: minTris [
	"removes connected components with fewer than minTris triangles (floating fragments); weld first for unwelded meshes"
	| ids counts sel |
	ids := self componentIds. counts := Dictionary new.
	ids do: [:k | counts at: k put: (counts at: k ifAbsent: [ 0 ]) + 1 ].
	sel := ids collect: [:k | (counts at: k) < minTris ].
	self remove: sel
]

{ #category : 'panels' }
MK3DMeshEditor >> addDiscPanel: pn [
	"a flat disc or ring (blocker disc, bezel ring): axis, at, c {a b}, r (outer), rmin (default 0), n sides, facing 1|-1, label"
	| ax o1 o2 n c r r0 sg lbl rows |
	ax := self axisIndex: (pn at: 'axis'). o1 := #(2 1 1) at: ax. o2 := #(3 3 2) at: ax.
	n := pn at: 'n' ifAbsent: [ 48 ]. c := pn at: 'c'. r := pn at: 'r'. r0 := pn at: 'rmin' ifAbsent: [ 0 ].
	sg := pn at: 'facing' ifAbsent: [ 1 ]. lbl := pn at: 'label' ifAbsent: [ 'interior' ].
	rows := { r0. r } collect: [:rad | (1 to: n) collect: [:k | | a p |
		a := (k - 1) / n * 2 * Float pi. p := Array new: 3.
		p at: ax put: (pn at: 'at'). p at: o1 put: (c at: 1) + (rad * a cos). p at: o2 put: (c at: 2) + (rad * a sin).
		self addVertex: (MKVec3 x: (p at: 1) y: (p at: 2) z: (p at: 3)) ] ].
	1 to: n do: [:k | | k2 a b d e q |
		k2 := k \\ n + 1. a := rows first at: k. b := rows first at: k2. d := rows last at: k2. e := rows last at: k.
		q := { { a. b. d }. { a. d. e } }.
		q do: [:t | | nv tt |
			nv := ((verts at: (t at: 2)) - (verts at: (t at: 1))) cross: ((verts at: (t at: 3)) - (verts at: (t at: 1))).
			tt := (self component: ax of: nv) * sg < 0 ifTrue: [ { t at: 1. t at: 3. t at: 2 } ] ifFalse: [ t ].
			nv length > 1.0e-12 ifTrue: [ tris add: tt. labels add: lbl ] ] ]
]

{ #category : 'recipes' }
MK3DMeshEditor >> recipe: steps [
	"runs a list of step Dictionaries (the mesh_edit.py JSON schema): subdivide, split_plane, label, remove, tint, move, panel"
	steps do: [:st | | op |
		op := st at: 'op'.
		op = 'subdivide' ifTrue: [ self subdivide: (self select: (st at: 'select')) times: (st at: 'times' ifAbsent: [ 1 ]) ].
		op = 'split_plane' ifTrue: [ self splitAtPlane: (st at: 'axis') at: (st at: 'at') ].
		op = 'label' ifTrue: [ self label: (self select: (st at: 'select')) as: (st at: 'name') ].
		op = 'remove' ifTrue: [ self remove: (self select: (st at: 'select')) ].
		op = 'tint' ifTrue: [ self tint: (self select: (st at: 'select')) rgb: (st at: 'rgb') mix: (st at: 'mix' ifAbsent: [ 0.5 ]) ].
		op = 'move' ifTrue: [ | b | b := st at: 'by'. self move: (self select: (st at: 'select')) by: (MKVec3 x: (b at: 1) y: (b at: 2) z: (b at: 3)) ].
		op = 'panel' ifTrue: [ self addPanel: st ].
		op = 'weld' ifTrue: [ self weld ].
		op = 'drop_small' ifTrue: [ self dropSmall: (st at: 'min_tris') ].
		op = 'rotate' ifTrue: [ self rotate: (self select: (st at: 'select')) axis: (st at: 'axis') degrees: (st at: 'degrees') about: (st at: 'about' ifAbsent: [ nil ]) ].
		op = 'diagnose_labels' ifTrue: [ self tintEachLabelDifferently ] ]
]

{ #category : 'operations' }
MK3DMeshEditor >> tintEachLabelDifferently [
	"diagnostic: every label gets its own flat colour (mix 1), to see which triangles a recipe really reached"
	| pal i |
	pal := #(#(1 0.1 0.1) #(0.1 1 0.1) #(0.2 0.4 1) #(1 1 0.1) #(1 0.1 1) #(0.1 1 1) #(1 0.6 0.1) #(0.6 0.3 1)).
	i := 0.
	self labelCounts keys sorted do: [:l |
		i := i + 1.
		self tint: (self select: { 'label' -> l } asDictionary) rgb: (pal at: i - 1 \\ pal size + 1) mix: 1 ]
]

{ #category : 'converting' }
MK3DMeshEditor >> asGroups [
	"back to what MKObjLoader groupsFromFile: answers: label -> MK3DMesh (own vertex arrays), triangles only"
	| order |
	order := OrderedCollection new.
	labels do: [:l | (order includes: l) ifFalse: [ order add: l ] ].
	^ order collect: [:name | | map v f cv uv |
		map := Dictionary new. v := OrderedCollection new. f := OrderedCollection new.
		cv := OrderedCollection new. uv := OrderedCollection new.
		1 to: tris size do: [:i | (labels at: i) = name ifTrue: [
			f add: ((tris at: i) collect: [:k |
				map at: k ifAbsentPut: [ v add: (verts at: k). colors ifNotNil: [ cv add: (colors at: k) ]. uvs ifNotNil: [ uv add: (uvs at: k) ]. v size ] ]) ] ].
		name -> ((MK3DMesh vertices: v asArray faces: f asArray)
			colors: (colors ifNil: [ nil ] ifNotNil: [ cv asArray ]);
			uvs: (uvs ifNil: [ nil ] ifNotNil: [ uv asArray ]);
			yourself) ]
]
