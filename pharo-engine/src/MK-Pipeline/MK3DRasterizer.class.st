"
A per-pixel rasteriser: the same parts, camera and shading as MK3DRenderer, but every triangle is
filled into a 32-bit ARGB buffer with a depth buffer, so faces interpenetrate correctly instead of
being ordered by a painter's sort. Shading is Gouraud: the light is evaluated at each vertex with the
mesh's smooth (area weighted) vertex normals and the colour is interpolated across the triangle, so a
curved surface shades smoothly instead of in flat facets. With samples: 2 the buffer is drawn at
twice the size and filtered down, which anti-aliases the polygon edges. The result is blitted onto
the Athens canvas in one image draw, transparent where nothing was drawn.

The reference path of MK3DRasterPath: it evaluates every quality key, every sample count and rotated
and textured parts, so it keeps the superclass refusalFor: and answers nil - it accepts every scene,
which is why MK3DPathSelection tries it last.
"
Class {
	#name : 'MK3DRasterizer',
	#superclass : 'MK3DRasterPath',
	#instVars : [ 'w', 'h', 'bits', 'depth', 'paints', 'curTex', 'curLod', 'tBits', 'tMr', 'tBits2', 'tW2', 'tH2', 'lodFrac', 'qTri', 'qPhong', 'qEnv', 'lc', 'vX', 'vY', 'vZ', 'hX', 'hY', 'hZ', 'triCtr', 'pK', 'pS', 'pE', 'tW', 'tH', 'sR', 'sG', 'sB', 'sMetal', 'sRough', 'q00', 'q10', 'q01', 'q11', 'w00', 'w10', 'w01', 'w11', 'gU', 'gV', 'gAmp', 'gFu', 'gFv', 'tu0', 'tu1', 'tu2', 'tv0', 'tv1', 'tv2', 'pxBand', 'pxNormals', 'pxVD', 'pxBase', 'pxRough',
		'pxN0x', 'pxN0y', 'pxN0z', 'pxN1x', 'pxN1y', 'pxN1z', 'pxN2x', 'pxN2y', 'pxN2z',
		'pxV0x', 'pxV0y', 'pxV0z', 'pxV1x', 'pxV1y', 'pxV1z', 'pxV2x', 'pxV2y', 'pxV2z',
		'pxB0r', 'pxB0g', 'pxB0b', 'pxB1r', 'pxB1g', 'pxB1b', 'pxB2r', 'pxB2g', 'pxB2b',
		'bPA', 'bPB', 'bPC', 'bZA', 'bZB', 'bZC', 'bWA', 'bWB', 'bWC' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'initialization' }
MK3DRasterizer >> setUp [
	"the reference path's own state: the buffer at the supersampled size, and the paint cache"
	w := width * samples. h := height * samples.
	paints := Dictionary new
]

{ #category : 'testing' }
MK3DRasterizer >> pathName [ ^ #pure ]

{ #category : 'accessing' }
MK3DRasterizer >> quality: aDictionary [
	"per-pixel options for textured parts: trilinear (blend two mip levels), phong (interpolated normals
	lit per pixel), env (procedural studio reflection for metal instead of the constant term)"
	qTri := aDictionary at: 'trilinear' ifAbsent: [ false ].
	qPhong := aDictionary at: 'phong' ifAbsent: [ false ].
	qEnv := aDictionary at: 'env' ifAbsent: [ false ].
	qEnv == true ifTrue: [ qPhong := true ]
]

{ #category : 'rendering' }
MK3DRasterizer >> render: parts explode: amount on: c [
	"draws the parts into the depth buffer and blits the result on the canvas"
	self beginFrame.
	parts do: [:p | self raster: p explode: amount ].
	self blitOn: c.
	self endFrame.
	^ drawn
]

{ #category : 'rendering' }
MK3DRasterizer >> beginFrame [
	"everything a frame needs before its first part: the camera at the frame's own size, the light, the
	two buffers - allocated once and cleared - and the counters at zero. Round 35 splits the frame here
	so the mixed route can fill it part by part: this path draws the parts the native path refuses and
	the native path draws the rest, into these same two buffers"
	| cam |
	cam := renderer camera.
	cam prepareFor: w height: h.
	lc := renderer lightingConstants.
	bits isNil ifTrue: [ bits := WordArray new: w * h. depth := Float64Array new: w * h ].
	bits atAllPut: 0.
	depth atAllPut: 0.0.
	drawn := 0. triangles := 0
]

{ #category : 'rendering' }
MK3DRasterizer >> endFrame [
	"callouts project with this camera after the blit: put it back on the logical size, or every label
	lands at samples times its coordinates when aa is on"
	renderer camera prepareFor: width height: height
]

{ #category : 'accessing' }
MK3DRasterizer >> bits [
	"the frame's pixels, one ARGB word each, in the order the depth 32 Form in blitOn: reads them"
	^ bits
]

{ #category : 'accessing' }
MK3DRasterizer >> depth [
	"the frame's depth buffer, one double of 1/z per pixel"
	^ depth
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
	"the per-pixel band needs a smooth normal to interpolate and an untextured fill to add into; a
	 textured part keeps the per-vertex band (see bandAttributes:normals:verts:)"
	pxBand := nrm notNil and: [ curTex isNil and: [ renderer bandPerPixel ] ].
	pxBand ifTrue: [ self bandAttributes: part normals: nrm verts: verts ].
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
					ifTrue: [ self fanFlat: sp depth: dp word: (self wordFor: (renderer shade: part normal: n center: ctr ao: (renderer aoOf: part face: f)) alpha: alpha) ]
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
	pxBand ifTrue: [ ^ self fanBand: sp depth: dp face: f words: words ].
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
MK3DRasterizer >> fanFlat: sp depth: dp word: w [
	"the flat fill: one colour for the whole face, so the fan gets that word at every corner. fan: takes
	a word per corner, which is what the smooth, textured, grain and band routes feed it; handing it a
	single word left it with no triangles at all and the face was never filled."
	| words |
	words := Array new: sp size.
	words atAllPut: w.
	^ self fan: sp depth: dp words: words
]

{ #category : 'rendering' }
MK3DRasterizer >> fan: sp depth: dp words: words [
	"the triangle fan of one face: corner 1 with every neighbouring pair, so n corners make n-2
	triangles. words carries one colour word per corner."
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
{ #category : 'rendering' }
MK3DRasterizer >> bandAttributes: part normals: nrm verts: verts [
	"what the per-pixel band interpolates: the smooth normal (the mesh's own, already unit), the unit
	view direction from the eye to each vertex, and the base colour the band is scaled by. Built once
	per part per frame, the same way vertexWords: is. A textured part is not here: its fill has no
	colour channel to add a band into, so it keeps the per-vertex band."
	| eye cols pc n |
	eye := renderer eyePosition.
	cols := part mesh colors.
	pc := part color.
	n := verts size.
	pxNormals := nrm.
	pxVD := Array new: n.
	pxBase := Array new: n.
	1 to: n do: [ :i | | v |
		v := verts at: i.
		pxVD at: i put: ((v - eye) normalized).
		pxBase at: i put: (cols
			ifNil: [ { pc red. pc green. pc blue } ]
			ifNotNil: [ :c | { (c at: i) first. (c at: i) second. (c at: i) third } ]) ].
	pxRough := part roughness asFloat
]

{ #category : 'rendering' }
MK3DRasterizer >> fanBand: sp depth: dp face: f words: words [
	"the per-pixel band's fan: every corner also carries its normal, its view direction and its base
	colour, which fillRowsBand: interpolates and lights at the pixel. One 18 element array per triangle:
	three points, three depths, three words, three normals, three view directions, three base colours."
	| tri k1 k2 |
	2 to: words size - 1 do: [ :i |
		k1 := f at: i. k2 := f at: i + 1.
		tri := Array new: 18.
		tri at: 1 put: (sp at: 1). tri at: 2 put: (sp at: i). tri at: 3 put: (sp at: i + 1).
		tri at: 4 put: (dp at: 1). tri at: 5 put: (dp at: i). tri at: 6 put: (dp at: i + 1).
		tri at: 7 put: (words at: 1). tri at: 8 put: (words at: i). tri at: 9 put: (words at: i + 1).
		tri at: 10 put: (pxNormals at: (f at: 1)). tri at: 11 put: (pxNormals at: k1). tri at: 12 put: (pxNormals at: k2).
		tri at: 13 put: (pxVD at: (f at: 1)). tri at: 14 put: (pxVD at: k1). tri at: 15 put: (pxVD at: k2).
		tri at: 16 put: (pxBase at: (f at: 1)). tri at: 17 put: (pxBase at: k1). tri at: 18 put: (pxBase at: k2).
		gAmp > 0 ifTrue: [
			tu0 := gU at: 1. tu1 := gU at: i. tu2 := gU at: i + 1.
			tv0 := gV at: 1. tv1 := gV at: i. tv2 := gV at: i + 1 ].
		self triangleBand: tri ]
]

{ #category : 'rasterising' }
MK3DRasterizer >> triangleBand: tri [
	"the band fill's triangle: the same winding rule and the same clipping as triangleA:, but a swap
	has to carry the normal, the view direction and the base colour as well as the points, depths,
	words and grain coordinates"
	| x0 y0 x1 y1 x2 y2 area minX maxX minY maxY t |
	x0 := (tri at: 1) x. y0 := (tri at: 1) y.
	x1 := (tri at: 2) x. y1 := (tri at: 2) y.
	x2 := (tri at: 3) x. y2 := (tri at: 3) y.
	area := ((x1 - x0) * (y2 - y0)) - ((x2 - x0) * (y1 - y0)).
	area abs < 1.0e-9 ifTrue: [ ^ self ].
	area < 0 ifTrue: [
		"swap b and c: points, depths, words, normals, view directions, base colours, grain coordinates"
		t := tu1. tu1 := tu2. tu2 := t. t := tv1. tv1 := tv2. tv2 := t.
		{ 2. 5. 8. 11. 14. 17 } do: [ :a | | b |
			b := a + 1.
			t := tri at: a. tri at: a put: (tri at: b). tri at: b put: t ].
		^ self triangleBand: tri ].
	triangles := triangles + 1.
	minX := ((x0 min: (x1 min: x2)) floor max: 0).
	maxX := ((x0 max: (x1 max: x2)) ceiling min: w - 1).
	minY := ((y0 min: (y1 min: y2)) floor max: 0).
	maxY := ((y0 max: (y1 max: y2)) ceiling min: h - 1).
	(minX > maxX or: [ minY > maxY ]) ifTrue: [ ^ self ].
	self fillRowsBand: tri rows: minY to: maxY cols: minX to: maxX area: area
]

{ #category : 'rasterising' }
MK3DRasterizer >> fillRowsBand: tri rows: y0 to: y1 cols: x0 to: x1 area: area [
	"the scanline fill with the reflection band evaluated per pixel. The colour channels interpolate
	exactly as in fillRows:, and on top of each pixel the smooth normal and the unit view direction are
	interpolated from the same edge functions, normalised, and put through the studio band term. The
	band is added to the pixel's own channel value scaled by the interpolated base colour, so a pixel
	outside the band keeps the classic value it would have had. Every expression is in the order the
	native path uses, because the two have to agree word for word. The triangle's own attributes are
	hoisted into instance variables once per triangle, the way fillRows: hoists its buffers."
	| inv x y py px e0 e1 e2 d0 d1 d2 zinv dzinv dr dg db rF gF bF rr gg bbv idx
	  uNow vNow du dv nx ny nz nl vx vy vz vl ndv sc rdy t band br bg bb nz2 mod |
	bPA := tri at: 1. bPB := tri at: 2. bPC := tri at: 3.
	bZA := tri at: 4. bZB := tri at: 5. bZC := tri at: 6.
	bWA := tri at: 7. bWB := tri at: 8. bWC := tri at: 9.
	pxN0x := (tri at: 10) x. pxN0y := (tri at: 10) y. pxN0z := (tri at: 10) z.
	pxN1x := (tri at: 11) x. pxN1y := (tri at: 11) y. pxN1z := (tri at: 11) z.
	pxN2x := (tri at: 12) x. pxN2y := (tri at: 12) y. pxN2z := (tri at: 12) z.
	pxV0x := (tri at: 13) x. pxV0y := (tri at: 13) y. pxV0z := (tri at: 13) z.
	pxV1x := (tri at: 14) x. pxV1y := (tri at: 14) y. pxV1z := (tri at: 14) z.
	pxV2x := (tri at: 15) x. pxV2y := (tri at: 15) y. pxV2z := (tri at: 15) z.
	pxB0r := ((tri at: 16) at: 1) asFloat. pxB0g := ((tri at: 16) at: 2) asFloat. pxB0b := ((tri at: 16) at: 3) asFloat.
	pxB1r := ((tri at: 17) at: 1) asFloat. pxB1g := ((tri at: 17) at: 2) asFloat. pxB1b := ((tri at: 17) at: 3) asFloat.
	pxB2r := ((tri at: 18) at: 1) asFloat. pxB2g := ((tri at: 18) at: 2) asFloat. pxB2b := ((tri at: 18) at: 3) asFloat.
	inv := 1.0 / area.
	d0 := (bPB y) - (bPC y).
	d1 := (bPC y) - (bPA y).
	d2 := (bPA y) - (bPB y).
	y := y0.
	[ y <= y1 ] whileTrue: [
		py := y + 0.5.
		px := x0 + 0.5.
		e0 := (((bPC x) - (bPB x)) * (py - (bPB y))) - (((bPC y) - (bPB y)) * (px - (bPB x))).
		e1 := (((bPA x) - (bPC x)) * (py - (bPC y))) - (((bPA y) - (bPC y)) * (px - (bPC x))).
		e2 := (((bPB x) - (bPA x)) * (py - (bPA y))) - (((bPB y) - (bPA y)) * (px - (bPA x))).
		zinv := ((e0 * bZA) + (e1 * bZB) + (e2 * bZC)) * inv.
		dzinv := ((d0 * bZA) + (d1 * bZB) + (d2 * bZC)) * inv.
		dr := (((((bWA bitShift: -16) bitAnd: 255) * d0) + (((bWB bitShift: -16) bitAnd: 255) * d1) + (((bWC bitShift: -16) bitAnd: 255) * d2)) * inv) * 65536.0.
		dg := (((((bWA bitShift: -8) bitAnd: 255) * d0) + (((bWB bitShift: -8) bitAnd: 255) * d1) + (((bWC bitShift: -8) bitAnd: 255) * d2)) * inv) * 65536.0.
		db := ((((bWA bitAnd: 255) * d0) + ((bWB bitAnd: 255) * d1) + ((bWC bitAnd: 255) * d2)) * inv) * 65536.0.
		gAmp > 0 ifTrue: [
			uNow := ((tu0 * e0) + (tu1 * e1) + (tu2 * e2)) * inv.
			vNow := ((tv0 * e0) + (tv1 * e1) + (tv2 * e2)) * inv.
			du := ((tu0 * d0) + (tu1 * d1) + (tu2 * d2)) * inv.
			dv := ((tv0 * d0) + (tv1 * d1) + (tv2 * d2)) * inv ].
		rF := (((((bWA bitShift: -16) bitAnd: 255) * e0) + (((bWB bitShift: -16) bitAnd: 255) * e1) + (((bWC bitShift: -16) bitAnd: 255) * e2)) * inv) * 65536.0.
		gF := (((((bWA bitShift: -8) bitAnd: 255) * e0) + (((bWB bitShift: -8) bitAnd: 255) * e1) + (((bWC bitShift: -8) bitAnd: 255) * e2)) * inv) * 65536.0.
		bF := ((((bWA bitAnd: 255) * e0) + ((bWB bitAnd: 255) * e1) + ((bWC bitAnd: 255) * e2)) * inv) * 65536.0.
		x := x0.
		[ x <= x1 ] whileTrue: [
			(e0 >= 0 and: [ e1 >= 0 and: [ e2 >= 0 ] ]) ifTrue: [
				idx := (y * w) + x + 1.
				(depth at: idx) < zinv ifTrue: [
					depth at: idx put: zinv.
					rr := (rF asInteger bitShift: -16) min: 255 max: 0.
					gg := (gF asInteger bitShift: -16) min: 255 max: 0.
					bbv := (bF asInteger bitShift: -16) min: 255 max: 0.
					nx := (((pxN0x * e0) + (pxN1x * e1)) + (pxN2x * e2)) * inv.
					ny := (((pxN0y * e0) + (pxN1y * e1)) + (pxN2y * e2)) * inv.
					nz := (((pxN0z * e0) + (pxN1z * e1)) + (pxN2z * e2)) * inv.
					nl := (((nx * nx) + (ny * ny)) + (nz * nz)) sqrt.
					nl > 0.0 ifTrue: [ nx := nx / nl. ny := ny / nl. nz := nz / nl ].
					vx := (((pxV0x * e0) + (pxV1x * e1)) + (pxV2x * e2)) * inv.
					vy := (((pxV0y * e0) + (pxV1y * e1)) + (pxV2y * e2)) * inv.
					vz := (((pxV0z * e0) + (pxV1z * e1)) + (pxV2z * e2)) * inv.
					vl := (((vx * vx) + (vy * vy)) + (vz * vz)) sqrt.
					vl > 0.0 ifTrue: [ vx := vx / vl. vy := vy / vl. vz := vz / vl ].
					ndv := ((nx * vx) + (ny * vy)) + (nz * vz).
					sc := 2.0 * ndv.
					rdy := vy - (ny * sc).
					t := (rdy - 0.10) / (0.015 + (pxRough * 0.20)).
					t abs > 1.0
						ifTrue: [ band := 0.0 ]
						ifFalse: [ band := (0.6 * ((1.0 - (t * t)) squared)) * (1.0 - (0.6 * pxRough)) ].
					band > 0.0 ifTrue: [
						"the band is added to each channel scaled by that channel's interpolated base
						 colour. All binary operators here have the same precedence and associate to the
						 left, so every group below is explicit: rr + ((band * br) * 255), never
						 rr + (band * br) * 255, which would read as (rr + (band * br)) * 255."
						br := (((pxB0r * e0) + (pxB1r * e1)) + (pxB2r * e2)) * inv.
						bg := (((pxB0g * e0) + (pxB1g * e1)) + (pxB2g * e2)) * inv.
						bb := (((pxB0b * e0) + (pxB1b * e1)) + (pxB2b * e2)) * inv.
						rr := (rr + ((band * br) * 255)) rounded min: 255 max: 0.
						gg := (gg + ((band * bg) * 255)) rounded min: 255 max: 0.
						bbv := (bbv + ((band * bb) * 255)) rounded min: 255 max: 0 ].
					gAmp > 0 ifTrue: [
						nz2 := (((((uNow * gFu) floor * 73856093) bitXor: (((vNow * gFv) floor) * 19349663)) bitAnd: 1023)) / 1023.0.
						mod := 1.0 + (gAmp * ((nz2 * 2.0) - 1.0)).
						rr := (rr * mod) rounded min: 255 max: 0.
						gg := (gg * mod) rounded min: 255 max: 0.
						bbv := (bbv * mod) rounded min: 255 max: 0 ].
					bits at: idx put: (4278190080 + (rr bitShift: 16) + (gg bitShift: 8) + bbv).
					drawn := drawn + 1 ] ].
			e0 := e0 + d0. e1 := e1 + d1. e2 := e2 + d2.
			zinv := zinv + dzinv.
			rF := rF + dr. gF := gF + dg. bF := bF + db.
			gAmp > 0 ifTrue: [ uNow := uNow + du. vNow := vNow + dv ].
			x := x + 1 ].
		y := y + 1 ]
]
