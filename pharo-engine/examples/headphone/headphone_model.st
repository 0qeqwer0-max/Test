"The headphone the round-27 clips showed, rebuilt from the engine's own primitives: a headband
swept along an arc, two lathe cups, two torus cushions, a rounded-box arm and a cylinder pivot per
side, and a Bezier tube cable. Ten parts, 4,782 vertices, 9,352 triangles.
The methods are installed with compile: because an example must not add a package to the engine.
Run with headphone_export.st in the same image:
  PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st examples/headphone/headphone_model.st
"
| cls m |

cls := Object subclass: #MKHP instanceVariableNames: '' classVariableNames: '' package: 'MK-HP'.

cls class compile: 'build
	| m |
	m := MK3DModel new.
	self addBand: m.
	self addCups: m.
	self addCushions: m.
	self addArms: m.
	self addPivots: m.
	self addCable: m.
	^ m'.

cls class compile: 'rotated: mesh by: r
	"turn a mesh at build time. A part with a non-zero rotation renders through the flat path: one normal
	per face and the mean AO of its corners, and the native rasteriser refuses it (canRender: rejects a
	rotated part). Baking the turn into the vertices keeps the smooth vertex normals and the per-vertex
	AO that this export needs, and keeps the part inside the path these numbers were measured on"
	^ MK3DMesh vertices: (mesh vertices collect: [:v | v rotatedBy: r ]) faces: (mesh faces collect: [:f | f copy ])'.

cls class compile: 'orient: mesh
	"reverse every face when the mesh is wound inside out: signed volume of the closed surface"
	| vs fs sum |
	vs := mesh vertices. fs := mesh faces. sum := 0.0.
	fs do: [:f | 2 to: f size - 1 do: [:i | | a b c |
		a := vs at: (f at: 1). b := vs at: (f at: i). c := vs at: (f at: i + 1).
		sum := sum + (a dot: (b cross: c)) ] ].
	sum < 0 ifTrue: [ fs do: [:f | f reverse ] ].
	^ mesh'.

cls class compile: 'addBand: m
	| R t w steps sec verts faces c0 c1 p th |
	R := 87.0. t := 13.0. w := 32.0. steps := 64. sec := 16.
	verts := OrderedCollection new. faces := OrderedCollection new.
	1 to: steps do: [:i |
		th := 0.45 + (((i - 1) / (steps - 1)) * (Float pi - 0.90)).
		1 to: sec do: [:j | | a cu su u v |
			a := (j - 1) / sec * 2 * Float pi.
			cu := a cos. su := a sin.
			u := (cu sign * (cu abs raisedTo: 0.4)) * (t / 2).
			v := (su sign * (su abs raisedTo: 0.4)) * (w / 2).
			verts add: (MKVec3 x: ((R + u) * th cos) y: ((R + u) * th sin) z: v) ] ].
	1 to: steps - 1 do: [:i | 1 to: sec do: [:j | | j2 a b c d |
		j2 := (j \\ sec) + 1.
		a := ((i - 1) * sec) + j.
		b := ((i - 1) * sec) + j2.
		c := (i * sec) + j2.
		d := (i * sec) + j.
		faces add: { a. d. c. b } ] ].
	c0 := verts size + 1.
	verts add: (MKVec3 x: (R * 0.45 cos) y: (R * 0.45 sin) z: 0.0).
	1 to: sec do: [:j | | j2 | j2 := (j \\ sec) + 1. faces add: { c0. j. j2 } ].
	c1 := verts size + 1.
	verts add: (MKVec3 x: (R * (Float pi - 0.45) cos) y: (R * (Float pi - 0.45) sin) z: 0.0).
	1 to: sec do: [:j | | j2 | j2 := (j \\ sec) + 1. faces add: { c1. ((steps - 1) * sec) + j2. ((steps - 1) * sec) + j } ].
	p := m add: #headband mesh: (self orient: (MK3DMesh vertices: verts asArray faces: faces asArray))
		at: (MKVec3 x: 0.0 y: 0.0 z: 0.0) color: (Color r: 0.155 g: 0.160 b: 0.170) explode: MKVec3 zero.
	p roughness: 0.50'.

cls class compile: 'addCups: m
	| prof base |
	prof := { {0.0. 0.0}. {21.0. 0.0}. {35.0. 0.6}. {43.0. 1.9}. {48.0. 5.3}. {49.6. 11.0}.
		{48.7. 16.7}. {44.8. 21.3}. {36.8. 24.5}. {24.0. 26.4}. {0.0. 27.1} }.
	base := MK3DMesh lathe: prof sides: 96.
	#(-1 1) do: [:s | | p |
		p := m add: (s < 0 ifTrue: [ #cupL ] ifFalse: [ #cupR ])
			mesh: (self rotated: base by: (MKVec3 x: 0.0 y: (s * Float pi / 2) z: 0.0))
			at: (MKVec3 x: (s * 104.0) y: -42.0 z: 0.0)
			color: (Color r: 0.700 g: 0.710 b: 0.730) explode: MKVec3 zero.
		p roughness: 0.30 ]'.

cls class compile: 'addCushions: m
	| base |
	base := MK3DMesh torusR: 38.0 r: 12.5 sides: 40 rings: 16.
	#(-1 1) do: [:s | | p |
		p := m add: (s < 0 ifTrue: [ #cushionL ] ifFalse: [ #cushionR ])
			mesh: (self rotated: base by: (MKVec3 x: 0.0 y: 0.0 z: (Float pi / 2)))
			at: (MKVec3 x: (s * 98.0) y: -42.0 z: 0.0)
			color: (Color r: 0.055 g: 0.055 b: 0.060) explode: MKVec3 zero.
		p roughness: 0.55 ]'.

cls class compile: 'addArms: m
	| base |
	base := MK3DMesh roundedBoxW: 19.0 h: 30.0 d: 14.0 radius: 6.0 segments: 4.
	#(-1 1) do: [:s | | p |
		p := m add: (s < 0 ifTrue: [ #armL ] ifFalse: [ #armR ])
			mesh: (self rotated: base by: (MKVec3 x: 0.0 y: 0.0 z: (s * -0.10)))
			at: (MKVec3 x: (s * 96.0) y: 10.0 z: 0.0)
			color: (Color r: 0.620 g: 0.630 b: 0.650) explode: MKVec3 zero.
		p roughness: 0.35 ]'.

cls class compile: 'addPivots: m
	| base |
	base := MK3DMesh cylinderR: 9.0 from: -8.0 to: 8.0 sides: 24.
	#(-1 1) do: [:s | | p |
		p := m add: (s < 0 ifTrue: [ #pivotL ] ifFalse: [ #pivotR ])
			mesh: (self rotated: base by: (MKVec3 x: 0.0 y: (Float pi / 2) z: 0.0))
			at: (MKVec3 x: (s * 96.0) y: -12.0 z: 0.0)
			color: (Color r: 0.720 g: 0.730 b: 0.750) explode: MKVec3 zero.
		p roughness: 0.30 ]'.

cls class compile: 'addCable: m
	| p0 p1 p2 steps sec r verts faces p |
	p0 := MKVec3 x: -104.0 y: -86.0 z: 6.0.
	p1 := MKVec3 x: -122.0 y: -156.0 z: 44.0.
	p2 := MKVec3 x: -88.0 y: -248.0 z: 92.0.
	steps := 40. sec := 12. r := 3.6.
	verts := OrderedCollection new. faces := OrderedCollection new.
	1 to: steps do: [:i | | t u w pt tg nrm bin a |
		t := (i - 1) / (steps - 1).
		u := 1.0 - t.
		pt := (p0 * (u * u)) + (p1 * (2.0 * u * t)) + (p2 * (t * t)).
		tg := ((p1 - p0) * (2.0 * u)) + ((p2 - p1) * (2.0 * t)).
		tg := tg normalized.
		nrm := tg cross: (MKVec3 x: 0.0 y: 0.0 z: 1.0).
		nrm length < 0.001 ifTrue: [ nrm := MKVec3 x: 1.0 y: 0.0 z: 0.0 ].
		nrm := nrm normalized.
		bin := tg cross: nrm.
		1 to: sec do: [:j |
			a := (j - 1) / sec * 2 * Float pi.
			verts add: (pt + (nrm * (a cos * r)) + (bin * (a sin * r))) ] ].
	1 to: steps - 1 do: [:i | 1 to: sec do: [:j | | j2 aa bb cc dd |
		j2 := (j \\ sec) + 1.
		aa := ((i - 1) * sec) + j.
		bb := ((i - 1) * sec) + j2.
		cc := (i * sec) + j2.
		dd := (i * sec) + j.
		faces add: { aa. dd. cc. bb } ] ].
	p := m add: #cable mesh: (self orient: (MK3DMesh vertices: verts asArray faces: faces asArray))
		at: (MKVec3 x: 0.0 y: 0.0 z: 0.0) color: (Color r: 0.110 g: 0.110 b: 0.120) explode: MKVec3 zero.
	p roughness: 0.60'.
"---- what was built ----"
m := cls build.
Stdio stdout
	nextPutAll: 'PARTS ', m parts size printString,
		' VERTS ', m vertexCount printString,
		' TRIS ', (m parts inject: 0 into: [:a :p | a + p mesh triangleCount ]) printString;
	lf; flush.
