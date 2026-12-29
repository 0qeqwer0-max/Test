"The headphone the round-27 clips showed: the product itself, built from the engine's own primitives.
 A headband swept along an arc, two lathe cups, two torus cushions, a rounded-box arm and a cylinder
 pivot per side, and a Bezier tube cable running out of the bottom of the frame. Ten parts, 4,990
 vertices, 9,756 triangles.
 This is the model the round-27 clips were rendered from, recovered verbatim; it reproduces
 r27_still_pixel.png byte for byte at the clip's camera (yaw -0.75, distance 534.25, studio shading,
 AO on, band per pixel, native path, 1920x1080).
 The methods are installed with compile: because an example must not add a package to the engine.
 Run with headphone_export.st or headphone_render.st in the same image:
  PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st examples/headphone/headphone_model.st
"
Object subclass: #MKHP
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'MK-HP'.

(Smalltalk at: #MKHP) class compile: 'gridMesh: rings capped: capped
	"rings: an Array of Arrays of MKVec3, all the same size. Faces wind {i,j},{i+1,j},{i+1,j+1},{i,j+1},
	 which points the normal out of the solid when the rings advance along the sweep and the outline
	 runs counter-clockwise."
	| verts faces n idx row lo hi j2 |
	verts := OrderedCollection new.
	n := rings first size.
	idx := Array new: rings size.
	rings doWithIndex: [ :r :i |
		row := Array new: n.
		r doWithIndex: [ :v :j | verts add: v. row at: j put: verts size ].
		idx at: i put: row ].
	faces := OrderedCollection new.
	1 to: rings size - 1 do: [ :i |
		lo := idx at: i. hi := idx at: i + 1.
		1 to: n do: [ :j |
			j2 := (j \\ n) + 1.
			faces add: { (lo at: j). (hi at: j). (hi at: j2). (lo at: j2) } ] ].
	capped ifTrue: [ faces add: (idx first) reversed asArray. faces add: (idx last) copy ].
	^ MK3DMesh vertices: verts asArray faces: faces asArray'.

(Smalltalk at: #MKHP) class compile: 'outlineOf: hw hh: hh n: n k: k
	"a rounded rectangle outline in the (a,b) plane, counter-clockwise, n points; k below 1 squares it off"
	| pts ph ca sa |
	pts := OrderedCollection new.
	1 to: n do: [ :i |
		ph := (i - 1) / n * 2 * Float pi.
		ca := ph cos. sa := ph sin.
		pts add: { (hw * ((ca abs raisedTo: k) * ca sign)). (hh * ((sa abs raisedTo: k) * sa sign)) } ].
	^ pts asArray'.

(Smalltalk at: #MKHP) class compile: 'torusMesh: R r: r nu: nu nv: nv
	"a torus around z: major radius R, tube radius r; rings advance along u, points along v"
	| rings u v rr |
	rings := (0 to: nu - 1) collect: [ :i |
		u := i / nu * 2 * Float pi.
		(0 to: nv - 1) collect: [ :j |
			v := j / nv * 2 * Float pi.
			rr := R + (r * v cos).
			MKVec3 x: (rr * u cos) y: (rr * u sin) z: (r * v sin) ] ].
	^ self gridMesh: rings capped: false'.

(Smalltalk at: #MKHP) class compile: 'rotMesh: mesh by: rv
	"bake a rotation into the vertices, so the part itself stays unrotated: the depth path only uses
	 the smooth vertex normals when the part rotation is zero"
	^ MK3DMesh vertices: (mesh vertices collect: [ :v | v rotatedBy: rv ]) faces: mesh faces'.

(Smalltalk at: #MKHP) class compile: 'bandMesh: R cy: cy a0: a0 a1: a1 seg: seg hw: hw hh: hh k: k
	"a band swept along an arc in the x-y plane: centre (0,cy,0), radius R, from a0 to a1,
	 cross-section hw (radial) by hh (z), rounded"
	| outline rings th c s a b |
	outline := self outlineOf: hw hh: hh n: 24 k: k.
	rings := (0 to: seg) collect: [ :i |
		th := a0 + ((a1 - a0) * (i / seg)).
		c := th cos. s := th sin.
		outline collect: [ :ab |
			a := ab first. b := ab last.
			MKVec3 x: (c * (R + a)) y: cy + (s * (R + a)) z: b ] ].
	^ self gridMesh: rings capped: true'.

(Smalltalk at: #MKHP) class compile: 'tubeMesh: path r: r sides: sides
	"a round tube swept along a list of {centre. tangent} pairs"
	| rings c tan up n1 n2 ph |
	rings := path collect: [ :ct |
		c := ct first. tan := ct last.
		up := ((tan y) abs > 0.9) ifTrue: [ MKVec3 x: 1 y: 0 z: 0 ] ifFalse: [ MKVec3 x: 0 y: 1 z: 0 ].
		n1 := (tan cross: up) normalized.
		n2 := n1 cross: tan.
		(1 to: sides) collect: [ :j |
			ph := (j - 1) / sides * 2 * Float pi.
			c + ((n1 * (ph cos * r)) + (n2 * (ph sin * r))) ] ].
	^ self gridMesh: rings capped: true'.

(Smalltalk at: #MKHP) class compile: 'bez: p0 via: p1 to: p2 at: t
	"quadratic Bezier, so the cable curves instead of kinking"
	^ (p0 * ((1 - t) * (1 - t))) + (p1 * (2 * (1 - t) * t)) + (p2 * (t * t))'.

(Smalltalk at: #MKHP) class compile: 'addPart: m name: name mesh: mesh pos: pos color: col rough: rough
	| p |
	p := m add: name mesh: mesh at: pos color: col explode: MKVec3 zero.
	p roughness: rough.
	^ p'.

(Smalltalk at: #MKHP) class compile: 'build
	"the product: headband arc, two ear cups, two pads, a slider arm and pivot per side, one cable.
	 Units are millimetres; the cups face along x and the head would sit between them at the origin."
	| m cup pad arm pivot cable start mid end path p q tan |
	m := MK3DModel new.
	self addPart: m name: ''band''
		mesh: (self bandMesh: 118 cy: -45 a0: 0.3839 a1: 2.7577 seg: 72 hw: 13 hh: 8 k: 0.42)
		pos: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.24 g: 0.25 b: 0.28) rough: 0.26.
	cup := MK3DMesh lathe: { { 0. 0 }. { 16. 0.4 }. { 28. 1.6 }. { 38. 5 }. { 44. 11 }. { 46. 19 }. { 45. 26 }. { 41. 30 }. { 31. 32 }. { 0. 32.6 } } sides: 64.
	cup := self rotMesh: cup by: (MKVec3 x: 0 y: Float pi / 2 z: 0).
	self addPart: m name: ''cupR'' mesh: cup pos: (MKVec3 x: 102 y: -45 z: 0) color: (Color r: 0.70 g: 0.72 b: 0.76) rough: 0.20.
	self addPart: m name: ''cupL'' mesh: (self rotMesh: cup by: (MKVec3 x: 0 y: Float pi z: 0))
		pos: (MKVec3 x: -102 y: -45 z: 0) color: (Color r: 0.70 g: 0.72 b: 0.76) rough: 0.20.
	pad := self torusMesh: 34 r: 10 nu: 48 nv: 16.
	pad := self rotMesh: pad by: (MKVec3 x: 0 y: Float pi / 2 z: 0).
	self addPart: m name: ''padR'' mesh: pad pos: (MKVec3 x: 98 y: -45 z: 0) color: (Color r: 0.13 g: 0.13 b: 0.15) rough: 0.85.
	self addPart: m name: ''padL'' mesh: (self rotMesh: pad by: (MKVec3 x: 0 y: Float pi z: 0))
		pos: (MKVec3 x: -98 y: -45 z: 0) color: (Color r: 0.13 g: 0.13 b: 0.15) rough: 0.85.
	arm := MK3DMesh roundedBoxW: 14 h: 56 d: 24 radius: 5 segments: 3.
	self addPart: m name: ''armR'' mesh: arm pos: (MKVec3 x: 126 y: -19 z: 0) color: (Color r: 0.55 g: 0.56 b: 0.60) rough: 0.35.
	self addPart: m name: ''armL'' mesh: arm pos: (MKVec3 x: -126 y: -19 z: 0) color: (Color r: 0.55 g: 0.56 b: 0.60) rough: 0.35.
	pivot := self rotMesh: (MK3DMesh cylinderR: 8 from: -8 to: 8 sides: 32) by: (MKVec3 x: 0 y: Float pi / 2 z: 0).
	self addPart: m name: ''pivotR'' mesh: pivot pos: (MKVec3 x: 140 y: -45 z: 0) color: (Color r: 0.42 g: 0.43 b: 0.46) rough: 0.4.
	self addPart: m name: ''pivotL'' mesh: pivot pos: (MKVec3 x: -140 y: -45 z: 0) color: (Color r: 0.42 g: 0.43 b: 0.46) rough: 0.4.
	start := MKVec3 x: -102 y: -91 z: -8.
	mid := MKVec3 x: -158 y: -175 z: 12.
	end := MKVec3 x: -104 y: -275 z: 50.
	path := (0 to: 40) collect: [ :i |
		| tt |
		tt := i / 40.
		p := self bez: start via: mid to: end at: tt.
		q := self bez: start via: mid to: end at: (tt + 0.02).
		tan := (q - p) normalized.
		{ p. tan } ].
	cable := self tubeMesh: path r: 2.6 sides: 10.
	self addPart: m name: ''cable'' mesh: cable pos: (MKVec3 x: 0 y: 0 z: 0) color: (Color r: 0.18 g: 0.18 b: 0.20) rough: 0.7.
	^ m'.

(Smalltalk at: #MKHP) class compile: 'fitDistanceFor: m yawFrom: a to: b steps: n width: w height: h fill: fill
	"the orbit distance at which the product fills fill of the frame at every yaw between a and b, so the
	 object never clips and never breathes while it turns. The cable is left out on purpose: it runs off
	 the bottom of the frame. Measured by projecting the real vertices and solving for the distance, not
	 by a bounding sphere, which the cable would inflate."
	| limX limY d delta |
	limX := fill * w / 2.0. limY := fill * h / 2.0.
	d := 1000.0.
	4 timesRepeat: [
		delta := -1.0e9.
		0 to: n do: [ :k | | yw cam |
			yw := a + ((b - a) * (k / n)).
			cam := self cameraAt: yw distance: d.
			cam prepareFor: w height: h.
			m parts do: [ :p | (p name = ''cable'') ifFalse: [
				(p worldVertices: 0) do: [ :v | | pt rz nv |
					pt := cam project: v.
					pt ifNotNil: [
						rz := cam lastDepth.
						nv := (((pt x) - (w / 2.0)) abs * rz / limX) max: (((pt y) - (h / 2.0)) abs * rz / limY).
						delta := delta max: (nv - rz) ] ] ] ] ].
		d := d + delta ].
	^ d'.

(Smalltalk at: #MKHP) class compile: 'target
	^ MKVec3 x: 0 y: -30 z: 0'.

(Smalltalk at: #MKHP) class compile: 'cameraAt: yaw distance: dist
	^ MK3DCamera target: self target yaw: yaw pitch: 0.12 distance: dist fov: 38'.

(Smalltalk at: #MKHP) class compile: 'paintBackground: nc width: w height: h
	"the same gradient in both panels, so the only difference on screen is the shading"
	| n top bot f |
	n := 48.
	top := Color r: 0.115 g: 0.125 b: 0.155.
	bot := Color r: 0.015 g: 0.017 b: 0.028.
	nc draw: [ :c |
		1 to: n do: [ :i |
			f := (i - 1) / (n - 1).
			nc rect: (0 @ ((i - 1) * (h / n)) corner: w @ ((i * (h / n)) + 2))
				color: (Color r: (top red + ((bot red - top red) * f))
					g: (top green + ((bot green - top green) * f))
					b: (top blue + ((bot blue - top blue) * f))) on: c ] ]'.

(Smalltalk at: #MKHP) class compile: 'labelFor: mode
	^ mode = #classic ifTrue: [ ''classic'' ] ifFalse: [ mode = #studioAO ifTrue: [ ''studio + ao'' ] ifFalse: [ ''studio'' ] ]'.

(Smalltalk at: #MKHP) class compile: 'label: aString at: x on: nc
	nc draw: [ :c | nc text: aString at: x @ 28 size: 26 color: (Color r: 0.78 g: 0.80 b: 0.86) on: c ]'.
