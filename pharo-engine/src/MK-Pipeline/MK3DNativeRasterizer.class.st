"
The native half of the depth path: the same frame as MK3DRasterizer, filled in C++.

MK3DRasterizer is the reference. This class builds the scene record mkr2_frame expects and lets the
library do the per-vertex work — MK3DPart>>worldVertices:explode:, MK3DCamera>>project:,
MK3DRenderer>>shadeWord: and shade:, and the scanline fill with the depth buffer — in double
precision, then blits the result exactly the way MK3DRasterizer>>blitOn: does. The frame is a Form
built from the bytes the library wrote, so `aa: 2` still goes through the image's own downscale and a
translucent part is still skipped, as on the pure path.

Two things cross the boundary as numbers rather than being computed in C: the camera basis from
MK3DCamera>>prepareFor:height: and the cosine and sine of each part's rotation. The VM's cos differs
from this machine's libm by one ulp on some arguments (cos 1.11015625 is the one the reference scene
hits), and one ulp there moves every projected vertex. Everything after those numbers is the same
arithmetic in the same order.

What it refuses, instead of approximating: textured parts (mip, bilinear, trilinear, metal and
roughness), the phong and environment quality keys, and samples other than 1. refusalFor: answers nil
when the scene is inside that scope, or {part. reason}; canRender: answers the reason alone, and
MK3DPathSelection turns a refusal into the reference path rather than an error.

Mesh data is uploaded once per mesh, identity keyed, and handed over as the address of the ByteArrays
that hold it; the per-frame work is the scene record itself, a few kilobytes.
"
Class {
	#name : 'MK3DNativeRasterizer',
	#superclass : 'MK3DRasterPath',
	#instVars : [ 'ctx', 'out', 'frameBuf', 'partBuf', 'statsBuf', 'meshes', 'bitmap', 'aoMode', 'quality', 'direct', 'origin', 'stride', 'flags', 'outPtr', 'surface' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'initialization' }
MK3DNativeRasterizer >> setUp [
	"the native path's own state: the mesh upload cache, the AO mode the upload was made for, and the
	target of the last frame"
	meshes := IdentityDictionary new. aoMode := nil. quality := nil.
	direct := true. origin := 0 @ 0. surface := nil
]

{ #category : 'testing' }
MK3DNativeRasterizer >> pathName [ ^ #native ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> quality: aDictionary [
	"the reference path's per-pixel keys. This path evaluates none of them, so it records them and
	refuses the scene in refusalFor: rather than drawing something else: a scene that asks for phong,
	env or trilinear falls back to the reference path."
	quality := aDictionary
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> quality [ ^ quality ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> direct [ ^ direct ifNil: [ true ] ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> direct: aBoolean [
	"round 27: by default the library writes the drawn pixels straight into the canvas surface, one
	pass, and the frame never exists as a separate buffer. direct: false keeps the round 25 path (the
	library fills a ByteArray, that becomes a Bitmap, and Athens draws it), which is what the parity
	tests read. Both have to produce the same canvas."
	direct := aBoolean
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> directWrite: aBoolean [
	"the protocol's name for direct:. A scene that composites through the canvas asks for this, because
	the direct write lands at the surface origin and ignores the canvas transform, which a scaled frame
	needs; the two produce the same canvas bytes at 1:1 (MK3DDirectTest)"
	self direct: aBoolean
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> origin [ ^ origin ifNil: [ 0 @ 0 ] ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> origin: aPoint [
	"where the frame lands on the surface in direct mode: a panel of a split screen, not the whole
	canvas. The blit path takes its offset from the canvas transform instead."
	origin := aPoint
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> stride [ ^ stride ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> w [ ^ width * samples ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> h [ ^ height * samples ]

{ #category : 'testing' }
MK3DNativeRasterizer >> available [
	^ MKRasterLib available and: [ [ MKRasterLib uniqueInstance mkr2CheckAbi. true ] on: Error do: [ :e | false ] ]
]

{ #category : 'testing' }
MK3DNativeRasterizer >> refusalFor: parts [
	"nil when this scene is inside the scope of the native path, else {part or nil. reason}: which part
	refused it and why. canRender: answers the reason alone, from the superclass."
	samples = 1 ifFalse: [ ^ { nil. 'samples ', samples printString, ' is not in the native path' } ].
	self available ifFalse: [ ^ { nil. 'libmkraster is not built or does not answer the round 25 ABI' } ].
	quality ifNotNil: [ :q |
		#('trilinear' 'phong' 'env') do: [ :k |
			(q at: k ifAbsent: [ false ]) == true ifTrue: [
				^ { nil. 'quality ', k, ' is not in the native path' } ] ] ].
	parts do: [ :p | | m |
		m := p mesh.
		p rotation isZero ifFalse: [
			^ { p name. 'part ', p name, ' is rotated: the flat path shades through MK3DRenderer>>shade:,',
			  ' which caches a colour per 1/48 of brightness, so the colour of a face depends on which',
			  ' face filled that bucket first' } ].
		(m texture notNil and: [ m uvs notNil ])
			ifTrue: [ ^ { p name. 'part ', p name, ' is textured' } ] ].
	^ nil
]

{ #category : 'private' }
MK3DNativeRasterizer >> lib [
	^ MKRasterLib uniqueInstance checkAbi; mkr2CheckAbi; yourself
]

{ #category : 'private' }
MK3DNativeRasterizer >> ensureOpen [
	| c |
	ctx ifNotNil: [ ^ self ].
	c := self lib open: self w h: self h.
	c isNil ifTrue: [ Error signal: 'mkr2_open failed' ].
	ctx := c.
	self direct ifFalse: [
		out := ByteArray new: self w * self h * 4.
		bitmap := Bitmap new: self w * self h ].
	statsBuf := ByteArray new: 24.
	frameBuf := ByteArray new: 280
]

{ #category : 'releasing' }
MK3DNativeRasterizer >> release [
	ctx ifNil: [ ^ self ].
	self lib close: ctx.
	ctx := nil
]

{ #category : 'private' }
MK3DNativeRasterizer >> addrOf: aByteArray [
	^ aByteArray ifNil: [ 0 ] ifNotNil: [ :b | b tfPointerAddress asInteger ]
]

{ #category : 'private' }
MK3DNativeRasterizer >> doublesOf: aCollection [
	"an Array of MKVec3 (or of {r.g.b}) as n*3 doubles"
	| ba n |
	n := aCollection size.
	ba := ByteArray new: n * 24.
	1 to: n do: [ :i | | v |
		v := aCollection at: i.
		ba doubleAt: (i - 1) * 24 + 1 put: ((v isKindOf: MKVec3) ifTrue: [ v x ] ifFalse: [ v at: 1 ]) asFloat.
		ba doubleAt: (i - 1) * 24 + 9 put: ((v isKindOf: MKVec3) ifTrue: [ v y ] ifFalse: [ v at: 2 ]) asFloat.
		ba doubleAt: (i - 1) * 24 + 17 put: ((v isKindOf: MKVec3) ifTrue: [ v z ] ifFalse: [ v at: 3 ]) asFloat ].
	^ ba
]

{ #category : 'private' }
MK3DNativeRasterizer >> aoDoublesOf: m [
	"the mesh's baked per vertex AO as n doubles, or nil when this renderer does not use AO: the bake is
	the expensive part of the upload, so a classic or ao-off frame does not pay for it"
	| a ba |
	a := renderer aoActive ifTrue: [ m ambientOcclusion ] ifFalse: [ nil ].
	a ifNil: [ ^ nil ].
	ba := ByteArray new: a size * 8.
	1 to: a size do: [ :i | ba doubleAt: (i - 1) * 8 + 1 put: (a at: i) asFloat ].
	^ ba
]

{ #category : 'private' }
MK3DNativeRasterizer >> uploadMesh: m [
	"the mesh as the five buffers mkr2_frame wants, built once per mesh"
	| faces faceStart faceIdx total |
	faces := m faces.
	total := 0.
	faces do: [ :f | total := total + f size ].
	faceStart := ByteArray new: (faces size + 1) * 4.
	faceIdx := ByteArray new: total * 4.
	total := 0.
	1 to: faces size do: [ :i | | f |
		f := faces at: i.
		faceStart unsignedLongAt: (i - 1) * 4 + 1 put: total bigEndian: false.
		f do: [ :vi | faceIdx unsignedLongAt: total * 4 + 1 put: vi - 1 bigEndian: false. total := total + 1 ] ].
	faceStart unsignedLongAt: faces size * 4 + 1 put: total bigEndian: false.
	^ Array
		with: (self doublesOf: m vertices)
		with: (self doublesOf: m normals)
		with: (m colors ifNil: [ nil ] ifNotNil: [ :c | self doublesOf: c ])
		with: faceStart
		with: faceIdx
		with: (self aoDoublesOf: m)
]

{ #category : 'private' }
MK3DNativeRasterizer >> buffersFor: m [
	^ meshes at: m ifAbsentPut: [ self uploadMesh: m ]
]

{ #category : 'private' }
MK3DNativeRasterizer >> writePart: p at: base explode: amount [
	| b m bufs rot g |
	b := partBuf.
	m := p mesh.
	bufs := self buffersFor: m.
	rot := p rotation.
	g := p grain.
	b unsignedLongLongAt: base + 1 put: (self addrOf: (bufs at: 1)).
	b unsignedLongLongAt: base + 9 put: (rot isZero ifTrue: [ self addrOf: (bufs at: 2) ] ifFalse: [ 0 ]).
	b unsignedLongLongAt: base + 17 put: (self addrOf: (bufs at: 3)).
	b unsignedLongLongAt: base + 25 put: (self addrOf: (bufs at: 4)).
	b unsignedLongLongAt: base + 33 put: (self addrOf: (bufs at: 5)).
	b unsignedLongAt: base + 41 put: m vertices size bigEndian: false.
	b unsignedLongAt: base + 45 put: m faces size bigEndian: false.
	b unsignedLongAt: base + 49 put: (rot isZero ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
	b unsignedLongAt: base + 53 put: 0 bigEndian: false.
	b doubleAt: base + 57 put: rot x cos asFloat.
	b doubleAt: base + 65 put: rot y cos asFloat.
	b doubleAt: base + 73 put: rot z cos asFloat.
	b doubleAt: base + 81 put: rot x sin asFloat.
	b doubleAt: base + 89 put: rot y sin asFloat.
	b doubleAt: base + 97 put: rot z sin asFloat.
	b doubleAt: base + 105 put: p position x asFloat.
	b doubleAt: base + 113 put: p position y asFloat.
	b doubleAt: base + 121 put: p position z asFloat.
	b doubleAt: base + 129 put: p explodeDir x asFloat.
	b doubleAt: base + 137 put: p explodeDir y asFloat.
	b doubleAt: base + 145 put: p explodeDir z asFloat.
	b doubleAt: base + 153 put: amount asFloat.
	b doubleAt: base + 161 put: p color red asFloat.
	b doubleAt: base + 169 put: p color green asFloat.
	b doubleAt: base + 177 put: p color blue asFloat.
	b doubleAt: base + 185 put: p alpha asFloat.
	b doubleAt: base + 193 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 1) asFloat ]).
	b doubleAt: base + 201 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 2) asFloat ]).
	b doubleAt: base + 209 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 3) asFloat ]).
	b doubleAt: base + 217 put: p roughness asFloat.
	"round 26: the part's baked AO, one double per vertex, or a null pointer for 1.0 everywhere"
	b unsignedLongLongAt: base + 225 put: ((renderer aoActive and: [ p ao ]) ifTrue: [ self addrOf: (bufs at: 6) ] ifFalse: [ 0 ])
]

{ #category : 'private' }
MK3DNativeRasterizer >> marshal: parts explode: amount [
	"the whole scene record, every frame: the camera the image prepared, the light, one part each"
	| b cam n lc |
	b := frameBuf.
	n := parts size.
	partBuf := ByteArray new: 232 * (n max: 1).
	parts withIndexDo: [ :p :i | self writePart: p at: (i - 1) * 232 explode: amount ].
	cam := renderer camera.
	b doubleAt: 1 put: cam eye x asFloat.
	b doubleAt: 9 put: cam eye y asFloat.
	b doubleAt: 17 put: cam eye z asFloat.
	b doubleAt: 25 put: (cam instVarNamed: 'right') x asFloat.
	b doubleAt: 33 put: (cam instVarNamed: 'right') y asFloat.
	b doubleAt: 41 put: (cam instVarNamed: 'right') z asFloat.
	b doubleAt: 49 put: (cam instVarNamed: 'up') x asFloat.
	b doubleAt: 57 put: (cam instVarNamed: 'up') y asFloat.
	b doubleAt: 65 put: (cam instVarNamed: 'up') z asFloat.
	b doubleAt: 73 put: (cam instVarNamed: 'forward') x asFloat.
	b doubleAt: 81 put: (cam instVarNamed: 'forward') y asFloat.
	b doubleAt: 89 put: (cam instVarNamed: 'forward') z asFloat.
	b doubleAt: 97 put: (cam instVarNamed: 'focal') asFloat.
	b doubleAt: 105 put: (cam instVarNamed: 'cx') asFloat.
	b doubleAt: 113 put: (cam instVarNamed: 'cy') asFloat.
	b doubleAt: 121 put: 2.0.
	lc := renderer lightingConstants.
	b doubleAt: 129 put: (lc at: 1) asFloat.
	b doubleAt: 137 put: (lc at: 2) asFloat.
	b doubleAt: 145 put: (lc at: 3) asFloat.
	b doubleAt: 153 put: (lc at: 4) asFloat.
	b doubleAt: 161 put: (lc at: 5) asFloat.
	b doubleAt: 169 put: (lc at: 6) asFloat.
	b doubleAt: 177 put: (lc at: 7) asFloat.
	b doubleAt: 185 put: (lc at: 8) asFloat.
	b doubleAt: 193 put: (lc at: 9) asFloat.
	b doubleAt: 201 put: (lc at: 10) asFloat.
	b doubleAt: 209 put: (lc at: 11) asFloat.
	b unsignedLongAt: 217 put: (lc at: 12) asInteger bigEndian: false.
	b unsignedLongAt: 221 put: self w bigEndian: false.
	b unsignedLongAt: 225 put: self h bigEndian: false.
	b unsignedLongAt: 229 put: 1 bigEndian: false.
	b unsignedLongAt: 233 put: flags bigEndian: false.
	b unsignedLongAt: 237 put: n bigEndian: false.
	b unsignedLongLongAt: 241 put: (self addrOf: partBuf).
	b unsignedLongLongAt: 249 put: outPtr.
	b unsignedLongLongAt: 257 put: (self addrOf: statsBuf).
	b unsignedLongAt: 265 put: (renderer studio ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
	b unsignedLongAt: 269 put: (renderer aoActive ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
	"round 27: where the band is evaluated, per vertex (0) or per pixel (1). Classic never carries a
	 band, so the flag is only ever set for studio."
	b unsignedLongAt: 273 put: (renderer bandPerPixel ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
	"round 27: the row stride of the target, so a frame can be a panel of a wider surface"
	b unsignedLongAt: 277 put: stride bigEndian: false
]

{ #category : 'rendering' }
MK3DNativeRasterizer >> render: parts explode: amount on: c [
	"draws the parts through the library and blits the result on the canvas, like the depth path does"
	| cam r |
	cam := renderer camera.
	self canRender: parts ifNotNil: [ :why | Error signal: 'native rasteriser: ', why ].
	cam prepareFor: self w height: self h.
	renderer aoActive = aoMode ifFalse: [ meshes := IdentityDictionary new. aoMode := renderer aoActive ].
	self ensureOpen.
	self prepareTarget: c.
	self marshal: parts explode: amount.
	r := self lib frame: ctx f: (self addrOf: frameBuf).
	r = 0 ifFalse: [ Error signal: 'mkr2_frame status ', r printString ].
	drawn := statsBuf unsignedLongAt: 1 bigEndian: false.
	triangles := statsBuf unsignedLongAt: 5 bigEndian: false.
	surface
		ifNil: [ self blitOn: c ]
		ifNotNil: [ :s | s markDirty ].
	cam prepareFor: width height: height.
	^ drawn
]

{ #category : 'private' }
MK3DNativeRasterizer >> canRender: parts ifNotNil: aBlock [
	| why |
	why := self canRender: parts.
	why ifNotNil: [ aBlock value: why ].
	^ why
]

{ #category : 'private' }
MK3DNativeRasterizer >> stats [
	"drawn pixels, triangles, skipped faces, skipped parts, refused parts, status"
	^ ((1 to: 5) collect: [ :i | statsBuf unsignedLongAt: (i - 1) * 4 + 1 bigEndian: false ]) , { statsBuf longAt: 21 bigEndian: false }
]

{ #category : 'testing' }
MK3DNativeRasterizer >> project: points explode: amount [
	"the projection on its own, for the parity harness: one {x. y. depth. visible} per point"
	| xyz out3 ok n r |
	self ensureOpen.
	"the probe marshals a frame record for the camera only, so it needs the target fields set, not a
	target: nothing is drawn"
	outPtr := 0. stride := self w * 4. flags := 0. surface := nil.
	self marshal: (Array with: (MK3DPart name: 'probe' mesh: (MK3DMesh vertices: points faces: #()) at: (MKVec3 x: 0 y: 0 z: 0) color: Color white)) explode: amount.
	n := points size.
	xyz := self doublesOf: points.
	out3 := ByteArray new: n * 24.
	ok := ByteArray new: n.
	r := self lib project: (self addrOf: frameBuf) points: (self addrOf: xyz) n: n out: (self addrOf: out3) ok: (self addrOf: ok).
	r = 0 ifFalse: [ Error signal: 'mkr2_project status ', r printString ].
	^ (1 to: n) collect: [ :i |
		{ out3 doubleAt: (i - 1) * 24 + 1. out3 doubleAt: (i - 1) * 24 + 9. out3 doubleAt: (i - 1) * 24 + 17. (ok at: i) = 1 } ]
]

{ #category : 'blitting' }
MK3DNativeRasterizer >> blitOn: c [
	| f paint |
	bitmap copyFromByteArray: out.
	f := Form extent: self w @ self h depth: 32 bits: bitmap.
	samples > 1 ifTrue: [ f := f scaledToSize: width @ height ].
	paint := f asAthensPaintOn: c.
	c setPaint: paint.
	c drawShape: (0 @ 0 corner: width @ height)
]

{ #category : 'private' }
MK3DNativeRasterizer >> prepareTarget: c [
	"where this frame's pixels go. In direct mode that is the canvas surface's own memory at the
	origin, with the surface's stride, in the premultiplied BGRA order cairo keeps; cairo has to be
	flushed first, and marked dirty after, or it does not know the bytes changed underneath it. When
	the canvas does not expose a surface, or direct is off, the frame goes to its own buffer and is
	blitted."
	| s |
	surface := nil.
	outPtr := 0. stride := self w * 4. flags := 0.
	self direct ifFalse: [ outPtr := self addrOf: out. ^ self ].
	s := self surfaceOf: c.
	s ifNil: [
		"no surface to write into: fall back to the buffer and the blit, allocating it now"
		out ifNil: [ out := ByteArray new: self w * self h * 4. bitmap := Bitmap new: self w * self h ].
		outPtr := self addrOf: out. ^ self ].
	s flush.
	surface := s.
	stride := s stride.
	outPtr := (s getDataPtr asInteger + ((origin y) * stride) + ((origin x) * 4)) asInteger.
	flags := 3   "MKR2_DIRECT | MKR2_OUT_BGRA: do not clear, and write cairo's own byte order"
]

{ #category : 'private' }
MK3DNativeRasterizer >> surfaceOf: c [
	"The canvas's cairo surface, or nil when this canvas is not one (a Form canvas, a test double)."
	^ (c respondsTo: #surface) ifTrue: [ c surface ] ifFalse: [ nil ]
]
