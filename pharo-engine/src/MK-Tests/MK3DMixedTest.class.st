"
The per part route: the parts the native path accepts drawn by it, the parts it refuses drawn by the
reference path, into one frame and one depth buffer.

Round 34 measured the cost of the per scene fallback: one rotated ring on a 119,828 triangle scene sent
the whole scene to the reference path, 566 ms a frame against 26 ms, 21x, for a refusal that was about
one part. These tests hold the two things that make the per part answer safe to ship:

  the frame does not move. The mixed route must draw the frame the reference path alone draws, byte for
  byte, at both canvas sizes, on a scene with a rotated part and on a scene with a textured part;

  the route is only taken when it can help. A refusal that names no part (a sample count, a quality
  key) and a scene where every part is refused stay on the reference path, because there the mix would
  be the reference path's frame with extra steps.

The canvas is compared, not the rasterisers' own buffers: the template composites into a canvas, and
that is where a difference would show.
"
Class {
	#name : 'MK3DMixedTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DMixedTest >> scene3D: aDictionary [
	"a depth scene of the procedural camera model, with the given keys on top"
	| sc |
	sc := OrderedDictionary new.
	sc at: 'kind' put: 'scene3D'.
	sc at: 'seconds' put: 1.
	sc at: 'model' put: 'camera'.
	sc at: 'renderer' put: 'depth'.
	aDictionary keysAndValuesDo: [ :k :v | sc at: k put: v ].
	^ MK3DSceneTemplate spec: MKVideoSpec new scene: sc
]

{ #category : 'helpers' }
MK3DMixedTest >> requireNative [
	MK3DNativeRasterizer new available ifFalse: [ self skip ]
]

{ #category : 'helpers' }
MK3DMixedTest >> box [
	^ MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 60 d: 40) at: MKVec3 zero color: (Color r: 0.62 g: 0.55 b: 0.47)
]

{ #category : 'helpers' }
MK3DMixedTest >> rotatedRing [
	"a part the native path refuses: the flat path shades it, and the native path cannot match that"
	| p |
	p := MK3DPart name: 'ring' mesh: (MK3DMesh torusR: 70 r: 12 sides: 40 rings: 20)
		at: (MKVec3 x: 30 y: 10 z: 40) color: (Color r: 0.5 g: 0.6 b: 0.7).
	p rotation: (MKVec3 x: 0.4 y: -0.7 z: 1.1).
	^ p
]

{ #category : 'helpers' }
MK3DMixedTest >> texturedDisc [
	"a part the native path refuses for its texture, and one that is in front of the box so the textured
	fill actually writes pixels: a box with texture coordinates over the round 34 gauge map"
	| m |
	m := MK3DMesh boxW: 120 h: 90 d: 60.
	m uvs: (m vertices collect: [ :v | { (v x / 120.0) + 0.5. (v y / 90.0) + 0.5 } ]).
	m texture: (MK3DTexture prefix: (MKNativeLibrary engineRoot / 'examples' / 'round34' / 'tex' / 'gauge') fullName levels: 6).
	^ MK3DPart name: 'plate' mesh: m at: (MKVec3 x: 0 y: 0 z: 120) color: (Color r: 0.72 g: 0.73 b: 0.75)
]

{ #category : 'helpers' }
MK3DMixedTest >> canvasBytes: aCanvas width: w height: h [
	| ba |
	ba := ByteArray new: w * h * 4.
	LibC uniqueInstance memCopy: aCanvas surface getDataPtr to: ba size: ba size.
	^ ba
]

{ #category : 'helpers' }
MK3DMixedTest >> render: aTemplate parts: parts width: w height: h [
	| nc |
	nc := MKNCanvas width: w height: h.
	nc draw: [ :c | c pathTransform restoreAfter: [
		c pathTransform scaleX: w / 1920.0 Y: h / 1080.0.
		aTemplate render3D: parts explode: 0 on: c ] ].
	^ self canvasBytes: nc width: w height: h
]

{ #category : 'helpers' }
MK3DMixedTest >> differing: a with: b [
	| d |
	d := 0.
	1 to: a size do: [ :i | (a at: i) = (b at: i) ifFalse: [ d := d + 1 ] ].
	^ d
]

{ #category : 'helpers' }
MK3DMixedTest >> assertSameFrame: aTemplate parts: parts [
	"the mixed route against the reference path, at both canvas sizes, on the same scene"
	| a b |
	aTemplate pathClass: MK3DMixedRasterizer.
	a := self render: aTemplate parts: parts width: 1920 height: 1080.
	b := self render: aTemplate parts: parts width: 960 height: 540.
	aTemplate pathClass: MK3DRasterizer.
	self assert: (self differing: a with: (self render: aTemplate parts: parts width: 1920 height: 1080)) = 0
		description: 'the mixed frame is not the reference frame at 1920x1080'.
	self assert: (self differing: b with: (self render: aTemplate parts: parts width: 960 height: 540)) = 0
		description: 'the mixed frame is not the reference frame at 960x540'
]

{ #category : 'choosing' }
MK3DMixedTest >> testTheMixedRouteIsChosenWhenTheNativePathRefusesOnePart [
	| tmpl sel rast |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	sel := tmpl pathSelectionFor: (Array with: self box with: self rotatedRing).
	self assert: sel pathName = #mixed description: 'the automatic choice did not take the per part route'.
	self assert: sel fallback.
	self assert: sel part = 'ring'.
	self assert: (tmpl pathReport includesSubstring: 'drew with mixed').
	self render: tmpl parts: (Array with: self box with: self rotatedRing) width: 640 height: 360.
	rast := tmpl rasterizer.
	self assert: rast nativeParts asArray equals: #('box').
	self assert: rast referenceParts asArray equals: #('ring')
]

{ #category : 'choosing' }
MK3DMixedTest >> testASceneRefusedForItsSampleCountStaysOnTheReferencePath [
	"a sample count is not a part: splitting it would draw the reference path's frame with extra steps"
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'aa' put: 2; yourself).
	sel := tmpl pathSelectionFor: (Array with: self box with: self rotatedRing).
	self assert: sel pathName = #pure.
	self assert: sel part isNil
]

{ #category : 'choosing' }
MK3DMixedTest >> testASceneWhereEveryPartIsRefusedStaysOnTheReferencePath [
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	sel := tmpl pathSelectionFor: (Array with: self rotatedRing).
	self assert: sel pathName = #pure description: 'a scene with nothing to mix has to stay on the reference path'
]

{ #category : 'choosing' }
MK3DMixedTest >> testASceneTheNativePathAcceptsIsNotMixed [
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	sel := tmpl pathSelectionFor: (Array with: self box).
	self assert: sel pathName = #native description: 'the whole scene is in the native path; nothing to mix'
]

{ #category : 'pixels' }
MK3DMixedTest >> testAMixedFrameIsTheReferenceFrameWithARotatedPart [
	| tmpl parts |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	parts := Array with: self box with: self rotatedRing.
	self assertSameFrame: tmpl parts: parts
]

{ #category : 'pixels' }
MK3DMixedTest >> testAMixedFrameIsTheReferenceFrameWithATexturedPart [
	"the textured part is in front of the box, so the reference path's textured fill writes the pixels
	and the comparison covers them, not just the depth test"
	| tmpl parts |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	parts := Array with: self box with: self texturedDisc.
	self assertSameFrame: tmpl parts: parts
]

{ #category : 'pixels' }
MK3DMixedTest >> testTheRefusedPartGoesToTheReferencePathAndTheRestToTheNativePath [
	| tmpl parts rast |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	parts := Array with: self box with: self rotatedRing.
	tmpl pathSelectionFor: parts.
	rast := tmpl rasterizer.
	self render: tmpl parts: parts width: 640 height: 360.
	self assert: rast nativeTriangles > 0 description: 'the native path drew nothing'.
	self assert: rast referenceTriangles > 0 description: 'the reference path drew nothing'.
	self assert: rast drawn = (rast nativeDrawn + rast referenceDrawn)
		description: 'the frame is the pixels the two paths drew, no more and no less'
]

{ #category : 'pixels' }
MK3DMixedTest >> testTheMixedRouteKeepsTheDepthOrderOfTheScene [
	"the parts are drawn in scene order, so a refused part in front of an accepted one hides it exactly
	as it does when the reference path draws both. Two orders of the same two parts have to give the
	two different frames the reference path gives"
	| tmpl front back a b c |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	front := self rotatedRing.
	back := self box.
	tmpl pathClass: MK3DMixedRasterizer.
	a := self render: tmpl parts: (Array with: back with: front) width: 640 height: 360.
	tmpl pathClass: MK3DRasterizer.
	b := self render: tmpl parts: (Array with: back with: front) width: 640 height: 360.
	self assert: (self differing: a with: b) = 0.
	tmpl pathClass: MK3DMixedRasterizer.
	a := self render: tmpl parts: (Array with: front with: back) width: 640 height: 360.
	tmpl pathClass: MK3DRasterizer.
	c := self render: tmpl parts: (Array with: front with: back) width: 640 height: 360.
	self assert: (self differing: a with: c) = 0
]
