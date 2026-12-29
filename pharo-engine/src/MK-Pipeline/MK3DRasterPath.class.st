"
Abstract depth rasteriser path: the protocol a scene asks for, so a scene never has to name one.
MK3DRasterizer (the reference, in Pharo) and MK3DNativeRasterizer (the same frame through libmkraster)
are its two subclasses, and MK3DPathSelection picks between them.

A path is built with a renderer, a size and a sample count, and answers:

  render: parts explode: amount on: canvas   draw the parts; answers the number of pixels drawn
  canRender: parts                           nil when this path can draw the scene, else the reason
  refusalFor: parts                          nil, or {part name or nil. reason}: which part refused it
  quality: aDictionary                       the per-pixel options (trilinear, phong, env). A path that
                                             cannot evaluate one refuses the scene in canRender:; it
                                             never ignores a key and draws something else
  pathName                                   #pure or #native, for the report
  available                                  whether this path can run on this machine at all
  directWrite: aBoolean                      whether the path may write into the canvas surface's own
                                             memory instead of compositing a frame through the canvas.
                                             The default ignores it: a path with only the composite still
                                             draws the same frame
  width height samples drawn triangles       the frame's shape, and what the last render did

Subclasses answer pathName and render:explode:on:, override refusalFor: when they can refuse anything,
and put their own buffers in setUp, which runs at the end of setRenderer:width:height:samples:.
The reference path refuses nothing, which is why it is last in every selection.
"
Class {
	#name : 'MK3DRasterPath',
	#superclass : 'Object',
	#instVars : [ 'renderer', 'width', 'height', 'samples', 'drawn', 'triangles' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DRasterPath class >> renderer: r width: w height: h samples: n [
	^ self new setRenderer: r width: w height: h samples: n
]

{ #category : 'initialization' }
MK3DRasterPath >> setRenderer: r width: aWidth height: aHeight samples: n [
	renderer := r.
	width := aWidth. height := aHeight. samples := n max: 1.
	drawn := 0. triangles := 0.
	self setUp
]

{ #category : 'initialization' }
MK3DRasterPath >> setUp [
	"hook: a subclass's own state, after the shared fields are set"
]

{ #category : 'accessing' }
MK3DRasterPath >> renderer [ ^ renderer ]

{ #category : 'accessing' }
MK3DRasterPath >> width [ ^ width ]

{ #category : 'accessing' }
MK3DRasterPath >> height [ ^ height ]

{ #category : 'accessing' }
MK3DRasterPath >> samples [ ^ samples ]

{ #category : 'accessing' }
MK3DRasterPath >> drawn [ ^ drawn ]

{ #category : 'accessing' }
MK3DRasterPath >> triangles [ ^ triangles ]

{ #category : 'accessing' }
MK3DRasterPath >> quality: aDictionary [
	"the per-pixel options of a scene. A path that evaluates them overrides this; one that does not
	refuses the scene in refusalFor:, so a quality key can never be silently dropped."
	^ self
]

{ #category : 'accessing' }
MK3DRasterPath >> supersample: n [
	"round 31: how many frame pixels per canvas pixel, when the scene asks for it by name. A path that
	can supersample overrides this; the reference path already renders at its sample count and scales
	down, so the default ignores the request rather than pretending to honour it"
	^ self
]

{ #category : 'accessing' }
MK3DRasterPath >> directWrite: aBoolean [
	"may this path write into the canvas surface's own memory instead of compositing a frame through
	the canvas? Only a path that has both ways of writing overrides this."
	^ self
]

{ #category : 'testing' }
MK3DRasterPath >> pathName [
	^ self subclassResponsibility
]

{ #category : 'testing' }
MK3DRasterPath >> available [
	^ true
]

{ #category : 'testing' }
MK3DRasterPath >> refusalFor: parts [
	"nil when this path can draw the scene, else {part name or nil. the reason it cannot}. The reference
	path refuses nothing: it is what every other path is measured against."
	^ nil
]

{ #category : 'testing' }
MK3DRasterPath >> canRender: parts [
	"nil when this path can draw the scene, else the reason it cannot"
	| r |
	r := self refusalFor: parts.
	^ r ifNil: [ nil ] ifNotNil: [ :x | x at: 2 ]
]

{ #category : 'rendering' }
MK3DRasterPath >> render: parts explode: amount on: c [
	^ self subclassResponsibility
]
