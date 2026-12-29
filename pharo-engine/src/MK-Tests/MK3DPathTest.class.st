"
The acceptance tests for the rasteriser path protocol and the automatic choice.

The depth path has two implementations of the same frame: MK3DRasterizer (the reference, in Pharo) and
MK3DNativeRasterizer (the same frame through libmkraster). Until this round the scene template named
the reference in code, so the native path existed and nothing used it. These tests hold the three
things that make the wiring safe:

  the two paths answer one protocol, so a scene can ask instead of naming a class,
  a refusal becomes the next path rather than an error, and strict mode still raises,
  and the frame does not move: the automatic choice and the forced reference draw the same bytes.

The last one is the point. A path abstraction that changes the output is a regression dressed as a
refactor, so the tests compare canvas bytes through the template itself, not the rasterisers' own
buffers - the template composites into a canvas, and that is where a path difference would show.

Two kinds of scene appear below. A hand built parts list (an unrotated box and a grain cylinder) is a
scene the native path accepts. The procedural camera model is not: three of its parts carry a rotation,
so the automatic choice falls back to the reference and says which part did it.
"
Class {
	#name : 'MK3DPathTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MK3DPathTest >> scene3D: aDictionary [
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

{ #category: 'helpers' }
MK3DPathTest >> boxAndGrip [
	"two unrotated, untextured parts: a scene every path can draw"
	| a b |
	a := MK3DPart name: 'box' mesh: (MK3DMesh boxW: 100 h: 60 d: 40) at: MKVec3 zero color: (Color r: 0.62 g: 0.55 b: 0.47).
	b := MK3DPart name: 'grip' mesh: (MK3DMesh cylinderR: 40 from: -60 to: 60 sides: 24) at: (MKVec3 x: 30 y: 0 z: 0) color: (Color r: 0.5 g: 0.5 b: 0.55).
	b grain: { 0.10. 2.5. 2.5 }.
	^ Array with: a with: b
]

{ #category : 'helpers' }
MK3DPathTest >> requireNative [
	MK3DNativeRasterizer new available ifFalse: [ self skip ]
]

{ #category : 'helpers' }
MK3DPathTest >> canvasBytes: aCanvas width: w height: h [
	| ba |
	ba := ByteArray new: w * h * 4.
	LibC uniqueInstance memCopy: aCanvas surface getDataPtr to: ba size: ba size.
	^ ba
]

{ #category : 'helpers' }
MK3DPathTest >> render: aTemplate parts: parts [
	| nc |
	nc := MKNCanvas width: 1920 height: 1080.
	nc draw: [ :c | aTemplate render3D: parts explode: 0 on: c ].
	^ self canvasBytes: nc width: 1920 height: 1080
]

{ #category : 'helpers' }
MK3DPathTest >> differing: a with: b [
	| d |
	d := 0.
	1 to: a size do: [ :i | (a at: i) = (b at: i) ifFalse: [ d := d + 1 ] ].
	^ d
]

{ #category : 'protocol' }
MK3DPathTest >> testBothPathsAnswerOneProtocol [
	"a scene asks a path for the render, the refusal, the quality keys and the report, and reads what it
	did; both paths have to answer all of it, and be built the same way"
	| selectors rend |
	selectors := #(render:explode:on: canRender: refusalFor: quality: directWrite: supersample: pathName available
		width height samples drawn triangles renderer).
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 400 fov: 38) width: 40 height: 30.
	{ MK3DRasterizer. MK3DNativeRasterizer. MK3DMixedRasterizer } do: [ :cls |
		self assert: (cls includesBehavior: MK3DRasterPath) description: cls name, ' is not a rasteriser path'.
		selectors do: [ :s |
			self assert: (cls canUnderstand: s) description: cls name, ' does not answer ', s ].
		self assert: ((cls renderer: rend width: 40 height: 30 samples: 1) isKindOf: cls).
		self assert: (cls renderer: rend width: 40 height: 30 samples: 1) samples = 1 ]
]

{ #category : 'protocol' }
MK3DPathTest >> testTheReferencePathRefusesNothingAndEachPathNamesItself [
	| rend parts pure |
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 400 fov: 38) width: 200 height: 150.
	parts := self boxAndGrip.
	pure := MK3DRasterizer renderer: rend width: 200 height: 150 samples: 1.
	self assert: pure pathName = #pure.
	self assert: (MK3DNativeRasterizer renderer: rend width: 200 height: 150 samples: 1) pathName = #native.
	self assert: (pure refusalFor: parts) isNil description: 'the reference path refuses nothing'.
	self assert: (pure canRender: parts) isNil.
	self assert: ((MK3DRasterizer renderer: rend width: 200 height: 150 samples: 4) refusalFor: parts) isNil
		description: 'the reference path is the supersampling path, so a sample count cannot refuse it'
]

{ #category : 'choosing' }
MK3DPathTest >> testAProjectDefaultIsWhatASceneInherits [
	| spec dict inherited overridden |
	self requireNative.
	spec := MKVideoSpec new.
	spec path: 'pure'.
	spec aa: 2.
	dict := Dictionary new at: 'kind' put: 'scene3D'; at: 'seconds' put: 1; at: 'model' put: 'camera'; at: 'renderer' put: 'depth'; yourself.
	spec scenes: { dict. dict copy at: 'path' put: 'native'; yourself }.
	inherited := spec templateFor: (spec scenes at: 1).
	self assert: inherited pathClass = MK3DRasterizer description: 'a scene that names no path takes the project default'.
	inherited pathSelectionFor: self boxAndGrip.
	self assert: inherited rasterizer samples = 2 description: 'the project sample count reached the scene'.
	overridden := spec templateFor: (spec scenes at: 2).
	self assert: overridden pathClass = MK3DNativeRasterizer description: 'a scene that names its own path wins over the project default'.
]

{ #category : 'choosing' }
MK3DPathTest >> testTheNativePathIsChosenWhenItAccepts [
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	self assert: tmpl pathClasses first = MK3DNativeRasterizer description: 'the accelerated path is tried first'.
	sel := tmpl pathSelectionFor: self boxAndGrip.
	self assert: sel pathName = #native description: 'the automatic choice did not take the accelerated path'.
	self deny: sel fallback.
	self assert: sel refusals isEmpty.
	self assert: tmpl pathReport = 'native'.
	self assert: (tmpl rasterizer isKindOf: MK3DNativeRasterizer)
]

{ #category : 'choosing' }
MK3DPathTest >> testTheReferencePathIsChosenWhenTheNativePathRefuses [
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'aa' put: 2; yourself).
	sel := tmpl pathSelectionFor: self boxAndGrip.
	self assert: sel pathName = #pure description: 'a supersampled scene has to fall back to the reference path'.
	self assert: sel fallback.
	self assert: sel part isNil description: 'the sample count is not a part, so no part is named'.
	self assert: (sel reason includesSubstring: 'samples').
	self assert: (tmpl pathReport includesSubstring: 'drew with pure').
	self assert: (tmpl rasterizer samples) = 2 description: 'the fallback kept the sample count the scene asked for'
]

{ #category : 'choosing' }
MK3DPathTest >> testAStrictSceneRaisesInsteadOfFallingBack [
	| tmpl |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'aa' put: 2; at: 'strictPath' put: true; yourself).
	self should: [ tmpl pathSelectionFor: self boxAndGrip ]
		raise: Error
		whoseDescriptionIncludes: 'samples'
		description: 'strict mode has to raise the refusal, not draw through another path'
]

{ #category : 'choosing' }
MK3DPathTest >> testAnExplicitOverrideWinsOverTheAutomaticChoice [
	"the native path would be chosen here; the override says otherwise, and an override is not a
	fallback - nothing refused"
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	self assert: (tmpl pathSelectionFor: self boxAndGrip) pathName = #native.
	tmpl pathClass: MK3DRasterizer.
	sel := tmpl pathSelectionFor: self boxAndGrip.
	self assert: sel pathName = #pure.
	self deny: sel fallback.
	self assert: sel refusals isEmpty
]

{ #category : 'choosing' }
MK3DPathTest >> testTheSceneKeySetsTheOverride [
	| tmpl |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'path' put: 'pure'; yourself).
	self assert: tmpl pathClass = MK3DRasterizer.
	self assert: (tmpl pathSelectionFor: self boxAndGrip) pathName = #pure.
	tmpl := self scene3D: (Dictionary new at: 'path' put: 'native'; yourself).
	self assert: tmpl pathClass = MK3DNativeRasterizer.
	self assert: (tmpl pathSelectionFor: self boxAndGrip) pathName = #native.
	tmpl := self scene3D: (Dictionary new at: 'path' put: 'auto'; yourself).
	self assert: tmpl pathClass isNil description: 'auto is no override'
]

{ #category : 'choosing' }
MK3DPathTest >> testTheReportNamesThePartThatCausedTheFallback [
	"the procedural camera model carries rotations, which the native path refuses: the fallback has to
	name the part that caused it, and that part has to be one that is really rotated. A fallback nobody
	can attribute is the same as a silent one"
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	sel := tmpl pathSelectionFor: tmpl model3D parts.
	self assert: sel pathName = #mixed description: 'round 35: the refused parts are mixed, not the whole scene'.
	self assert: sel fallback.
	self assert: sel part isNotNil description: 'the report named no part'.
	self assert: ((tmpl model3D partNamed: sel part) rotation isZero) not
		description: 'the report named ', sel part, ', which is not rotated'.
	self assert: (sel reason includesSubstring: 'part ', sel part).
	self assert: (sel reason includesSubstring: 'is rotated').
	self assert: (tmpl pathReport includesSubstring: 'part ', sel part)
]

{ #category : 'quality' }
MK3DPathTest >> testTheQualityKeysRefuseInsteadOfCrashingTheNativePath [
	"the template sends quality: to whatever path it picked; before this round that message did not
	exist on the native path, so a scene with a quality key would have been a doesNotUnderstand"
	| rend nat parts |
	self requireNative.
	rend := MK3DRenderer camera: (MK3DCamera target: MKVec3 zero yaw: 0.6 pitch: 0.2 distance: 400 fov: 38) width: 200 height: 150.
	parts := self boxAndGrip.
	#('trilinear' 'phong' 'env') do: [ :key |
		nat := MK3DNativeRasterizer renderer: rend width: 200 height: 150 samples: 1.
		nat quality: (Dictionary new at: key put: true; yourself).
		self assert: ((nat canRender: parts) includesSubstring: key)
			description: 'the native path did not refuse the ', key, ' key' ].
	nat := MK3DNativeRasterizer renderer: rend width: 200 height: 150 samples: 1.
	nat quality: (Dictionary new at: 'trilinear' put: false; at: 'phong' put: false; yourself).
	self assert: (nat canRender: parts) isNil description: 'a quality key that is off refuses nothing'
]

{ #category : 'quality' }
MK3DPathTest >> testASceneWithAQualityKeyFallsBackToTheReferencePath [
	| tmpl sel |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'quality' put: (Dictionary new at: 'phong' put: true; yourself); yourself).
	sel := tmpl pathSelectionFor: self boxAndGrip.
	self assert: sel pathName = #pure.
	self assert: sel fallback.
	self assert: (sel reason includesSubstring: 'phong')
]

{ #category : 'pixels' }
MK3DPathTest >> testTheChosenPathDrawsTheSameFrameAsTheReference [
	"the whole constraint of this round: the automatic choice must not move a pixel. The two paths are
	forced in turn through the template and the canvas bytes are compared"
	| tmpl parts a b |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	parts := self boxAndGrip.
	tmpl pathClass: MK3DNativeRasterizer.
	a := self render: tmpl parts: parts.
	tmpl pathClass: MK3DRasterizer.
	b := self render: tmpl parts: parts.
	self assert: (a anySatisfy: [ :x | x ~= 0 ]) description: 'a comparison of two empty canvases proves nothing'.
	self assert: (self differing: a with: b) = 0
		description: (self differing: a with: b) printString, ' of ', a size printString, ' canvas bytes differ between the two paths'
]

{ #category : 'pixels' }
MK3DPathTest >> testAFallbackDrawsWhatTheReferencePathDrewBefore [
	"the fallback has to be the frame the engine produced before this round, when the template always
	named the reference path: a scene the native path refuses must come out identical either way"
	| tmpl parts a b |
	self requireNative.
	tmpl := self scene3D: (Dictionary new at: 'aa' put: 2; yourself).
	parts := self boxAndGrip.
	a := self render: tmpl parts: parts.
	self assert: (tmpl pathSelectionFor: parts) fallback description: 'this scene was supposed to be refused'.
	tmpl pathClass: MK3DRasterizer.
	b := self render: tmpl parts: parts.
	self assert: (self differing: a with: b) = 0
		description: (self differing: a with: b) printString, ' of ', a size printString, ' canvas bytes differ between the fallback and the forced reference'
]

{ #category : 'choosing' }
MK3DPathTest >> testTheSelectionIsMadeOncePerScene [
	"the selection is a per scene decision: rotation, textures, quality and the sample count do not
	change between frames, and a new path every frame would throw away the uploaded meshes"
	| tmpl parts first again |
	self requireNative.
	tmpl := self scene3D: Dictionary new.
	parts := self boxAndGrip.
	first := tmpl pathSelectionFor: parts.
	again := tmpl pathSelectionFor: parts.
	self assert: first == again.
	tmpl pathClass: MK3DRasterizer.
	self deny: (tmpl pathSelectionFor: parts) == first description: 'a new override has to be honoured'
]
