"
A polygon mesh in model space: vertices (MKVec3) and faces (arrays of three or more 1-based vertex
indices, counter-clockwise seen from outside, so the normal of a face points out of the solid).
boxW:h:d:, cylinderR:from:to:sides: and discR:at:sides: build the simple solids a product can be
assembled from, so no CAD file is needed; MKObjLoader reads a real OBJ file into the same shape.
"
Class {
	#name : 'MK3DMesh',
	#superclass : 'Object',
	#instVars : [ 'vertices', 'faces', 'normals', 'colors', 'uvs', 'texture', 'ao' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DMesh class >> vertices: v faces: f [
	^ self new setVertices: v faces: f
]

{ #category : 'initialization' }
MK3DMesh >> setVertices: v faces: f [
	vertices := v. faces := f. normals := nil
]

{ #category : 'accessing' }
MK3DMesh >> colors [
	"per-vertex colours as an Array of {r. g. b} (0..1), or nil: baked texture colour from an imported mesh"
	^ colors
]

{ #category : 'accessing' }
MK3DMesh >> colors: anArray [ colors := anArray ]

{ #category : 'accessing' }
MK3DMesh >> uvs [
	"per-vertex texture coordinates as an Array of {u. v} (v runs down the image, as in glTF), or nil"
	^ uvs
]

{ #category : 'accessing' }
MK3DMesh >> uvs: anArray [ uvs := anArray ]

{ #category : 'accessing' }
MK3DMesh >> texture [ ^ texture ]

{ #category : 'accessing' }
MK3DMesh >> texture: aTexture [ texture := aTexture ]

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


{ #category : 'geometry' }
MK3DMesh >> ambientOcclusion [
	"One value per vertex, 0 (enclosed) to 1 (open), baked once per mesh and cached: the caller pays
	this at build time, never per frame.
	The method: a 24-cubed occupancy grid over the bounds, marked by the mesh's own vertices, then for
	each vertex a fixed fan of eighteen directions - the twelve cube diagonals and the six axes - cosine
	weighted, and a direction only counts when it is within about 72 degrees of the vertex normal
	(dn > 0.30). Each ray is sampled at 3, 4, ... 10 cells out and stops at the first marked cell; the
	value is 1 - (sum of the weights of the rays that hit) / (sum of the weights of the rays cast).
	Three cells out, not two: a ray two cells out still passes through the cell shell of the surface it
	left, and on a convex sphere that read as 0.59 - a convex surface occluding itself, which is the
	failure this bake must not have. At three, a sphere, a box and a cylinder bake to exactly 1.0 and
	only a real crease darkens: a torus (R 52, r 20) bakes to min 0.36, mean 0.91 at its inner equator.
	No trig and no random numbers, so the same mesh bakes to the same values every run.
	Measured on this machine: 6 ms for a 2,498 vertex sphere, 4 ms for a 1,152 vertex torus."
	| b lo hi ext cell n grid dirs out nrm |
	ao ifNotNil: [ ^ ao ].
	b := self bounds. lo := b first. hi := b last.
	ext := ((hi x - lo x) max: ((hi y - lo y) max: (hi z - lo z))) max: 0.0001.
	n := 24.
	cell := ext / n.
	grid := ByteArray new: n * n * n.
	"mark the cells the vertices fall in"
	vertices do: [ :v | | ix iy iz |
		ix := (((v x - lo x) / cell) floor min: n - 1) max: 0.
		iy := (((v y - lo y) / cell) floor min: n - 1) max: 0.
		iz := (((v z - lo z) / cell) floor min: n - 1) max: 0.
		grid at: (iz * n * n) + (iy * n) + ix + 1 put: 1 ].
	dirs := { { 1. 1. 0 }. { 1. -1. 0 }. { -1. 1. 0 }. { -1. -1. 0 }.
		{ 1. 0. 1 }. { 1. 0. -1 }. { -1. 0. 1 }. { -1. 0. -1 }.
		{ 0. 1. 1 }. { 0. 1. -1 }. { 0. -1. 1 }. { 0. -1. -1 }.
		{ 1. 0. 0 }. { -1. 0. 0 }. { 0. 1. 0 }. { 0. -1. 0 }. { 0. 0. 1 }. { 0. 0. -1 } }
		collect: [ :d | | l |
			l := (((d at: 1) * (d at: 1)) + ((d at: 2) * (d at: 2)) + ((d at: 3) * (d at: 3))) sqrt.
			MKVec3 x: (d at: 1) / l y: (d at: 2) / l z: (d at: 3) / l ].
	nrm := self normals.
	out := Float64Array new: vertices size.
	1 to: vertices size do: [ :i | | v nv occ total |
		v := vertices at: i. nv := nrm at: i. occ := 0.0. total := 0.0.
		dirs do: [ :d | | dn stop |
			dn := ((d x * nv x) + (d y * nv y)) + (d z * nv z).
			dn > 0.30 ifTrue: [
				total := total + dn. stop := false.
				1 to: 8 do: [ :k | stop ifFalse: [ | px py pz ix iy iz |
					px := v x + (d x * cell * (k + 2)).
					py := v y + (d y * cell * (k + 2)).
					pz := v z + (d z * cell * (k + 2)).
					ix := ((px - lo x) / cell) floor. iy := ((py - lo y) / cell) floor. iz := ((pz - lo z) / cell) floor.
					((ix < 0 or: [ ix >= n ]) or: [ (iy < 0 or: [ iy >= n ]) or: [ iz < 0 or: [ iz >= n ] ] ])
						ifTrue: [ stop := true ]
						ifFalse: [ (grid at: (iz * n * n) + (iy * n) + ix + 1) = 1
							ifTrue: [ occ := occ + dn. stop := true ] ] ] ] ] ].
		out at: i put: (total = 0 ifTrue: [ 1.0 ] ifFalse: [ (1.0 - (occ / total)) max: 0.0 ]) ].
	ao := out.
	^ ao
]

{ #category : 'geometry' }
MK3DMesh >> ao [ ^ ao ]

{ #category : 'geometry' }
MK3DMesh >> aoAt: i [ ^ self ambientOcclusion at: i ]

{ #category : 'geometry' }
MK3DMesh >> aoForFace: f [
	"the mean of the face's vertex AO, summed in face order and divided by the face's vertex count: the
	native path adds the same numbers in the same order, so a flat face shades identically both ways"
	| s |
	s := 0.0.
	f do: [ :i | s := s + (self aoAt: i) ].
	^ s / f size
]

{ #category : 'transforming' }
MK3DMesh >> scaledBy: s [
	^ (MK3DMesh vertices: (vertices collect: [:v | v * s ]) faces: faces) colors: colors; uvs: uvs; texture: texture; yourself
]

{ #category : 'transforming' }
MK3DMesh >> translatedBy: t [
	^ (MK3DMesh vertices: (vertices collect: [:v | v + t ]) faces: faces) colors: colors; uvs: uvs; texture: texture; yourself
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

{ #category : 'geometry' }
MK3DMesh >> normals [
	"area weighted vertex normals: every face adds its un-normalised normal to its vertices, then each
	vertex is normalised. Cached: a mesh does not change once it is built."
	| nx ny nz out |
	normals ifNotNil: [ ^ normals ].
	nx := Float64Array new: vertices size.
	ny := Float64Array new: vertices size.
	nz := Float64Array new: vertices size.
	faces do: [:f | | a b c u v n |
		a := vertices at: (f at: 1). b := vertices at: (f at: 2). c := vertices at: (f at: 3).
		u := b - a. v := c - a.
		n := u cross: v.
		f do: [:i |
			nx at: i put: (nx at: i) + (n x).
			ny at: i put: (ny at: i) + (n y).
			nz at: i put: (nz at: i) + (n z) ] ].
	out := Array new: vertices size.
	1 to: out size do: [:i | | l |
		l := (((nx at: i) squared) + ((ny at: i) squared) + ((nz at: i) squared)) sqrt.
		l := l max: 1.0e-9.
		out at: i put: (MKVec3 x: (nx at: i) / l y: (ny at: i) / l z: (nz at: i) / l) ].
	normals := out.
	^ normals
]

{ #category : 'building' }
MK3DMesh class >> lathe: profile sides: n [
	"revolve a profile of {radius. z} pairs around the z axis. A radius of 0 at either end closes the
	solid with a pole, so a lens cap, a screw head or a whole lens barrel is one call."
	| verts faces idx |
	verts := OrderedCollection new.
	faces := OrderedCollection new.
	idx := Array new: profile size.
	1 to: profile size do: [:i | | p r z |
		p := profile at: i. r := (p at: 1) asFloat. z := (p at: 2) asFloat.
		r <= 1.0e-9
			ifTrue: [ verts add: (MKVec3 x: 0 y: 0 z: z). idx at: i put: { verts size } ]
			ifFalse: [ | row |
				row := Array new: n.
				1 to: n do: [:j | | a |
					a := (j - 1) / n * 2 * Float pi.
					verts add: (MKVec3 x: (a cos * r) y: (a sin * r) z: z).
					row at: j put: verts size ].
				idx at: i put: row ] ].
	1 to: profile size - 1 do: [:i | | lo hi |
		lo := idx at: i. hi := idx at: i + 1.
		lo size = 1
			ifTrue: [ 1 to: n do: [:j | | j2 | j2 := (j \\ n) + 1. faces add: { lo first. (hi at: j2). (hi at: j) } ] ]
			ifFalse: [ hi size = 1
				ifTrue: [ 1 to: n do: [:j | | j2 | j2 := (j \\ n) + 1. faces add: { (lo at: j). (lo at: j2). hi first } ] ]
				ifFalse: [ 1 to: n do: [:j | | j2 | j2 := (j \\ n) + 1.
					faces add: { (lo at: j). (lo at: j2). (hi at: j2). (hi at: j) } ] ] ] ].
	^ self vertices: verts asArray faces: faces asArray
]

{ #category : 'building' }
MK3DMesh class >> sphereR: r sides: n rings: k [
	"a sphere as a lathe: a half circle profile from the south pole to the north pole, so both poles are
	single vertices and every ring shares its neighbours' normals. A convex solid: the baked AO has to
	come out 1.0 everywhere on it, which is what makes it the control in the AO stills."
	^ self lathe: ((0 to: k) collect: [:i | | t |
		t := (i / k * Float pi) - (Float pi / 2).
		{ (t cos * r) asFloat. (t sin * r) asFloat } ]) sides: n
]

{ #category : 'building' }
MK3DMesh class >> torusR: big r: small sides: n rings: k [
	"a torus: a circle of radius small revolved at radius big, closed in both directions. Its hole is a
	real crease - the inner half of the tube sees the rest of the ring across the gap - so it is the
	shape the baked AO is supposed to darken."
	| verts faces |
	verts := OrderedCollection new.
	faces := OrderedCollection new.
	0 to: k - 1 do: [:i | | u |
		u := i / k * 2 * Float pi.
		0 to: n - 1 do: [:j | | v |
			v := j / n * 2 * Float pi.
			verts add: (MKVec3 x: ((big + (small * v cos)) * u cos) y: (small * v sin) z: ((big + (small * v cos)) * u sin)) ] ].
	0 to: k - 1 do: [:i | | i2 |
		i2 := (i + 1) \\ k.
		0 to: n - 1 do: [:j | | j2 |
			j2 := (j + 1) \\ n.
			faces add: { (i * n) + j + 1. (i * n) + j2 + 1. (i2 * n) + j2 + 1. (i2 * n) + j + 1 } ] ].
	^ self vertices: verts asArray faces: faces asArray
]

{ #category : 'building' }
MK3DMesh class >> knurledRingR: r height: h teeth: n depth: d [
	"a grip ring: the radius alternates between r and r + d around the circumference, which reads as
	knurling once it is lit"
	| verts faces m hb ht c0 c1 |
	m := n * 2.
	hb := h negated / 2.0. ht := h / 2.0.
	verts := OrderedCollection new.
	faces := OrderedCollection new.
	{ hb. ht } do: [:z | 1 to: m do: [:j | | a rr |
		a := (j - 1) / m * 2 * Float pi.
		rr := j odd ifTrue: [ r + d ] ifFalse: [ r ].
		verts add: (MKVec3 x: (a cos * rr) y: (a sin * rr) z: z) ] ].
	1 to: m do: [:j | | j2 | j2 := (j \\ m) + 1.
		faces add: { j2. j. m + j. m + j2 } ].
	verts add: (MKVec3 x: 0 y: 0 z: hb). c0 := verts size.
	verts add: (MKVec3 x: 0 y: 0 z: ht). c1 := verts size.
	1 to: m do: [:j | | j2 | j2 := (j \\ m) + 1.
		faces add: { c0. j. j2 }.
		faces add: { c1. m + j2. m + j } ].
	^ self vertices: verts asArray faces: faces asArray
]

{ #category : 'building' }
MK3DMesh class >> roundedBoxW: w h: h d: d radius: r segments: k [
	"a box with rounded vertical edges and flat ends: a rounded rectangle extruded along z. The cap
	rings are separate vertices from the side rings, so the caps stay flat instead of picking up the
	side normals and shading like a pillow."
	| verts faces outline hw hh rr cx cy n zt zb |
	hw := w / 2.0. hh := h / 2.0. rr := (r min: (hw min: hh)) max: 0.0.
	zt := d / 2.0. zb := d / -2.0.
	outline := OrderedCollection new.
	{ { hw - rr. hh - rr. 0. }. { (hw - rr) negated. hh - rr. 1. }.
	  { (hw - rr) negated. (hh - rr) negated. 2. }. { hw - rr. (hh - rr) negated. 3. } } do: [:q |
		cx := q at: 1. cy := q at: 2.
		0 to: k do: [:i | | a |
			a := ((q at: 3) * 0.5 * Float pi) + (i / k * 0.5 * Float pi).
			outline add: ((cx + (a cos * rr)) @ (cy + (a sin * rr))) ] ].
	n := outline size.
	verts := OrderedCollection new.
	faces := OrderedCollection new.
	outline do: [:pt | verts add: (MKVec3 x: (pt x) y: (pt y) z: zt) ].
	outline do: [:pt | verts add: (MKVec3 x: (pt x) y: (pt y) z: zb) ].
	outline do: [:pt | verts add: (MKVec3 x: (pt x) y: (pt y) z: zt) ].
	outline do: [:pt | verts add: (MKVec3 x: (pt x) y: (pt y) z: zb) ].
	1 to: n do: [:j | | j2 | j2 := (j \\ n) + 1.
		faces add: { j2. j. n + j. n + j2 } ].
	verts add: (MKVec3 x: 0 y: 0 z: zt).
	verts add: (MKVec3 x: 0 y: 0 z: zb).
	1 to: n do: [:j | | j2 | j2 := (j \\ n) + 1.
		faces add: { (4 * n) + 1. (2 * n) + j. (2 * n) + j2 }.
		faces add: { (4 * n) + 2. (3 * n) + j2. (3 * n) + j } ].
	^ self vertices: verts asArray faces: faces asArray
]

{ #category : 'building' }
MK3DMesh class >> sphereCapR: r height: sag sides: n [
	"a spherical cap of radius r and height sag, sitting on the z = 0 plane and bulging towards +z:
	the front element of a lens. Built as a lathe so it shares the vertex normals of everything else."
	| R profile k |
	R := ((r * r) + (sag * sag)) / (2.0 * sag).
	profile := OrderedCollection new.
	k := 10.
	0 to: k do: [:i | | t rr z |
		t := i / k.
		rr := r * (1.0 - t).
		z := ((R * R) - (rr * rr)) sqrt - (R - sag).
		profile add: { rr. z } ].
	^ self lathe: profile asArray sides: n
]
