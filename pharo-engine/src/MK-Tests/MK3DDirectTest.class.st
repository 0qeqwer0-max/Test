"
The acceptance tests for the round 27 direct write.

Round 25's native path filled a ByteArray, that became a Bitmap, and Athens drew it on the canvas:
three passes over 8 MB per 1080p frame, one of them a full-surface composite. Round 27 has the
library write the drawn pixels straight into the canvas surface's own memory, which is one pass and
no composite.

What these tests hold: the canvas ends up byte for byte what the blit path put there, the pure path
still agrees with the native one, a panel written at an offset lands at that offset and leaves the
rest of the surface alone, and the blit is still reachable.
"
Class {
	#name : 'MK3DDirectTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DDirectTest >> parts [
	| a b |
	a := MK3DPart name: 'sphere' mesh: (MK3DMesh sphereR: 50 sides: 48 rings: 24) at: (MKVec3 x: -35 y: 0 z: 0) color: (Color r: 0.62 g: 0.63 b: 0.66).
	a roughness: 0.2.
	b := MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 34 from: -50 to: 50 sides: 24) at: (MKVec3 x: 60 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	b roughness: 0.7.
	^ Array with: a with: b
]

{ #category : 'helpers' }
MK3DDirectTest >> rendererFor: w h: h [
	| rend |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 400 fov: 38) width: w height: h.
	rend shading: #studio. rend band: #pixel. rend ao: true.
	^ rend
]

{ #category : 'helpers' }
MK3DDirectTest >> canvasBytes: aCanvas width: w height: h [
	"the whole surface, in cairo's premultiplied BGRA order"
	| ba |
	ba := ByteArray new: w * h * 4.
	LibC uniqueInstance memCopy: aCanvas surface getDataPtr to: ba size: ba size.
	^ ba
]

{ #category : 'helpers' }
MK3DDirectTest >> differing: a with: b [
	| d |
	d := 0.
	1 to: a size do: [ :i | (a at: i) = (b at: i) ifFalse: [ d := d + 1 ] ].
	^ d
]

{ #category : 'switch' }
MK3DDirectTest >> testTheDirectWriteIsItsOwnSwitch [
	| nat |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	nat := MK3DNativeRasterizer renderer: (self rendererFor: 200 h: 150) width: 200 height: 150 samples: 1.
	self assert: nat direct description: 'the direct write is the default'.
	nat direct: false.
	self deny: nat direct
]

{ #category : 'parity' }
MK3DDirectTest >> testDirectWritePutsTheSameBytesOnTheCanvasAsTheBlit [
	"the whole point: the frame the user sees has to be identical, not merely similar, whichever pass
	put it there"
	| parts w h a b rend nc1 nc2 nat1 nat2 ba1 ba2 diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	parts := self parts.
	w := 320. h := 240.
	rend := self rendererFor: w h: h.
	nc1 := MKNCanvas width: w height: h.
	nc2 := MKNCanvas width: w height: h.
	nat1 := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	nat2 := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	nat1 direct: true.
	nat2 direct: false.
	nat1 canRender: parts ifNotNil: [ :why | self fail: why ].
	nc1 draw: [ :c | nat1 render: parts explode: 0 on: c ].
	nc2 draw: [ :c | nat2 render: parts explode: 0 on: c ].
	ba1 := self canvasBytes: nc1 width: w height: h.
	ba2 := self canvasBytes: nc2 width: w height: h.
	self assert: nat1 drawn = nat2 drawn description: 'the two passes drew a different number of pixels'.
	self assert: nat1 drawn > 5000 description: 'a comparison on an empty canvas proves nothing'.
	diff := self differing: ba1 with: ba2.
	self assert: diff = 0 description: diff printString, ' of ', ba1 size printString, ' canvas bytes differ'
]

{ #category : 'parity' }
MK3DDirectTest >> testDirectWriteStillAgreesWithThePurePath [
	| parts w h rend nc1 nc2 rast nat ba1 ba2 diff |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	parts := self parts.
	w := 320. h := 240.
	rend := self rendererFor: w h: h.
	nc1 := MKNCanvas width: w height: h.
	nc2 := MKNCanvas width: w height: h.
	rast := MK3DRasterizer renderer: rend width: w height: h samples: 1.
	nat := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: why ].
	nc1 draw: [ :c | rast render: parts explode: 0 on: c ].
	nc2 draw: [ :c | nat render: parts explode: 0 on: c ].
	ba1 := self canvasBytes: nc1 width: w height: h.
	ba2 := self canvasBytes: nc2 width: w height: h.
	diff := self differing: ba1 with: ba2.
	self assert: diff = 0 description: diff printString, ' of ', ba1 size printString, ' canvas bytes differ between the pure path and the direct native write'
]

{ #category : 'panel' }
MK3DDirectTest >> testAPanelWrittenAtAnOriginLandsThereAndLeavesTheRestAlone [
	"the split screen case: a 200 x 150 frame at (300, 40) on a 640 x 240 canvas has to land exactly
	there, with the canvas's own content untouched everywhere else"
	| parts w h cw ch rend nc nat whole blank ba got expected diff outside |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	parts := self parts.
	w := 200. h := 150. cw := 640. ch := 240.
	rend := self rendererFor: w h: h.
	nc := MKNCanvas width: cw height: ch.
	nat := MK3DNativeRasterizer renderer: rend width: w height: h samples: 1.
	nat canRender: parts ifNotNil: [ :why | self fail: why ].
	"a background the frame must not touch"
	nc draw: [ :c | nc rect: (0 @ 0 corner: cw @ ch) color: (Color r: 0.2 g: 0.1 b: 0.05) on: c ].
	blank := self canvasBytes: nc width: cw height: ch.
	nat origin: 300 @ 40.
	nc draw: [ :c | nat render: parts explode: 0 on: c ].
	got := self canvasBytes: nc width: cw height: ch.
	"the same frame on its own canvas"
	whole := MKNCanvas width: w height: h.
	nat origin: 0 @ 0.
	whole draw: [ :c | nat render: parts explode: 0 on: c ].
	expected := self canvasBytes: whole width: w height: h.
	diff := 0. outside := 0.
	0 to: h - 1 do: [ :y | 0 to: w - 1 do: [ :x | | src dst |
		src := ((y * w) + x) * 4.
		dst := (((y + 40) * cw) + (x + 300)) * 4.
		"only the pixels the frame actually drew: everywhere else the panel canvas keeps its own
		 background, which is the behaviour being tested"
		(expected at: src + 4) = 255 ifTrue: [
			1 to: 4 do: [ :k | (got at: dst + k) = (expected at: src + k) ifFalse: [ diff := diff + 1 ] ] ] ] ].
	self assert: diff = 0 description: diff printString, ' channel bytes of the panel landed wrong'.
	"everything outside the panel's box has to be the background still"
	0 to: ch - 1 do: [ :y | 0 to: cw - 1 do: [ :x |
		((y >= 40 and: [ y < 190 ]) and: [ x >= 300 and: [ x < 500 ] ]) ifFalse: [
			((got at: ((y * cw) + x) * 4 + 1) = (blank at: ((y * cw) + x) * 4 + 1)
				and: [ (got at: ((y * cw) + x) * 4 + 2) = (blank at: ((y * cw) + x) * 4 + 2) ])
				ifFalse: [ outside := outside + 1 ] ] ] ].
	self assert: outside = 0 description: outside printString, ' pixels outside the panel changed'
]
