"
The pure path's flat fill: a part whose rotation is not zero.

MK3DRasterizer>>raster:explode: has two shading routes. An unrotated part is shaded per vertex from
the mesh's smooth normals; a rotated part cannot be, because those normals live in model space, so it
takes the flat route: one colour for the whole face, from MK3DRenderer>>shade:.

The flat route handed MK3DRasterizer>>fan: one colour word for a face with n corners, and fan: walks
2 to: words size - 1 to build the fan, so with a single word the loop never ran: every face of every
rotated part was skipped and a rotated part drew nothing at all in the pure path. The native path
refuses rotated parts (MK3DNativeRasterizer>>canRender:), so the part did not fall back to another
path either: it disappeared from the frame.

What these tests hold: a rotated part covers pixels, it covers exactly the pixels the same geometry
covers with the rotation baked into the mesh, and the fan fills two triangles per visible quad.
"
Class {
	#name : 'MK3DRotatedTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DRotatedTest >> rotation [
	^ MKVec3 x: 0.4 y: -0.7 z: 1.1
]

{ #category : 'helpers' }
MK3DRotatedTest >> boxMesh [
	^ MK3DMesh boxW: 100 h: 60 d: 40
]

{ #category : 'helpers' }
MK3DRotatedTest >> color [
	^ Color r: 0.62 g: 0.55 b: 0.47
]

{ #category : 'helpers' }
MK3DRotatedTest >> render: parts [
	"the pure path's frame, and the rasteriser that filled it: {bits. rasteriser}"
	| rend nc rast |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 420 fov: 38) width: 320 height: 240.
	nc := MKNCanvas width: 320 height: 240.
	rast := MK3DRasterizer renderer: rend width: 320 height: 240 samples: 1.
	nc draw: [ :c | rast render: parts explode: 0 on: c ].
	^ { (rast instVarNamed: 'bits') copy. rast }
]

{ #category : 'helpers' }
MK3DRotatedTest >> covered: bits [
	"how many words of the frame hold a pixel"
	| n |
	n := 0.
	1 to: bits size do: [ :i | (bits at: i) = 0 ifFalse: [ n := n + 1 ] ].
	^ n
]

{ #category : 'tests' }
MK3DRotatedTest >> testARotatedPartCoversPixels [
	"the bug itself: before the fix this frame was empty, drawn = 0 and triangles = 0"
	| part frame bits rast |
	part := MK3DPart name: 'turned' mesh: self boxMesh at: MKVec3 zero color: self color.
	part rotation: self rotation.
	frame := self render: (Array with: part).
	bits := frame first. rast := frame second.
	self assert: rast drawn > 0 description: 'a rotated part drew nothing in the pure path'.
	self assert: (self covered: bits) = rast drawn
		description: 'the frame holds ', (self covered: bits) printString, ' pixels but the rasteriser counted ', rast drawn printString.
	self assert: rast triangles = 6
		description: 'a box has three visible quads, two triangles each; the fan filled ', rast triangles printString
]

{ #category : 'tests' }
MK3DRotatedTest >> testARotatedPartCoversTheSamePixelsAsItsBakedTwin [
	"the same geometry with the rotation moved into the mesh: it has to land on the same pixels. The
	rotated part goes through the flat route and the baked twin through the smooth one, so the colours
	differ; the coverage cannot, because the depth test does not depend on the colour."
	| mesh turned twin a b na nb differing |
	mesh := self boxMesh.
	turned := MK3DPart name: 'turned' mesh: mesh at: MKVec3 zero color: self color.
	turned rotation: self rotation.
	twin := MK3DPart name: 'baked'
		mesh: (MK3DMesh vertices: (mesh vertices collect: [ :v | v rotatedBy: self rotation ]) faces: mesh faces)
		at: MKVec3 zero
		color: self color.
	a := (self render: (Array with: turned)) first.
	b := (self render: (Array with: twin)) first.
	na := self covered: a. nb := self covered: b.
	differing := 0.
	1 to: a size do: [ :i |
		((a at: i) = 0) = ((b at: i) = 0) ifFalse: [ differing := differing + 1 ] ].
	self assert: na > 0 description: 'the rotated part drew nothing, so there is nothing to compare'.
	self assert: na = nb
		description: 'the rotated part covers ', na printString, ' pixels and its baked twin ', nb printString.
	self assert: differing = 0
		description: differing printString, ' pixels are covered by one and not the other'
]

{ #category : 'tests' }
MK3DRotatedTest >> testTheUnrotatedPartIsUnchangedByTheFix [
	"the smooth route is the one the goldens are made of: an unrotated box still fills exactly the six
	triangles of its three visible quads, through fanWords: and not through the flat route"
	| part frame rast |
	part := MK3DPart name: 'flat on' mesh: self boxMesh at: MKVec3 zero color: self color.
	frame := self render: (Array with: part).
	rast := frame second.
	self assert: rast triangles = 6.
	self assert: (self covered: frame first) = rast drawn
]
