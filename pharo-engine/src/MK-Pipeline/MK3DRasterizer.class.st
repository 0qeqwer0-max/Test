"
A per-pixel rasteriser: the same parts, camera and shading as MK3DRenderer, but every triangle is
filled into a 32-bit ARGB buffer with a depth buffer, so faces interpenetrate correctly instead of
being ordered by a painter's sort. Shading is Gouraud: the light is evaluated at each vertex with the
mesh's smooth (area weighted) vertex normals and the colour is interpolated across the triangle, so a
curved surface shades smoothly instead of in flat facets. With samples: 2 the buffer is drawn at
twice the size and filtered down, which anti-aliases the polygon edges. The result is blitted onto
the Athens canvas in one image draw, transparent where nothing was drawn.
"
Class {
	#name : 'MK3DRasterizer',
	#superclass : 'Object',
	#instVars : [ 'renderer', 'width', 'height', 'samples', 'w', 'h', 'bits', 'depth', 'paints', 'drawn', 'triangles', 'curTex', 'curLod', 'tBits', 'tMr', 'tBits2', 'tW2', 'tH2', 'lodFrac', 'qTri', 'qPhong', 'qEnv', 'lc', 'vX', 'vY', 'vZ', 'hX', 'hY', 'hZ', 'triCtr', 'pK', 'pS', 'pE', 'tW', 'tH', 'sR', 'sG', 'sB', 'sMetal', 'sRough', 'q00', 'q10', 'q01', 'q11', 'w00', 'w10', 'w01', 'w11', 'gU', 'gV', 'gAmp', 'gFu', 'gFv', 'tu0', 'tu1', 'tu2', 'tv0', 'tv1', 'tv2' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DRasterizer class >> renderer: r width: w height: h samples: n [
	^ self new setRenderer: r width: w height: h samples: n
]

{ #category : 'initialization' }
MK3DRasterizer >> setRenderer: r width: aWidth height: aHeight samples: n [
	renderer := r.
	width := aWidth. height := aHeight. samples := n max: 1.
	w := width * samples. h := height * samples.
	paints := Dictionary new.
	drawn := 0. triangles := 0
]

{ #category : 'accessing' }
MK3DRasterizer >> quality: aDictionary [
	"per-pixel options for textured parts: trilinear (blend two mip levels), phong (interpolated normals
	lit per pixel), env (procedural studio reflection for metal instead of the constant term)"
	qTri := aDictionary at: 'trilinear' ifAbsent: [ false ].
	qPhong := aDictionary at: 'phong' ifAbsent: [ false ].
	qEnv := aDictionary at: 'env' ifAbsent: [ false ].
	qEnv == true ifTrue: [ qPhong := true ]
]

{ #category : 'accessing' }
MK3DRasterizer >> width [ ^ width ]

{ #category : 'accessing' }
MK3DRasterizer >> height [ ^ height ]

{ #category : 'accessing' }
MK3DRasterizer >> samples [ ^ samples ]

{ #category : 'accessing' }
MK3DRasterizer >> drawn [ ^ drawn ]

{ #category : 'accessing' }
MK3DRasterizer >> triangles [ ^ triangles ]

{ #category : 'rendering' }
MK3DRasterizer >> render: parts explode: amount on: c [
	"draws the parts into the depth buffer and blits the result on the canvas"
	| cam |
	cam := renderer camera.
	cam prepareFor: w height: h.
	lc := renderer lightingConstants.
	bits isNil ifTrue: [ bits := WordArray new: w * h. depth := Float64Array new: w * h ].
	bits atAllPut: 0.
	depth atAllPut: 0.0.
	drawn := 0. triangles := 0.
	parts do: [:p | self raster: p explode: amount ].
	self blitOn: c.
	"callouts project with this camera after the blit: put it back on the logical size, or every
	label lands at samples times its coordinates when aa is on"
	cam prepareFor: width height: height.
	^ drawn
]

{ #category : 'rendering' }
MK3DRasterizer >> raster: part explode: amount [
	| verts pts dep alpha nrm vwords |
	alpha := part alpha.
	alpha <= 0.02 ifTrue: [ ^ self ].
	gAmp := 0.0.
	part grain ifNotNil: [:g | gAmp := g first. gFu := g second. gFv := g third ].
	tu0 := tu1 := tu2 := tv0 := tv1 := tv2 := 0.0.
	verts := part worldVertices: amount.
	pts := Array new: verts size.
	dep := Array new: verts size.
	1 to: verts size do: [:i | | v |
		v := verts at: i.
		pts at: i put: (renderer camera project: v).
		dep at: i put: 1.0 / (renderer camera lastDepth max: 1.0e-6) ].
	nrm := part rotation isZero ifTrue: [ part mesh normals ] ifFalse: [ nil ].
	curTex := (nrm notNil and: [ part mesh texture notNil and: [ part mesh uvs notNil ] ]) ifTrue: [ part mesh texture ] ifFalse: [ nil ].
	nrm isNil ifFalse: [ vwords := self vertexWords: part normals: nrm verts: verts ].
	part mesh faces do: [:f | | sp dp n ctr |
		sp := Array new: f size.
		dp := Array new: f size.
		1 to: f size do: [:k | sp at: k put: (pts at: (f at: k)). dp at: k put: (dep at: (f at: k)) ].
		((sp anySatisfy: [:q | q isNil ]) or: [ alpha < 1 ]) ifFalse: [
			curTex notNil ifTrue: [ self texUV: f mesh: part mesh ] ifFalse: [ gAmp > 0 ifTrue: [ self uvFor: f mesh: part mesh ] ].
			n := renderer normalOf: f verts: verts.
			ctr := renderer centerOf: f verts: verts.
			triCtr := ctr.
			(renderer camera seesNormal: n at: ctr) ifTrue: [
				nrm isNil
					ifTrue: [ self
						fan: sp
						depth: dp
						words: (Array with: (self wordFor: (renderer shade: part normal: n center: ctr ao: (renderer aoOf: part face: f)) alpha: alpha)) ]
					ifFalse: [ self fanWords: sp depth: dp face: f words: vwords ] ] ] ]
]

{ #category : 'rendering' }
MK3DRasterizer >> uvFor: f mesh: mesh [
	"grain coordinates per face vertex: the local position projected along the dominant axis of the face
	normal, so one planar mapping serves a whole flat face and the grain keeps its place as the camera moves"
	| vs a b c nx ny nz mode |
	vs := mesh vertices.
	a := vs at: (f at: 1). b := vs at: (f at: 2). c := vs at: (f at: 3).
	nx := (((b y - a y) * (c z - a z)) - ((b z - a z) * (c y - a y))) abs.
	ny := (((b z - a z) * (c x - a x)) - ((b x - a x) * (c z - a z))) abs.
	nz := (((b x - a x) * (c y - a y)) - ((b y - a y) * (c x - a x))) abs.
	mode := (nz >= nx and: [ nz >= ny ]) ifTrue: [ 1 ] ifFalse: [ nx >= ny ifTrue: [ 2 ] ifFalse: [ 3 ] ].
	gU := Array new: f size. gV := Array new: f size.
	1 to: f size do: [:k | | p |
		p := vs at: (f at: k).
		mode = 1 ifTrue: [ gU at: k put: p x. gV at: k put: p y ].
		mode = 2 ifTrue: [ gU at: k put: p y. gV at: k put: p z ].
		mode = 3 ifTrue: [ gU at: k put: p x. gV at: k put: p z ] ]
]

{ #category : 'rendering' }
MK3DRasterizer >> texUV: f mesh: mesh [
	"the texture coordinates of the face corners"
	| uvs |
	uvs := mesh uvs.
	gU := Array new: f size. gV := Array new: f size.
	1 to: f size do: [:k | | t | t := uvs at: (f at: k). gU at: k put: t first. gV at: k put: t last ]
]

{ #category : 'rendering' }
MK3DRasterizer >> texTriangle: i sp: sp depth: dp [
	"u/z and v/z are what interpolates linearly on screen, so the corners carry u*(1/z) and v*(1/z) and the
	pixel loop divides by the interpolated 1/z: perspective-correct. The mip level for the triangle comes
	from the ratio of its texel area to its screen area."
	| a b c uvArea scr ratio lod |
	a := 1. b := i. c := i + 1.
	tu0 := (gU at: a) * (dp at: a). tu1 := (gU at: b) * (dp at: b). tu2 := (gU at: c) * (dp at: c).
	tv0 := (gV at: a) * (dp at: a). tv1 := (gV at: b) * (dp at: b). tv2 := (gV at: c) * (dp at: c).
	uvArea := ((((gU at: b) - (gU at: a)) * ((gV at: c) - (gV at: a))) - (((gU at: c) - (gU at: a)) * ((gV at: b) - (gV at: a)))) abs.
	scr := (((((sp at: b) x) - ((sp at: a) x)) * (((sp at: c) y) - ((sp at: a) y))) - ((((sp at: c) x) - ((sp at: a) x)) * (((sp at: b) y) - ((sp at: a) y)))) abs.
	qPhong == true ifTrue: [ self setViewVectors ].
	ratio := uvArea * (curTex widthAt: 0) * (curTex heightAt: 0) / (scr max: 0.01).
	lod := ratio <= 1.0 ifTrue: [ 0.0 ] ifFalse: [ ratio ln / 1.3862943611 ].
	lod := (lod max: 0.0) min: (curTex levelCount - 1) asFloat.
	qTri == true
		ifTrue: [ curLod := lod floor. lodFrac := lod - curLod ]
		ifFalse: [ curLod := lod rounded. lodFrac := 0.0 ]
]

{ #category : 'rendering' }
MK3DRasterizer >> setViewVectors [
	"unit vector to the eye from the face centre and the half vector with the light, constant per face"
	| e dx dy dz l hx hy hz |
	e := renderer eyePosition.
	dx := triCtr x - e x. dy := triCtr y - e y. dz := triCtr z - e z.
	l := ((dx * dx) + (dy * dy) + (dz * dz)) sqrt max: 1.0e-9.
	vX := dx / l. vY := dy / l. vZ := dz / l.
	hx := (lc at: 1) + vX. hy := (lc at: 2) + vY. hz := (lc at: 3) + vZ.
	l := ((hx * hx) + (hy * hy) + (hz * hz)) sqrt max: 1.0e-9.
	hX := hx / l. hY := hy / l. hZ := hz / l
]

{ #category : 'rendering' }
MK3DRasterizer >> vertexWords: part normals: nrm verts: verts [
	"one lit colour per vertex, once per part per frame (not once per face corner); a mesh with baked
	vertex colours lights those instead of the part colour"
	| out cols pc ao |
	out := Array new: verts size.
	cols := part mesh colors.
	pc := part color.
	ao := renderer aoArrayFor: part.
	curTex notNil ifTrue: [
		qPhong == true
			ifTrue: [ 1 to: verts size do: [:i | | n |
				n := nrm at: i.
				out at: i put: (4278190080 + (((n x * 127.5 + 127.5) rounded min: 255 max: 0) bitShift: 16) + (((n y * 127.5 + 127.5) rounded min: 255 max: 0) bitShift: 8) + ((n z * 127.5 + 127.5) rounded min: 255 max: 0)) ] ]
			ifFalse: [ 1 to: verts size do: [:i | out at: i put: (renderer lightWord: (nrm at: i) center: (verts at: i) ao: (ao ifNil: [ 1.0 ] ifNotNil: [ :x | x at: i ])) ] ].
		^ out ].
	1 to: verts size do: [:i | | c a |
		c := cols ifNil: [ nil ] ifNotNil: [:cc | cc at: i ].
		a := ao ifNil: [ 1.0 ] ifNotNil: [ :x | x at: i ].
		out at: i put: (c isNil
			ifTrue: [ renderer shadeWord: part normal: (nrm at: i) center: (verts at: i) ao: a r: pc red g: pc green b: pc blue ]
			ifFalse: [ renderer shadeWord: part normal: (nrm at: i) center: (verts at: i) ao: a r: c first g: c second b: c third ]) ].
	^ out
]

{ #category : 'rendering' }
MK3DRasterizer >> fanWords: sp depth: dp face: f words: vwords [
	| words |
	words := Array new: f size.
	1 to: f size do: [:k | words at: k put: (vwords at: (f at: k)) ].
	self fan: sp depth: dp words: words
]

{ #category : 'rendering' }
MK3DRasterizer >> fanSmooth: sp depth: dp face: f part: part normals: nrm verts: verts [
	"one shade per vertex with the smooth normal, then Gouraud across each triangle"
	| words |
	words := Array new: f size.
	1 to: f size do: [:k |
		words at: k put: (renderer shadeWord: part normal: (nrm at: (f at: k)) center: (verts at: (f at: k)) ao: (renderer aoOf: part at: (f at: k))) ].
	self fan: sp depth: dp words: words
]

{ #category : 'rendering' }
MK3DRasterizer >> fan: sp depth: dp words: words [
	| n |
	n := words size.
	2 to: n - 1 do: [:i |
		curTex notNil
			ifTrue: [ self texTriangle: i sp: sp depth: dp ]
			ifFalse: [ gAmp > 0 ifTrue: [
				tu0 := gU at: 1. tu1 := gU at: i. tu2 := gU at: i + 1.
				tv0 := gV at: 1. tv1 := gV at: i. tv2 := gV at: i + 1 ] ].
		self
			triangleA: (sp at: 1) b: (sp at: i) c: (sp at: i + 1)
			za: (dp at: 1) zb: (dp at: i) zc: (dp at: i + 1)
			ca: (words at: 1) cb: (words at: i) cc: (words at: i + 1) ]
]

{ #category : 'rendering' }
MK3DRasterizer >> wordFor: aColor alpha: a [
	| r g b |
	r := ((aColor red * a * 255) rounded min: 255) max: 0.
	g := ((aColor green * a * 255) rounded min: 255) max: 0.
	b := ((aColor blue * a * 255) rounded min: 255) max: 0.
	^ (((a * 255) rounded) bitShift: 24) bitOr: ((r bitShift: 16) bitOr: ((g bitShift: 8) bitOr: b))
]

{ #category : 'rasterising' }
MK3DRasterizer >> triangleA: pa b: pb c: pc za: za zb: zb zc: zc ca: wa cb: wb cc: wc [
	| x0 y0 x1 y1 x2 y2 area minX maxX minY maxY |
	x0 := pa x. y0 := pa y. x1 := pb x. y1 := pb y. x2 := pc x. y2 := pc y.
	area := ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0)).
	area abs < 1.0e-9 ifTrue: [ ^ self ].
	area < 0 ifTrue: [ | t | t := tu1. tu1 := tu2. tu2 := t. t := tv1. tv1 := tv2. tv2 := t. ^ self triangleA: pa b: pc c: pb za: za zb: zc zc: zb ca: wa cb: wc cc: wb ].
	triangles := triangles + 1.
	minX := ((x0 min: (x1 min: x2)) floor max: 0).
	maxX := ((x0 max: (x1 max: x2)) ceiling min: w - 1).
	minY := ((y0 min: (y1 min: y2)) floor max: 0).
	maxY := ((y0 max: (y1 max: y2)) ceiling min: h - 1).
	(minX > maxX or: [ minY > maxY ]) ifTrue: [ ^ self ].
	curTex notNil ifTrue: [ ^ self
		fillRowsTex: minY to: maxY cols: minX to: maxX
		a: pa b: pb c: pc
		za: za zb: zb zc: zc
		ca: wa cb: wb cc: wc
		area: area ].
	self
		fillRows: minY to: maxY cols: minX to: maxX
		a: pa b: pb c: pc
		za: za zb: zb zc: zc
		ca: wa cb: wb cc: wc
		area: area
]

{ #category : 'rasterising' }
MK3DRasterizer >> fillRows: y0 to: y1 cols: x0 to: x1 a: pa b: pb c: pc za: za zb: zb zc: zc ca: wa cb: wb cc: wc area: area [
	"scanline fill with incremental edge functions: the edge values, the interpolated 1/z and the
	three colour channels all move by a constant step per pixel, so the inner loop is adds only"
	| inv x y py px e0 e1 e2 d0 d1 d2 zinv dzinv rNow gNow bNow dr dg db rF gF bF rr gg bb idx dbuf bbuf uNow vNow du dv amp fu fv nz mod |
	amp := gAmp. fu := gFu. fv := gFv.
	inv := 1.0 / area.
	d0 := (pb y) - (pc y).
	d1 := (pc y) - (pa y).
	d2 := (pa y) - (pb y).
	dbuf := depth.
	bbuf := bits.
	y := y0.
	[ y <= y1 ] whileTrue: [
		py := y + 0.5.
		px := x0 + 0.5.
		e0 := (((pc x) - (pb x)) * (py - (pb y))) - (((pc y) - (pb y)) * (px - (pb x))).
		e1 := (((pa x) - (pc x)) * (py - (pc y))) - (((pa y) - (pc y)) * (px - (pc x))).
		e2 := (((pb x) - (pa x)) * (py - (pa y))) - (((pb y) - (pa y)) * (px - (pa x))).
		zinv := ((e0 * za) + (e1 * zb) + (e2 * zc)) * inv.
		dzinv := ((d0 * za) + (d1 * zb) + (d2 * zc)) * inv.
		rNow := ((((wa bitShift: -16) bitAnd: 255) * e0) + (((wb bitShift: -16) bitAnd: 255) * e1) + (((wc bitShift: -16) bitAnd: 255) * e2)) * inv.
		gNow := ((((wa bitShift: -8) bitAnd: 255) * e0) + (((wb bitShift: -8) bitAnd: 255) * e1) + (((wc bitShift: -8) bitAnd: 255) * e2)) * inv.
		bNow := (((wa bitAnd: 255) * e0) + ((wb bitAnd: 255) * e1) + ((wc bitAnd: 255) * e2)) * inv.
		dr := (((((wa bitShift: -16) bitAnd: 255) * d0) + (((wb bitShift: -16) bitAnd: 255) * d1) + (((wc bitShift: -16) bitAnd: 255) * d2)) * inv) * 65536.0.
		dg := (((((wa bitShift: -8) bitAnd: 255) * d0) + (((wb bitShift: -8) bitAnd: 255) * d1) + (((wc bitShift: -8) bitAnd: 255) * d2)) * inv) * 65536.0.
		db := ((((wa bitAnd: 255) * d0) + ((wb bitAnd: 255) * d1) + ((wc bitAnd: 255) * d2)) * inv) * 65536.0.
		amp > 0 ifTrue: [
			uNow := ((tu0 * e0) + (tu1 * e1) + (tu2 * e2)) * inv.
			vNow := ((tv0 * e0) + (tv1 * e1) + (tv2 * e2)) * inv.
			du := ((tu0 * d0) + (tu1 * d1) + (tu2 * d2)) * inv.
			dv := ((tv0 * d0) + (tv1 * d1) + (tv2 * d2)) * inv ].
		rF := rNow * 65536.0. gF := gNow * 65536.0. bF := bNow * 65536.0.
		x := x0.
		[ x <= x1 ] whileTrue: [
			(e0 >= 0 and: [ e1 >= 0 and: [ e2 >= 0 ] ]) ifTrue: [
				idx := (y * w) + x + 1.
				(dbuf at: idx) < zinv ifTrue: [
					dbuf at: idx put: zinv.
					rr := (rF asInteger bitShift: -16) min: 255 max: 0.
					gg := (gF asInteger bitShift: -16) min: 255 max: 0.
					bb := (bF asInteger bitShift: -16) min: 255 max: 0.
					amp > 0 ifTrue: [
						nz := (((((uNow * fu) floor * 73856093) bitXor: (((vNow * fv) floor) * 19349663)) bitAnd: 1023)) / 1023.0.
						mod := 1.0 + (amp * ((nz * 2.0) - 1.0)).
						rr := (rr * mod) rounded min: 255 max: 0.
						gg := (gg * mod) rounded min: 255 max: 0.
						bb := (bb * mod) rounded min: 255 max: 0 ].
					bbuf at: idx put: (4278190080 + (rr bitShift: 16) + (gg bitShift: 8) + bb).
					drawn := drawn + 1 ] ].
			e0 := e0 + d0. e1 := e1 + d1. e2 := e2 + d2.
			zinv := zinv + dzinv.
			rF := rF + dr. gF := gF + dg. bF := bF + db.
			amp > 0 ifTrue: [ uNow := uNow + du. vNow := vNow + dv ].
			x := x + 1 ].
		y := y + 1 ]
]

{ #category : 'rasterising' }
MK3DRasterizer >> fillRowsTex: y0 to: y1 cols: x0 to: x1 a: pa b: pb c: pc za: za zb: zb zc: zc ca: wa cb: wb cc: wc area: area [
	"the textured fill: per pixel perspective-correct (u, v), bilinear lookup in the base colour map at the
	triangle's mip level, then colour = texture * diffuse + specular, where the metallic/roughness map (nearest
	texel) lowers the diffuse part of metal, tints its highlight with the base colour and dims the highlight
	of rough surfaces. The light comes from the vertices (Gouraud), the texture from the pixel."
	| bN db inv x y py px e0 e1 e2 d0 d1 d2 zinv dzinv kN dk sN ds uz duz vz dvz idx dbuf bbuf lvl |
	inv := 1.0 / area.
	d0 := (pb y) - (pc y).
	d1 := (pc y) - (pa y).
	d2 := (pa y) - (pb y).
	dbuf := depth.
	bbuf := bits.
	self setLevels.
	y := y0.
	[ y <= y1 ] whileTrue: [
		py := y + 0.5.
		px := x0 + 0.5.
		e0 := (((pc x) - (pb x)) * (py - (pb y))) - (((pc y) - (pb y)) * (px - (pb x))).
		e1 := (((pa x) - (pc x)) * (py - (pc y))) - (((pa y) - (pc y)) * (px - (pc x))).
		e2 := (((pb x) - (pa x)) * (py - (pa y))) - (((pb y) - (pa y)) * (px - (pa x))).
		zinv := ((e0 * za) + (e1 * zb) + (e2 * zc)) * inv.
		dzinv := ((d0 * za) + (d1 * zb) + (d2 * zc)) * inv.
		kN := ((((wa bitShift: -16) bitAnd: 255) * e0) + (((wb bitShift: -16) bitAnd: 255) * e1) + (((wc bitShift: -16) bitAnd: 255) * e2)) * inv.
		dk := ((((wa bitShift: -16) bitAnd: 255) * d0) + (((wb bitShift: -16) bitAnd: 255) * d1) + (((wc bitShift: -16) bitAnd: 255) * d2)) * inv.
		sN := ((((wa bitShift: -8) bitAnd: 255) * e0) + (((wb bitShift: -8) bitAnd: 255) * e1) + (((wc bitShift: -8) bitAnd: 255) * e2)) * inv.
		ds := ((((wa bitShift: -8) bitAnd: 255) * d0) + (((wb bitShift: -8) bitAnd: 255) * d1) + (((wc bitShift: -8) bitAnd: 255) * d2)) * inv.
		bN := (((wa bitAnd: 255) * e0) + ((wb bitAnd: 255) * e1) + ((wc bitAnd: 255) * e2)) * inv.
		db := (((wa bitAnd: 255) * d0) + ((wb bitAnd: 255) * d1) + ((wc bitAnd: 255) * d2)) * inv.
		uz := ((tu0 * e0) + (tu1 * e1) + (tu2 * e2)) * inv.
		duz := ((tu0 * d0) + (tu1 * d1) + (tu2 * d2)) * inv.
		vz := ((tv0 * e0) + (tv1 * e1) + (tv2 * e2)) * inv.
		dvz := ((tv0 * d0) + (tv1 * d1) + (tv2 * d2)) * inv.
		x := x0.
		[ x <= x1 ] whileTrue: [
			(e0 >= 0 and: [ e1 >= 0 and: [ e2 >= 0 ] ]) ifTrue: [
				idx := (y * w) + x + 1.
				(dbuf at: idx) < zinv ifTrue: [
					dbuf at: idx put: zinv.
					bbuf at: idx put: (self texelWordU: uz / zinv v: vz / zinv light: kN spec: sN blue: bN).
					drawn := drawn + 1 ] ].
			e0 := e0 + d0. e1 := e1 + d1. e2 := e2 + d2.
			zinv := zinv + dzinv.
			kN := kN + dk. sN := sN + ds. bN := bN + db.
			uz := uz + duz. vz := vz + dvz.
			x := x + 1 ].
		y := y + 1 ]
]

{ #category : 'rasterising' }
MK3DRasterizer >> channelShift: s [
	"one colour channel of the four bilinear taps, 0..1"
	^ (((((q00 bitShift: 0 - s) bitAnd: 255) * w00) + (((q10 bitShift: 0 - s) bitAnd: 255) * w10)) + ((((q01 bitShift: 0 - s) bitAnd: 255) * w01) + (((q11 bitShift: 0 - s) bitAnd: 255) * w11))) / 255.0
]

{ #category : 'rasterising' }
MK3DRasterizer >> sampleU: u0 v: v0 [
	"bilinear base colour at (u, v) wrapped to [0, 1), into sR sG sB (0..1); nearest metal / roughness into
	sMetal sRough"
	| u v fx fy ix iy ax ay xa xb ya yb m |
	u := u0 - u0 floor. v := v0 - v0 floor.
	fx := (u * tW) - 0.5. fy := (v * tH) - 0.5.
	ix := fx floor. iy := fy floor.
	ax := fx - ix. ay := fy - iy.
	xa := ix \\ tW. xb := (ix + 1) \\ tW.
	ya := (iy \\ tH) * tW. yb := ((iy + 1) \\ tH) * tW.
	w00 := (1.0 - ax) * (1.0 - ay). w10 := ax * (1.0 - ay). w01 := (1.0 - ax) * ay. w11 := ax * ay.
	q00 := tBits at: ya + xa + 1. q10 := tBits at: ya + xb + 1.
	q01 := tBits at: yb + xa + 1. q11 := tBits at: yb + xb + 1.
	sR := self channelShift: 16.
	sG := self channelShift: 8.
	sB := self channelShift: 0.
	sMetal := 0.0. sRough := 0.6.
	tMr isNil ifFalse: [
		m := tMr at: (((iy + (ay > 0.5 ifTrue: [ 1 ] ifFalse: [ 0 ])) \\ tH) * tW) + ((ix + (ax > 0.5 ifTrue: [ 1 ] ifFalse: [ 0 ])) \\ tW) + 1.
		sRough := ((m bitShift: -8) bitAnd: 255) / 255.0.
		sMetal := (m bitAnd: 255) / 255.0 ]
]

{ #category : 'rasterising' }
MK3DRasterizer >> setLevels [
	"the mip level (and, for trilinear, the next one) used by the current triangle"
	tW := curTex widthAt: curLod. tH := curTex heightAt: curLod.
	tBits := curTex bitsAt: curLod. tMr := curTex mrBitsAt: curLod.
	(qTri == true and: [ lodFrac > 0.02 and: [ curLod + 1 < curTex levelCount ] ])
		ifTrue: [ tW2 := curTex widthAt: curLod + 1. tH2 := curTex heightAt: curLod + 1. tBits2 := curTex bitsAt: curLod + 1 ]
		ifFalse: [ tBits2 := nil ]
]

{ #category : 'rasterising' }
MK3DRasterizer >> sampleBlendU: u v: v [
	"bilinear at the level, then (trilinear) the same at the next level, mixed by the fractional lod"
	| r g b w0 w1 h0 b0 |
	self sampleU: u v: v.
	tBits2 isNil ifTrue: [ ^ self ].
	r := sR. g := sG. b := sB.
	w0 := tW. h0 := tH. b0 := tBits.
	tW := tW2. tH := tH2. tBits := tBits2.
	self sampleU: u v: v.
	tW := w0. tH := h0. tBits := b0.
	w1 := lodFrac.
	sR := r + ((sR - r) * w1). sG := g + ((sG - g) * w1). sB := b + ((sB - b) * w1)
]

{ #category : 'shading' }
MK3DRasterizer >> envAt: rx y: ry z: rz [
	"procedural studio environment seen along the reflection vector: a dim sky gradient, a key softbox
	round the light and a weaker fill softbox"
	| k f |
	k := ((rx * (lc at: 1)) + (ry * (lc at: 2)) + (rz * (lc at: 3))) max: 0.0.
	f := ((rx * (lc at: 4)) + (ry * (lc at: 5)) + (rz * (lc at: 6))) max: 0.0.
	^ 0.12 + (0.28 * (ry * 0.5 + 0.5)) + (1.1 * (k raisedTo: 6)) + (0.4 * (f raisedTo: 4))
]

{ #category : 'shading' }
MK3DRasterizer >> phongTerms: kN y: gN z: bN [
	"per pixel lighting from the interpolated normal: sets pK (diffuse factor) and pS (specular) and pE
	(environment reflection value)"
	| nx ny nz l lam lam2 nv rim nh rx ry rz |
	nx := (kN - 127.5) / 127.5. ny := (gN - 127.5) / 127.5. nz := (bN - 127.5) / 127.5.
	l := ((nx * nx) + (ny * ny) + (nz * nz)) sqrt max: 1.0e-6.
	nx := nx / l. ny := ny / l. nz := nz / l.
	lam := ((nx * (lc at: 1)) + (ny * (lc at: 2)) + (nz * (lc at: 3))) max: 0.0.
	lam2 := ((nx * (lc at: 4)) + (ny * (lc at: 5)) + (nz * (lc at: 6))) max: 0.0.
	nv := (nx * vX) + (ny * vY) + (nz * vZ).
	rim := 1.0 - nv abs.
	nh := ((nx * hX) + (ny * hY) + (nz * hZ)) max: 0.0.
	pK := (lc at: 7) + ((lc at: 8) * lam) + ((lc at: 9) * lam2) + ((lc at: 10) * (rim * rim * rim)).
	pS := nh raisedTo: (lc at: 12).
	qEnv == true ifFalse: [ ^ self ].
	rx := vX - (2.0 * nv * nx). ry := vY - (2.0 * nv * ny). rz := vZ - (2.0 * nv * nz).
	pE := self envAt: rx y: ry z: rz
]

{ #category : 'rasterising' }
MK3DRasterizer >> texelWordU: u v: v light: kN spec: sN blue: bN [
	"packed ARGB for one pixel: texture * diffuse + specular, shaped by metal and roughness. With phong the
	three interpolated channels are the normal and the light is worked out here, per pixel"
	| kd sp rr gg bb env |
	self sampleBlendU: u v: v.
	qPhong == true
		ifTrue: [ self phongTerms: kN y: sN z: bN. kd := pK. sp := pS * 0.9 ]
		ifFalse: [ kd := kN * 2.0 / 255.0. sp := sN / 255.0 * 0.9 ].
	env := qEnv == true
		ifTrue: [ sMetal * (0.15 + (pE * 0.75)) * (1.0 - (0.5 * sRough)) ]
		ifFalse: [ sMetal * (0.30 + (0.40 * kd)) * (1.0 - (0.4 * sRough)) ].
	kd := kd * (1.0 - (0.5 * sMetal)).
	sp := sp * (1.0 - (0.8 * sRough)).
	rr := ((sR * (kd + env)) + (sp * ((1.0 - sMetal) + (sMetal * sR)))) * 255.0.
	gg := ((sG * (kd + env)) + (sp * ((1.0 - sMetal) + (sMetal * sG)))) * 255.0.
	bb := ((sB * (kd + env)) + (sp * ((1.0 - sMetal) + (sMetal * sB)))) * 255.0.
	^ 4278190080 + ((rr rounded min: 255 max: 0) bitShift: 16) + ((gg rounded min: 255 max: 0) bitShift: 8) + (bb rounded min: 255 max: 0)
]

{ #category : 'blitting' }
MK3DRasterizer >> blitOn: c [
	| f paint |
	f := Form extent: w @ h depth: 32.
	f bits replaceFrom: 1 to: bits size with: bits.
	samples > 1 ifTrue: [ f := f scaledToSize: width @ height ].
	paint := f asAthensPaintOn: c.
	c setPaint: paint.
	c drawShape: (0 @ 0 corner: width @ height)
]
