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
	#instVars : [ 'renderer', 'width', 'height', 'samples', 'w', 'h', 'bits', 'depth', 'paints', 'drawn', 'triangles', 'gU', 'gV', 'gAmp', 'gFu', 'gFv', 'tu0', 'tu1', 'tu2', 'tv0', 'tv1', 'tv2' ],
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
	nrm isNil ifFalse: [ vwords := self vertexWords: part normals: nrm verts: verts ].
	part mesh faces do: [:f | | sp dp n ctr |
		sp := Array new: f size.
		dp := Array new: f size.
		1 to: f size do: [:k | sp at: k put: (pts at: (f at: k)). dp at: k put: (dep at: (f at: k)) ].
		((sp anySatisfy: [:q | q isNil ]) or: [ alpha < 1 ]) ifFalse: [
			gAmp > 0 ifTrue: [ self uvFor: f mesh: part mesh ].
			n := renderer normalOf: f verts: verts.
			ctr := renderer centerOf: f verts: verts.
			(renderer camera seesNormal: n at: ctr) ifTrue: [
				nrm isNil
					ifTrue: [ self
						fan: sp
						depth: dp
						words: (Array with: (self wordFor: (renderer shade: part normal: n center: ctr) alpha: alpha)) ]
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
MK3DRasterizer >> vertexWords: part normals: nrm verts: verts [
	"one lit colour per vertex, once per part per frame (not once per face corner); a mesh with baked
	vertex colours lights those instead of the part colour"
	| out cols pc |
	out := Array new: verts size.
	cols := part mesh colors.
	pc := part color.
	1 to: verts size do: [:i | | c |
		c := cols ifNil: [ nil ] ifNotNil: [:cc | cc at: i ].
		out at: i put: (c isNil
			ifTrue: [ renderer shadeWord: part normal: (nrm at: i) center: (verts at: i) r: pc red g: pc green b: pc blue ]
			ifFalse: [ renderer shadeWord: part normal: (nrm at: i) center: (verts at: i) r: c first g: c second b: c third ]) ].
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
		words at: k put: (renderer shadeWord: part normal: (nrm at: (f at: k)) center: (verts at: (f at: k))) ].
	self fan: sp depth: dp words: words
]

{ #category : 'rendering' }
MK3DRasterizer >> fan: sp depth: dp words: words [
	| n |
	n := words size.
	2 to: n - 1 do: [:i |
		gAmp > 0 ifTrue: [
			tu0 := gU at: 1. tu1 := gU at: i. tu2 := gU at: i + 1.
			tv0 := gV at: 1. tv1 := gV at: i. tv2 := gV at: i + 1 ].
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

{ #category : 'blitting' }
MK3DRasterizer >> blitOn: c [
	| f paint |
	f := Form extent: w @ h depth: 32.
	f bits replaceFrom: 1 to: bits size with: bits.
	samples > 1 ifTrue: [ f := f scaledToSize: width @ height ].
	paint := paints at: (c identityHash) ifAbsent: [ paints at: (c identityHash) put: (f asAthensPaintOn: c) ].
	c setPaint: paint.
	c drawShape: (0 @ 0 corner: width @ height)
]
