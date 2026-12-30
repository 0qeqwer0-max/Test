Class {
	#name : 'MK3DMixedRasterizer',
	#superclass : 'MK3DRasterPath',
	#instVars : [ 'native', 'reference', 'nativeParts', 'referenceParts' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'initialization' }
MK3DMixedRasterizer >> setUp [
	"the two paths this one drives, built the way the scene template builds a path: same renderer, same
	size, same sample count. The native path is asked per part which parts it accepts; the reference
	path draws the rest and owns the frame's buffers"
	native := MK3DNativeRasterizer renderer: renderer width: width height: height samples: samples.
	reference := MK3DRasterizer renderer: renderer width: width height: height samples: samples.
	nativeParts := OrderedCollection new.
	referenceParts := OrderedCollection new
]

{ #category : 'testing' }
MK3DMixedRasterizer >> pathName [ ^ #mixed ]

{ #category : 'accessing' }
MK3DMixedRasterizer >> quality: aDictionary [
	"the per pixel keys belong to the reference path; the native path refuses a scene that asks for one,
	and this route refuses it with the native path's reason"
	native quality: aDictionary.
	reference quality: aDictionary
]

{ #category : 'accessing' }
MK3DMixedRasterizer >> supersample: n [
	"supersampling is a frame size, not a part: the native path is the only one that can draw it, and
	this route refuses a supersampled frame in refusalFor:"
	native supersample: n
]

{ #category : 'testing' }
MK3DMixedRasterizer >> refusalFor: parts [
	"nil when the native path refuses some parts and accepts others: it draws the parts it accepts, the
	reference path draws the refused ones, and the two fill one frame. A refusal that names no part is a
	property of the whole scene - a sample count, a quality key, a library that is not built - and this
	route refuses it too rather than draw the reference path's frame with extra steps. A scene with
	nothing accepted is refused for the same reason: there would be nothing to mix."
	| r accepted |
	samples = 1 ifFalse: [ ^ { nil. 'samples ', samples printString, ' is not in the mixed route' } ].
	native factor > 1 ifTrue: [ ^ { nil. 'a supersampled frame is not in the mixed route' } ].
	native available ifFalse: [ ^ { nil. 'libmkraster is not built or does not answer the round 25 ABI' } ].
	r := native refusalFor: parts.
	r ifNil: [ ^ { nil. 'the native path draws the whole scene; there is nothing to mix' } ].
	(r at: 1) ifNil: [ ^ { nil. (r at: 2) } ].
	accepted := parts count: [ :p | (native refusalFor: (Array with: p)) isNil ].
	accepted = 0 ifTrue: [ ^ { nil. 'the native path refuses every part of the scene' } ].
	^ nil
]

{ #category : 'rendering' }
MK3DMixedRasterizer >> render: parts explode: amount on: c [
	"one frame, one depth buffer: the parts are drawn in scene order and each one goes to the path that
	can draw it, so occlusion between a part the native path drew and a part the reference path drew is
	decided by the same comparison, at the same moment, as when the reference path draws everything"
	| accepted i n |
	accepted := parts collect: [ :p | (native refusalFor: (Array with: p)) isNil ].
	nativeParts := OrderedCollection new.
	referenceParts := OrderedCollection new.
	reference beginFrame.
	native beginSharedFrame.
	i := 1. n := parts size.
	[ i <= n ] whileTrue: [
		(accepted at: i)
			ifTrue: [ | j |
				j := i.
				[ j < n and: [ accepted at: j + 1 ] ] whileTrue: [ j := j + 1 ].
				native
					drawParts: parts explode: amount
					from: i - 1 count: j - i + 1
					depth: reference depth pixels: reference bits.
				1 to: j - i + 1 do: [ :k | nativeParts add: (parts at: i + k - 1) name ].
				i := j + 1 ]
			ifFalse: [
				reference raster: (parts at: i) explode: amount.
				referenceParts add: (parts at: i) name.
				i := i + 1 ] ].
	reference blitOn: c.
	reference endFrame.
	"the native path counts the pixels of the whole frame, not of one run, so it is read once at the
	end rather than summed over the runs"
	drawn := native drawn + reference drawn.
	triangles := native triangles + reference triangles.
	^ drawn
]

{ #category : 'accessing' }
MK3DMixedRasterizer >> nativeParts [
	"the parts of the last frame the native path drew, in scene order"
	^ nativeParts
]

{ #category : 'accessing' }
MK3DMixedRasterizer >> referenceParts [
	"the parts of the last frame the reference path drew, in scene order"
	^ referenceParts
]

{ #category : 'accessing' }
MK3DMixedRasterizer >> nativeTriangles [ ^ native triangles ]

{ #category : 'accessing' }
MK3DMixedRasterizer >> referenceTriangles [ ^ reference triangles ]

{ #category : 'accessing' }
MK3DMixedRasterizer >> nativeDrawn [ ^ native drawn ]

{ #category : 'accessing' }
MK3DMixedRasterizer >> referenceDrawn [ ^ reference drawn ]
