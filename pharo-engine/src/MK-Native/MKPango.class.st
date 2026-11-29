"
Pango text rendering to a Form (used for Arabic and monospace text).
"
Class {
	#name : 'MKPango',
	#superclass : 'Object',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'building' }
MKPango class >> form: str font: fontStr rgb: rgb width: mw [ | cs surf cr lay b1 b2 w h s2 c2 l2 data stride bytes bm |
	cs := MKCairoLib uniqueInstance.
	surf := cs surfaceFmt: 0 w: 8 h: 8. cr := cs ctx: surf.
	lay := self layoutOn: cr str: str font: fontStr width: mw.
	b1 := ByteArray new: 4. b2 := ByteArray new: 4.
	MKPangoLib uniqueInstance sizeOf: lay w: b1 h: b2.
	w := (b1 signedLongAt: 1) + 20. h := (b2 signedLongAt: 1) + 10.
	cs destroyCtx: cr. cs destroySurf: surf.
	s2 := cs surfaceFmt: 0 w: w h: h. c2 := cs ctx: s2.
	l2 := self layoutOn: c2 str: str font: fontStr width: w - 20. cs moveCtx: c2 x: 10.0 y: 5.0.
	cs rgbaCtx: c2 r: (rgb at: 1) g: (rgb at: 2) b: (rgb at: 3) a: 1.0.
	"move to origin offset 4,4 is skipped; padding added to size"
	MKPangoCairoLib uniqueInstance show: l2 ctx: c2.
	cs flush: s2.
	data := cs dataOf: s2. stride := cs strideOf: s2.
	bytes := ByteArray new: stride * h.
	LibC memCopy: data to: bytes size: stride * h.
	1 to: bytes size by: 4 do: [:i | | t | t := bytes at: i. bytes at: i put: (bytes at: i + 3). bytes at: i + 3 put: t. t := bytes at: i + 1. bytes at: i + 1 put: (bytes at: i + 2). bytes at: i + 2 put: t ].
	bm := Bitmap new: (stride * h) // 4.
	bm copyFromByteArray: bytes.
	cs destroyCtx: c2. cs destroySurf: s2.
	^ Form extent: (stride // 4)@h depth: 32 bits: bm
]

{ #category : 'building' }
MKPango class >> layoutOn: cr str: str font: fontStr width: mw [ | lay desc |
	lay := MKPangoCairoLib uniqueInstance newLayout: cr.
	desc := MKPangoLib uniqueInstance fontDesc: fontStr.
	MKPangoLib uniqueInstance setFont: lay desc: desc.
	MKPangoLib uniqueInstance setText: lay text: (str utf8Encoded, #(0) asByteArray) len: -1.
	MKPangoLib uniqueInstance setWidth: lay w: mw * 1024.
	MKPangoLib uniqueInstance setAlign: lay a: 0.
	MKPangoLib uniqueInstance setSpacing: lay s: 0.
	^ lay
]
