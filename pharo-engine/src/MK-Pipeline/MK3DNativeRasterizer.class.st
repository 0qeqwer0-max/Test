"
The native half of the depth path: the same frame as MK3DRasterizer, filled in C++.

MK3DRasterizer is the reference. This class builds the scene record mkr2_frame expects and lets the
library do the per-vertex work — MK3DPart>>worldVertices:explode:, MK3DCamera>>project:,
MK3DRenderer>>shadeWord: and shade:, and the scanline fill with the depth buffer — in double
precision, then blits the result exactly the way MK3DRasterizer>>blitOn: does. The frame is drawn into
its own buffer and handed to the canvas as a cairo image surface over those very bytes, so the canvas
still does the scale, and `aa: 2` still goes through the image's own downscale on the reference path
while a translucent part is still skipped, as on the pure path.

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
	#instVars : [ 'ctx', 'out', 'frameBuf', 'partBuf', 'partCount', 'recordDirty', 'statsBuf', 'meshes', 'resolved', 'supersample', 'aoMode', 'quality', 'direct', 'origin', 'stride', 'flags', 'outPtr', 'surface' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'initialization' }
MK3DNativeRasterizer >> setUp [
	"the native path's own state: the mesh upload cache, the AO mode the upload was made for, and the
	target of the last frame"
	meshes := IdentityDictionary new. aoMode := nil. quality := nil.
	direct := true. origin := 0 @ 0. surface := nil. supersample := 1. resolved := nil.
	partBuf := nil. partCount := 0. recordDirty := true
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
	needs; the two produce the same canvas bytes at 1:1 (MK3DDirectTest). Since round 29 the scene
	asks for it and the path itself checks the canvas: canWriteDirectOn:surface: is false when the
	transform is not the identity or the frame does not fit the surface, and the frame then composites"
	self direct: aBoolean
]

{ #category : 'testing' }
MK3DNativeRasterizer >> wroteDirect [
	"did the last frame go straight into the canvas surface, or through its own buffer and a blit?"
	^ surface notNil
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
MK3DNativeRasterizer >> w [
	"the frame's pixel width: the canvas width times the supersample factor, so a supersampled frame
	is drawn larger and resolved down, exactly the shape the reference path's sample count has"
	^ width * self factor
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> h [ ^ height * self factor ]

{ #category : 'accessing' }
MK3DNativeRasterizer >> supersample [
	"round 31: frame pixels per canvas pixel. 1 unless the scene asked for more, so every scene that
	does not name the option draws the frame it drew before"
	^ supersample ifNil: [ 1 ]
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> supersample: n [
	"the scene's request, by name (nativeSupersample). Under 2 is off: one sample is the plain frame"
	supersample := (n isNil or: [ n < 2 ]) ifTrue: [ 1 ] ifFalse: [ n asInteger ]
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> factor [
	"how many frame pixels per canvas pixel"
	^ self supersample max: 1
]

{ #category : 'accessing' }
MK3DNativeRasterizer >> presentExtent [
	"the pixel size of the buffer the canvas is handed: the frame's own size, or the canvas size once a
	supersampled frame has been resolved down to it"
	^ self factor > 1 ifTrue: [ width @ height ] ifFalse: [ self w @ self h ]
]

{ #category : 'testing' }
MK3DNativeRasterizer >> available [
	^ MKRasterLib available and: [ [ MKRasterLib uniqueInstance mkr2CheckAbi. true ] on: Error do: [ :e | false ] ]
]

{ #category : 'testing' }
MK3DNativeRasterizer >> refusalFor: parts [
	"nil when this scene is inside the scope of the native path, else {part or nil. reason}: which part
	refused it and why. canRender: answers the reason alone, from the superclass."
	(samples = 1 or: [ self factor > 1 ]) ifFalse: [
		^ { nil. 'samples ', samples printString, ' is not in the native path; nativeSupersample is how a',
		  ' scene asks for it' } ].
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
		out := ByteArray new: self w * self h * 4 ].
	statsBuf := ByteArray new: 24.
	frameBuf := ByteArray new: MKRasterLayout frameSize.
	recordDirty := true
]

{ #category : 'releasing' }
MK3DNativeRasterizer >> release [
	ctx ifNil: [ ^ self ].
	self lib close: ctx.
	ctx := nil
]

{ #category : 'private' }
MK3DNativeRasterizer >> frameWords [
	"the last frame's pixels as the words the reference path's Form holds, for the parity harness. The
	composite buffer is in cairo's byte order since round 31 (B, G, R, A) and a depth 32 Form's word
	reads those bytes the other way round, so the word is assembled here. A harness accessor, not a
	render path: the canvas is what blitOn: hands cairo"
	| bm b |
	bm := Bitmap new: self w * self h.
	b := out.
	1 to: bm size do: [ :i | | o |
		o := (i - 1) * 4.
		bm at: i put: ((((b at: o + 4) << 24) bitOr: ((b at: o + 3) << 16)) bitOr: (((b at: o + 2) << 8) bitOr: (b at: o + 1))) ].
	^ bm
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
	"the mesh's buffers, uploaded once per mesh. A new upload means new addresses, so the part records
	that hold them have to be rewritten: that is what recordDirty is for"
	^ meshes at: m ifAbsentPut: [ recordDirty := true. self uploadMesh: m ]
]

{ #category : 'private' }
MK3DNativeRasterizer >> writePartRecord: p at: base [
	"the part record's constant block: the mesh pointers, the counts, the grain, the roughness, the AO
	pointer and the part's colour and explode direction. None of it changes between frames of a part
	that is already uploaded, so it is written when the record is dirty - a new mesh, a new AO mode, a
	new part count - and not again. Every offset is MKRasterLayout's, generated from
	native/mkr2_layout.json."
	| b m bufs rot g |
	b := partBuf.
	m := p mesh.
	bufs := self buffersFor: m.
	rot := p rotation.
	g := p grain.
	b unsignedLongLongAt: base + MKRasterLayout partVerts + 1 put: (self addrOf: (bufs at: 1)).
	b unsignedLongLongAt: base + MKRasterLayout partNormals + 1 put: (rot isZero ifTrue: [ self addrOf: (bufs at: 2) ] ifFalse: [ 0 ]).
	b unsignedLongLongAt: base + MKRasterLayout partColors + 1 put: (self addrOf: (bufs at: 3)).
	b unsignedLongLongAt: base + MKRasterLayout partFaceStart + 1 put: (self addrOf: (bufs at: 4)).
	b unsignedLongLongAt: base + MKRasterLayout partFaceIdx + 1 put: (self addrOf: (bufs at: 5)).
	b unsignedLongAt: base + MKRasterLayout partNverts + 1 put: m vertices size bigEndian: false.
	b unsignedLongAt: base + MKRasterLayout partNfaces + 1 put: m faces size bigEndian: false.
	b unsignedLongAt: base + MKRasterLayout partSmooth + 1 put: (rot isZero ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
	b unsignedLongAt: base + MKRasterLayout partPad0 + 1 put: 0 bigEndian: false.
	b doubleAt: base + MKRasterLayout partExplodeDir + 1 put: p explodeDir x asFloat.
	b doubleAt: base + MKRasterLayout partExplodeDir + 9 put: p explodeDir y asFloat.
	b doubleAt: base + MKRasterLayout partExplodeDir + 17 put: p explodeDir z asFloat.
	b doubleAt: base + MKRasterLayout partColor + 1 put: p color red asFloat.
	b doubleAt: base + MKRasterLayout partColor + 9 put: p color green asFloat.
	b doubleAt: base + MKRasterLayout partColor + 17 put: p color blue asFloat.
	b doubleAt: base + MKRasterLayout partAlpha + 1 put: p alpha asFloat.
	b doubleAt: base + MKRasterLayout partGrainAmp + 1 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 1) asFloat ]).
	b doubleAt: base + MKRasterLayout partGrainFu + 1 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 2) asFloat ]).
	b doubleAt: base + MKRasterLayout partGrainFv + 1 put: (g ifNil: [ 0.0 ] ifNotNil: [ (g at: 3) asFloat ]).
	b doubleAt: base + MKRasterLayout partRoughness + 1 put: p roughness asFloat.
	b unsignedLongLongAt: base + MKRasterLayout partAo + 1 put: ((renderer aoActive and: [ p ao ]) ifTrue: [ self addrOf: (bufs at: 6) ] ifFalse: [ 0 ])
]

{ #category : 'private' }
MK3DNativeRasterizer >> writePartFrame: p at: base explode: amount [
	"the part record's per-frame block: the ten doubles that move with the clock - rotation cos and
	sin, position, and the scene's explode amount. Everything else in the record is written once by
	writePartRecord:at:."
	| b rot |
	b := partBuf.
	rot := p rotation.
	b doubleAt: base + MKRasterLayout partRotCos + 1 put: rot x cos asFloat.
	b doubleAt: base + MKRasterLayout partRotCos + 9 put: rot y cos asFloat.
	b doubleAt: base + MKRasterLayout partRotCos + 17 put: rot z cos asFloat.
	b doubleAt: base + MKRasterLayout partRotSin + 1 put: rot x sin asFloat.
	b doubleAt: base + MKRasterLayout partRotSin + 9 put: rot y sin asFloat.
	b doubleAt: base + MKRasterLayout partRotSin + 17 put: rot z sin asFloat.
	b doubleAt: base + MKRasterLayout partPos + 1 put: p position x asFloat.
	b doubleAt: base + MKRasterLayout partPos + 9 put: p position y asFloat.
	b doubleAt: base + MKRasterLayout partPos + 17 put: p position z asFloat.
	b doubleAt: base + MKRasterLayout partExplodeAmount + 1 put: amount asFloat
]

{ #category : 'private' }
MK3DNativeRasterizer >> marshal: parts explode: amount [
	"the scene record: the camera the image prepared, the light, and one part each. The record is
	written once and kept: the fields that cannot change between frames - the target, the canvas, the
	modes, the light, the mesh pointers and everything else in a part that is already uploaded - are
	written when the record is dirty and not again, and a frame rewrites only the camera's sixteen
	doubles and each part's ten. recordDirty is set by anything that moves a cached address or a
	constant: a new mesh upload, an AO mode change that clears the cache, a new target or stride, a new
	canvas size, a new part count. Every offset is MKRasterLayout's."
	| b cam n lc |
	b := frameBuf.
	n := parts size.
	partCount = n ifFalse: [ partCount := n. recordDirty := true.
		partBuf := ByteArray new: MKRasterLayout partSize * (n max: 1) ].
	recordDirty ifTrue: [
		parts withIndexDo: [ :p :i | self writePartRecord: p at: (i - 1) * MKRasterLayout partSize ] ].
	parts withIndexDo: [ :p :i | self writePartFrame: p at: (i - 1) * MKRasterLayout partSize explode: amount ].
	cam := renderer camera.
	b doubleAt: MKRasterLayout frameEye + 1 put: cam eye x asFloat.
	b doubleAt: MKRasterLayout frameEye + 9 put: cam eye y asFloat.
	b doubleAt: MKRasterLayout frameEye + 17 put: cam eye z asFloat.
	b doubleAt: MKRasterLayout frameRight + 1 put: (cam instVarNamed: 'right') x asFloat.
	b doubleAt: MKRasterLayout frameRight + 9 put: (cam instVarNamed: 'right') y asFloat.
	b doubleAt: MKRasterLayout frameRight + 17 put: (cam instVarNamed: 'right') z asFloat.
	b doubleAt: MKRasterLayout frameUp + 1 put: (cam instVarNamed: 'up') x asFloat.
	b doubleAt: MKRasterLayout frameUp + 9 put: (cam instVarNamed: 'up') y asFloat.
	b doubleAt: MKRasterLayout frameUp + 17 put: (cam instVarNamed: 'up') z asFloat.
	b doubleAt: MKRasterLayout frameForward + 1 put: (cam instVarNamed: 'forward') x asFloat.
	b doubleAt: MKRasterLayout frameForward + 9 put: (cam instVarNamed: 'forward') y asFloat.
	b doubleAt: MKRasterLayout frameForward + 17 put: (cam instVarNamed: 'forward') z asFloat.
	b doubleAt: MKRasterLayout frameFocal + 1 put: (cam instVarNamed: 'focal') asFloat.
	b doubleAt: MKRasterLayout frameCx + 1 put: (cam instVarNamed: 'cx') asFloat.
	b doubleAt: MKRasterLayout frameCy + 1 put: (cam instVarNamed: 'cy') asFloat.
	recordDirty ifTrue: [
		lc := renderer lightingConstants.
		b doubleAt: MKRasterLayout frameNearZ + 1 put: 2.0.
		b doubleAt: MKRasterLayout frameLight + 1 put: (lc at: 1) asFloat.
		b doubleAt: MKRasterLayout frameLight + 9 put: (lc at: 2) asFloat.
		b doubleAt: MKRasterLayout frameLight + 17 put: (lc at: 3) asFloat.
		b doubleAt: MKRasterLayout frameFill + 1 put: (lc at: 4) asFloat.
		b doubleAt: MKRasterLayout frameFill + 9 put: (lc at: 5) asFloat.
		b doubleAt: MKRasterLayout frameFill + 17 put: (lc at: 6) asFloat.
		b doubleAt: MKRasterLayout frameAmbient + 1 put: (lc at: 7) asFloat.
		b doubleAt: MKRasterLayout frameDiffuse + 1 put: (lc at: 8) asFloat.
		b doubleAt: MKRasterLayout frameFillStrength + 1 put: (lc at: 9) asFloat.
		b doubleAt: MKRasterLayout frameRimStrength + 1 put: (lc at: 10) asFloat.
		b doubleAt: MKRasterLayout frameSpecular + 1 put: (lc at: 11) asFloat.
		b unsignedLongAt: MKRasterLayout frameShininess + 1 put: (lc at: 12) asInteger bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameWidth + 1 put: self w bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameHeight + 1 put: self h bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameSamples + 1 put: 1 bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameFlags + 1 put: flags bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameNparts + 1 put: n bigEndian: false.
		b unsignedLongLongAt: MKRasterLayout frameParts + 1 put: (self addrOf: partBuf).
		b unsignedLongLongAt: MKRasterLayout frameOut + 1 put: outPtr.
		b unsignedLongLongAt: MKRasterLayout frameStats + 1 put: (self addrOf: statsBuf).
		b unsignedLongAt: MKRasterLayout frameStudio + 1 put: (renderer studio ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
		b unsignedLongAt: MKRasterLayout frameAo + 1 put: (renderer aoActive ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
		"round 27: where the band is evaluated, per vertex (0) or per pixel (1). Classic never carries a
		 band, so the flag is only ever set for studio."
		b unsignedLongAt: MKRasterLayout frameBand + 1 put: (renderer bandPerPixel ifTrue: [ 1 ] ifFalse: [ 0 ]) bigEndian: false.
		"round 27: the row stride of the target, so a frame can be a panel of a wider surface"
		b unsignedLongAt: MKRasterLayout frameStride + 1 put: stride bigEndian: false.
		recordDirty := false ]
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
	self factor > 1 ifTrue: [ self resolveFrame ].
	drawn := statsBuf unsignedLongAt: 1 bigEndian: false.
	triangles := statsBuf unsignedLongAt: 5 bigEndian: false.
	surface
		ifNil: [ self blitOn: c ]
		ifNotNil: [ :s | s markDirty ].
	cam prepareFor: width height: height.
	^ drawn
]

{ #category : 'rendering' }
MK3DNativeRasterizer >> beginSharedFrame [
	"round 35: the shared route draws a scene in runs of the parts this path accepts, so the counters
	start at zero once per frame rather than once per library call, and the context exists before the
	first run"
	self ensureOpen.
	statsBuf atAllPut: 0
]

{ #category : 'rendering' }
MK3DNativeRasterizer >> drawParts: parts explode: amount from: first count: n depth: aFloat64Array pixels: aWordArray [
	"round 35: draw parts first .. first+n-1 of the scene into a frame this path does not own. The depth
	buffer is the caller's Float64Array of 1/z and the pixels are the caller's WordArray of ARGB words -
	the reference path's own two buffers - and neither is cleared here, so what is already drawn stays
	and the depth test decides between it and these parts. The words are written as the four bytes a
	depth 32 Form reads, alpha first, which is what MKR2_OUT_BGRA off means; no direct write, because
	the canvas is not this frame's target. Answers the pixels drawn so far in the frame."
	| cam r |
	cam := renderer camera.
	cam prepareFor: self w height: self h.
	renderer aoActive = aoMode ifFalse: [ meshes := IdentityDictionary new. aoMode := renderer aoActive ].
	self ensureOpen.
	outPtr := aWordArray tfPointerAddress asInteger.
	stride := self w * 4.
	flags := MKRasterLayout outBgra.
	surface := nil.
	self marshal: parts explode: amount.
	r := self lib
		frameInto: ctx f: (self addrOf: frameBuf)
		depth: (self addrOfDoubles: aFloat64Array) out: outPtr
		stride: stride first: first count: n.
	r = 0 ifFalse: [ Error signal: 'mkr2_frame_into status ', r printString ].
	drawn := statsBuf unsignedLongAt: 1 bigEndian: false.
	triangles := statsBuf unsignedLongAt: 5 bigEndian: false.
	cam prepareFor: width height: height.
	^ drawn
]

{ #category : 'private' }
MK3DNativeRasterizer >> addrOfDoubles: aFloat64Array [
	"the address of the first double of a Float64Array. ByteArray and WordArray answer tfPointerAddress,
	Float64Array does not, so the same two steps are taken here instead of adding a method to a base
	class: pin the object, then ask for its oop, which for an inline array is its first element"
	aFloat64Array pinInMemory.
	^ PointerUtils oopForObject: aFloat64Array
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
	"the frame buffer as a cairo image surface, painted through the canvas. The bytes the library wrote
	are the surface's own memory: no Bitmap copy, no Form, and no Form to surface conversion, so the
	only work left is the draw the canvas asked for, which is still cairo doing the scale. The pixels
	are the same by construction - the surface holds the frame's bytes, the paint is the same Athens
	pattern the Form's paint was, and the same rectangle is drawn through the same transform"
	| src e srf paint |
	src := resolved ifNil: [ out ].
	e := self presentExtent.
	srf := MKCairoLib uniqueInstance
		imageSurfaceFor: (self addrOf: src)
		w: e x
		h: e y
		pitch: e x * 4
		format: 0.
	srf initialize.
	srf markDirty.
	paint := srf asAthensPaintOn: c.
	c setPaint: paint.
	c drawShape: (0 @ 0 corner: width @ height)
]

{ #category : 'private' }
MK3DNativeRasterizer >> resolveFrame [
	"round 31: a frame drawn at the supersample factor is averaged back down to the canvas size, one
	pass in the library, and that image is what the canvas is handed"
	| e r |
	e := self presentExtent.
	resolved ifNil: [ resolved := ByteArray new: e x * e y * 4 ].
	r := self lib
		resolve: (self addrOf: out) sw: self w sh: self h
		dst: (self addrOf: resolved) dw: e x dh: e y
		n: self factor.
	r = 0 ifFalse: [ Error signal: 'mkr2_resolve status ', r printString ]
]

{ #category : 'private' }
MK3DNativeRasterizer >> prepareTarget: c [
	"where this frame's pixels go. In direct mode that is the canvas surface's own memory at the
	origin, with the surface's stride, in the premultiplied BGRA order cairo keeps; cairo has to be
	flushed first, and marked dirty after, or it does not know the bytes changed underneath it. When
	the canvas does not expose a surface, when the canvas transform is not the identity or when the
	frame does not fit the surface at the origin, the frame goes to its own buffer and is blitted.
	Round 29 asks for the direct write from the scene template, so this check is what decides: the
	direct write lands at the surface origin in surface pixels and ignores the canvas transform, which
	is exactly the composite's result only when that transform is the identity and the frame's box
	is inside the surface. MKSpecRenderJob draws at 960x540 through a 0.5 scale, so those frames
	composite; at 1920x1080 the transform is the identity and they do not."
	| s |
	recordDirty := true.
	surface := nil.
	outPtr := 0. stride := self w * 4. flags := 0.
	self direct ifTrue: [
		s := self surfaceOf: c.
		s ifNotNil: [ :srf |
			(self canWriteDirectOn: c surface: srf)
				ifTrue: [
					srf flush.
					surface := srf.
					stride := srf stride.
					outPtr := (srf getDataPtr asInteger + ((origin y) * stride) + ((origin x) * 4)) asInteger.
					flags := MKRasterLayout outBgra bitOr: MKRasterLayout directFlag.
					^ self ] ] ].
	"no usable surface, or a transform or size the direct write cannot honour: composite instead"
	"round 31: the buffer is written in cairo's order too, so blitOn: can hand cairo these very bytes.
	 The direct write already writes that order into the surface, and MK3DDirectTest holds the two to
	 the same canvas, so the composite buffer's order is the one the surface would have had"
	flags := MKRasterLayout outBgra.
	out ifNil: [ out := ByteArray new: self w * self h * 4 ].
	outPtr := self addrOf: out
]

{ #category : 'private' }
MK3DNativeRasterizer >> canWriteDirectOn: c surface: s [
	"may this frame be written straight into the canvas surface? Only when it would land where the
	composite would put it: a 1:1 transform, and a frame whose box fits the surface at the origin.
	One sample, because the composite path is what scales an aa frame down."
	| t |
	self factor = 1 ifFalse: [ ^ false ].
	t := c pathTransform.
	t isIdentity ifFalse: [ ^ false ].
	^ (origin x + self w) <= s width and: [ (origin y + self h) <= s height ]
]

{ #category : 'private' }
MK3DNativeRasterizer >> surfaceOf: c [
	"The canvas's cairo surface, or nil when this canvas is not one (a Form canvas, a test double)."
	^ (c respondsTo: #surface) ifTrue: [ c surface ] ifFalse: [ nil ]
]
