"
Spec scene kind scene3D: a product from MK3DModel, seen by an orbiting MK3DCamera, drawn by
MK3DRenderer, with the camera, the explode amount and the transparency of the shell all keyed in
time. Everything is optional except the model: a scene with no camera keys is a still orbit, a
scene with no explode keys stays assembled. Labels hang off a part or a world point and fade in
when their time comes.

Keys: model (camera), camera ([[t, yaw, pitch, distance], ...]), explode ([[t, amount], ...]),
shell ([[t, alpha], ...]), shellParts ([names]), labels ([{text, part|point, at, from, size}]),
fov, target ([x, y, z]), bgTop, bgBottom, shadow (true/false), shading ('studio'/'classic'),
path ('auto'/'native'/'pure': which rasteriser path draws the depth scenes, see MK3DRasterPath),
strictPath (true/false: raise instead of falling back),
ao (true/false: the baked ambient occlusion, its own switch), band ('vertex'/'pixel': where the
studio reflection band is evaluated), grid (true/false: the background grid), floor (the shadow plane's world y, default: the product's lowest point), plus the common
heading/texts/caption.
"
Class {
	#name : 'MK3DSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [ 'model3D', 'renderer', 'pathSelection', 'selectionParts', 'pathClass', 'strictPath', 'textures' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DSceneTemplate class >> kind [
	^ #scene3D
]

{ #category : 'timing' }
MK3DSceneTemplate >> autoSeconds [
	^ 6
]

{ #category : 'accessing' }
MK3DSceneTemplate >> model3D [
	^ model3D ifNil: [ model3D := self buildModel ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> buildModel [
	"a procedural model by name, or a real mesh from an OBJ file (one part per material group)"
	| m |
	m := (scene includesKey: 'obj')
		ifTrue: [ self buildFromObj ]
		ifFalse: [ (scene includesKey: 'kit')
			ifTrue: [ MK3DKit build: (scene at: 'kit') ]
			ifFalse: [ MK3DModel named: (scene at: 'model' ifAbsent: [ 'camera' ]) ] ].
	self applyTexture: m.
	self applyPartOverrides: m.
	self buildExtras: m.
	^ m
]

{ #category : 'accessing' }
MK3DSceneTemplate >> buildFromObj [
	"scene key edit: a list of MK3DMeshEditor steps (subdivide, split_plane, label, remove, tint, move, panel) run on the
	OBJ groups before the model is built, so a recipe can cut, relabel or add panels without writing a new OBJ"
	| groups ed |
	groups := MKObjLoader groupsFromFile: (spec resolvePath: (scene at: 'obj')).
	(scene includesKey: 'edit') ifTrue: [
		ed := MK3DMeshEditor fromGroups: groups.
		ed recipe: (scene at: 'edit').
		groups := ed asGroups ].
	^ MK3DModel fromGroups: groups scale: (scene at: 'scale' ifAbsent: [ 260 ])
]

{ #category : 'accessing' }
MK3DSceneTemplate >> textureNamed: prefix [
	"one MK3DTexture per prefix, loaded once: parts that share a map share the object"
	textures ifNil: [ textures := Dictionary new ].
	^ textures at: prefix ifAbsentPut: [ MK3DTexture prefix: (spec resolvePath: prefix) levels: (scene at: 'textureLevels' ifAbsent: [ 6 ]) ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> applyTexture: aModel [
	"scene key texture: a prefix (relative to the spec) of the PNG mip chain written by mesh_edit.py; every
	part whose mesh has texture coordinates samples it per pixel in the depth path"
	scene at: 'texture' ifPresent: [:prefix | | tex |
		tex := self textureNamed: prefix.
		aModel parts do: [:p | p mesh uvs ifNotNil: [ p mesh texture: tex ] ] ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> buildExtras: aModel [
	"parts the imported mesh does not have - internals built from the engine's own primitives - so a
	teardown can show something inside the shell. They are procedural and the docs say so."
	(scene at: 'extras' ifAbsent: [ #() ]) do: [:d | | shape sz m p |
		shape := d at: 'shape' ifAbsent: [ 'box' ].
		sz := d at: 'size' ifAbsent: [ { 10. 10. 10 } ].
		m := shape = 'cylinder'
			ifTrue: [ MK3DMesh cylinderR: (sz at: 1) from: (sz at: 2) to: (sz at: 3) sides: (d at: 'sides' ifAbsent: [ 28 ]) ]
			ifFalse: [ shape = 'disc'
				ifTrue: [ MK3DMesh discR: (sz at: 1) at: (sz at: 2) sides: (d at: 'sides' ifAbsent: [ 28 ]) ]
				ifFalse: [ MK3DMesh boxW: (sz at: 1) h: (sz at: 2) d: (sz at: 3) ] ].
		p := MK3DPart
			name: (d at: 'name')
			mesh: m
			at: (MKVec3 x: ((d at: 'at' ifAbsent: [ { 0. 0. 0 } ]) at: 1) y: ((d at: 'at' ifAbsent: [ { 0. 0. 0 } ]) at: 2) z: ((d at: 'at' ifAbsent: [ { 0. 0. 0 } ]) at: 3))
			color: (self rgb: (d at: 'color' ifAbsent: [ { 0.5. 0.5. 0.5 } ])).
		d at: 'explode' ifPresent: [:v | p explode: (MKVec3 x: (v at: 1) y: (v at: 2) z: (v at: 3)) ].
		d at: 'alpha' ifPresent: [:a | p alpha: a ].
		d at: 'rotation' ifPresent: [:v | p rotation: (MKVec3 x: (v at: 1) y: (v at: 2) z: (v at: 3)) ].
		aModel add: p name mesh: m at: p position color: p color explode: p explodeDir ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> applyPartOverrides: aModel [
	"per part colour, explode direction, alpha and rotation from the spec: {name, color, explode, alpha, rotation}"
	(scene at: 'parts' ifAbsent: [ #() ]) do: [:d | | p |
		p := aModel partNamed: (d at: 'name').
		d at: 'explode' ifPresent: [:v | p explode: (MKVec3 x: (v at: 1) y: (v at: 2) z: (v at: 3)) ].
		d at: 'color' ifPresent: [:v | p color: (self rgb: v) ].
		d at: 'texture' ifPresent: [:prefix | p mesh uvs ifNotNil: [ p mesh texture: (self textureNamed: prefix) ] ].
		d at: 'alpha' ifPresent: [:a | p alpha: a ].
		d at: 'roughness' ifPresent: [:v | p roughness: v ].
		d at: 'ao' ifPresent: [:v | p ao: v ].
		d at: 'rotation' ifPresent: [:v | p rotation: (MKVec3 x: (v at: 1) y: (v at: 2) z: (v at: 3)) ] ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> renderer [
	^ renderer ifNil: [
		renderer := MK3DRenderer camera: self defaultCamera width: 1920 height: 1080.
		renderer shading: ((scene at: 'shading' ifAbsent: [ 'studio' ]) = 'classic' ifTrue: [ #classic ] ifFalse: [ #studio ]).
		"its own switch: a scene can ask for studio without AO, and classic never carries it"
		renderer ao: ((scene at: 'ao' ifAbsent: [ true ]) ifTrue: [ true ] ifFalse: [ false ]).
		"and the band's own switch: 'pixel' evaluates the studio band per pixel, 'vertex' keeps round 26"
		renderer band: ((scene at: 'band' ifAbsent: [ 'vertex' ]) = 'pixel' ifTrue: [ #pixel ] ifFalse: [ #vertex ]).
		renderer ]
]

{ #category : 'paths' }
MK3DSceneTemplate >> rasterizer [
	"the path the last frame of a depth scene was drawn with, nil before the first one"
	^ pathSelection ifNil: [ nil ] ifNotNil: [ :s | s rasterizer ]
]

{ #category : 'paths' }
MK3DSceneTemplate >> pathClasses [
	"the order the paths are tried in: the accelerated path first, then the per part route that mixes it
	with the reference for the parts it refuses, then the reference last, because the reference accepts
	every scene. A new path is added here and nowhere else."
	^ { MK3DNativeRasterizer. MK3DMixedRasterizer. MK3DRasterizer }
]

{ #category : 'paths' }
MK3DSceneTemplate >> pathClass [
	"an explicit override, or nil for the automatic choice. Scene key path: 'native', 'pure' or 'auto'."
	^ pathClass ifNil: [ | n |
		n := scene at: 'path' ifAbsent: [ 'auto' ].
		n = 'native' ifTrue: [ MK3DNativeRasterizer ] ifFalse: [ n = 'pure' ifTrue: [ MK3DRasterizer ] ifFalse: [ nil ] ] ]
]

{ #category : 'paths' }
MK3DSceneTemplate >> pathClass: aClass [
	"an explicit override wins over the automatic choice; a nil goes back to choosing"
	pathClass := aClass.
	pathSelection := nil
]

{ #category : 'paths' }
MK3DSceneTemplate >> strictPath [
	"strict: the first path's refusal is raised instead of falling back. Scene key strictPath."
	^ strictPath ifNil: [ (scene at: 'strictPath' ifAbsent: [ false ]) == true ]
]

{ #category : 'paths' }
MK3DSceneTemplate >> strictPath: aBoolean [
	strictPath := aBoolean == true.
	pathSelection := nil
]

{ #category : 'paths' }
MK3DSceneTemplate >> pathSelectionFor: parts [
	"one selection per scene: rotation, textures, the quality keys and the sample count do not change
	between frames, and a new path every frame would throw away the native path's uploaded meshes"
	(pathSelection notNil and: [ selectionParts == parts ]) ifTrue: [ ^ pathSelection ].
	selectionParts := parts.
	pathSelection := self choosePathFor: parts.
	^ pathSelection
]

{ #category : 'paths' }
MK3DSceneTemplate >> choosePathFor: parts [
	| classes quality |
	classes := self pathClass
		ifNil: [ self pathClasses ]
		ifNotNil: [ :c | (Array with: c), (self pathClasses reject: [ :e | e = c ]) ].
	quality := scene at: 'quality' ifAbsent: [ Dictionary new ].
	^ (MK3DPathSelection among: (classes collect: [ :cls | | p |
			p := cls renderer: self renderer width: 1920 height: 1080 samples: (scene at: 'aa' ifAbsent: [ 1 ]).
			p quality: quality.
			"the frame composites through the canvas, or writes the surface directly when that is the same
			picture: the path decides per canvas (MK3DNativeRasterizer>>canWriteDirectOn:surface:), which
			is the identity transform and a frame that fits the surface. Round 28 turned it off outright
			because MKSpecRenderJob draws at 960x540 through a 0.5 scale; round 29 asks for it and lets
			the path composite whenever the transform would move the pixels"
			p directWrite: true.
			"round 31: supersampling is opt-in per scene and off unless the scene names it, because it is a
			look change and a cost, not a fix: `nativeSupersample` in the scene dictionary"
			p supersample: (scene at: 'nativeSupersample' ifAbsent: [ 1 ]).
			p ])
		strict: self strictPath) choose: parts
]

{ #category : 'paths' }
MK3DSceneTemplate >> pathReport [
	"which path drew the last frame, and why, when a fallback happened"
	^ pathSelection ifNil: [ 'painter' ] ifNotNil: [ :s | s report ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> usesDepthBuffer [
	^ (scene at: 'renderer' ifAbsent: [ 'painter' ]) = 'depth'
]

{ #category : 'drawing' }
MK3DSceneTemplate >> render3D: parts explode: exp on: c [
	"the depth path asks which rasteriser path can draw this scene and takes the first that accepts;
	the painter path is a single renderer and names no path"
	^ self usesDepthBuffer
		ifTrue: [ (self pathSelectionFor: parts) rasterizer render: parts explode: exp on: c ]
		ifFalse: [ self renderer render: parts explode: exp on: c ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> defaultCamera [
	^ MK3DCamera target: (MKVec3 x: 0 y: 0 z: 0) yaw: 0.6 pitch: 0.2 distance: 900 fov: (scene at: 'fov' ifAbsent: [ 38 ])
]

{ #category : 'building' }
MK3DSceneTemplate >> build [
	| tl secs |
	tl := MKTimeline new.
	self decorate: tl.
	secs := self plannedSeconds.
	self renderer.
	^ (Smalltalk globals at: #MKNScene) seconds: secs paint: [:c :nc :u | self paint: c nc: nc t: u * secs tl: tl ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> paint: c nc: nc t: t tl: tl [
	| cam exp shellAlpha parts |
	self background: c nc: nc.
	cam := self cameraAt: t.
	exp := self valueAt: t keys: (scene at: 'explode' ifAbsent: [ { { 0. 0 } } ]) column: 2.
	shellAlpha := self valueAt: t keys: (scene at: 'shell' ifAbsent: [ { { 0. 1 } } ]) column: 2.
	parts := self model3D parts.
	parts do: [:p | ((scene at: 'shellParts' ifAbsent: [ { 'shell' } ]) includes: p name) ifTrue: [ p alpha: shellAlpha ] ].
	"the contact shadow is projected on the floor plane, so it needs a prepared camera and the parts as
	they are at this instant; the same numbers serve the depth path and the painter path"
	cam prepareFor: 1920 height: 1080.
	(scene at: 'shadow' ifAbsent: [ true ]) ifTrue: [ self shadow: c nc: nc parts: parts explode: exp cam: cam ].
	self renderer camera: cam.
	self render3D: parts explode: exp on: c.
	self drawLabels: c nc: nc t: t cam: cam explode: exp.
	tl paintLayer: c at: t ctx: { 0. 0. 1. 0. 1. 1. 0 }
]

{ #category : 'drawing' }
MK3DSceneTemplate >> background: c nc: nc [
	| top bot n |
	top := self rgb: (scene at: 'bgTop' ifAbsent: [ { 0.07. 0.08. 0.12 } ]).
	bot := self rgb: (scene at: 'bgBottom' ifAbsent: [ { 0.01. 0.01. 0.025 } ]).
	n := 48.
	1 to: n do: [:i | | f |
		f := (i - 1) / (n - 1).
		nc rect: (0 @ ((i - 1) * (1080 / n)) corner: 1920 @ ((i * (1080 / n)) + 2))
			color: (Color r: (top red + ((bot red - top red) * f)) g: (top green + ((bot green - top green) * f)) b: (top blue + ((bot blue - top blue) * f)))
			on: c ].
	(scene at: 'glow' ifAbsent: [ true ]) ifTrue: [ 14 to: 1 by: -1 do: [:i | nc circle: 960 @ 470 radius: i * 44 color: ((Color r: 0.30 g: 0.42 b: 0.75) alpha: 0.012) on: c ] ].
	(scene at: 'grid' ifAbsent: [ false ]) ifTrue: [ self grid: nc on: c ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> grid: nc on: c [
	"the designed background's other half: one pixel lines on a fixed pitch over the gradient, faint
	enough to read as a grid and not as a table. Scene key grid, off unless a spec asks for it."
	| step alpha nx ny |
	step := (scene at: 'gridStep' ifAbsent: [ 60 ]) asInteger.
	alpha := (scene at: 'gridAlpha' ifAbsent: [ 0.05 ]) asFloat.
	nx := 1920 // step. ny := 1080 // step.
	"one path and one fill for the whole grid: 51 separate draws cost 77 ms per 1080p frame, this costs 9"
	c setPaint: (Color white alpha: alpha).
	c drawShape: (c createPath: [ :b | b absolute.
		0 to: nx do: [ :i | b moveTo: (i * step) @ 0. b lineTo: ((i * step) + 1) @ 0. b lineTo: ((i * step) + 1) @ 1080. b lineTo: (i * step) @ 1080 ].
		0 to: ny do: [ :i | b moveTo: 0 @ (i * step). b lineTo: 1920 @ (i * step). b lineTo: 1920 @ ((i * step) + 1). b lineTo: 0 @ ((i * step) + 1) ] ])
]

{ #category : 'drawing' }
MK3DSceneTemplate >> shadow: c nc: nc parts: parts explode: exp cam: cam [
	"a soft contact shadow on the product's own footprint, instead of the fixed ellipse at 960 @ 790
	rounds 1-25 drew: the ground plane sits at the product's lowest point (scene key floor overrides it),
	the footprint is the x/z extent of the parts as they are right now, explode included, and the three
	passes are circles on that plane projected through the camera. So the shadow follows the object as
	the camera orbits, shrinks with it, and is the same for the depth path and the painter path because
	it is drawn on the canvas before either of them runs."
	| b lo hi fy cx cz rx rz |
	b := self shadowBox: parts explode: exp.
	lo := b first. hi := b last.
	fy := (scene at: 'floor' ifPresent: [ :v | v asFloat ] ifAbsent: [ lo y ]).
	cx := (lo x + hi x) / 2.0. cz := (lo z + hi z) / 2.0.
	rx := ((hi x - lo x) / 2.0) max: 1.0. rz := ((hi z - lo z) / 2.0) max: 1.0.
	#(1.0 0.78 0.58) with: #(0.16 0.16 0.14) do: [:scale :alpha | | pts n ok |
		n := 44. pts := OrderedCollection new. ok := true.
		1 to: n do: [:i | | ang p |
			ang := (i - 1) / n * 2 * Float pi.
			p := cam project: (MKVec3 x: (cx + (ang cos * rx * scale)) y: fy z: (cz + (ang sin * rz * scale))).
			p isNil ifTrue: [ ok := false ] ifFalse: [ pts add: p ] ].
		ok ifTrue: [
			c setPaint: ((Color black) alpha: (alpha * ((scene at: 'light' ifAbsent: [ false ]) ifTrue: [ 0.45 ] ifFalse: [ 1.0 ]))).
			c drawShape: (c createPath: [:bd | bd absolute. bd moveTo: pts first. pts allButFirst do: [:q | bd lineTo: q ]. bd close ]) ] ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> shadowBox: parts explode: exp [
	"the footprint of the product as it stands: {min. max} in world space, over the parts' rotated bounds"
	| lo hi |
	lo := nil. hi := nil.
	parts do: [:p | | b |
		b := p worldBounds: exp.
		lo := lo ifNil: [ b first ] ifNotNil: [ :m | MKVec3 x: (m x min: (b first) x) y: (m y min: (b first) y) z: (m z min: (b first) z) ].
		hi := hi ifNil: [ b last ] ifNotNil: [ :m | MKVec3 x: (m x max: (b last) x) y: (m y max: (b last) y) z: (m z max: (b last) z) ] ].
	^ { lo. hi }
]

{ #category : 'drawing' }
MK3DSceneTemplate >> drawLabels: c nc: nc t: t cam: cam explode: exp [
	(scene at: 'labels' ifAbsent: [ #() ]) do: [:l | | from a p3 pt lp size text col |
		from := (l at: 'from' ifAbsent: [ 0 ]) asFloat.
		a := ((t - from) / 0.5) min: 1.
		a > 0.01 ifTrue: [
			a := a max: 0.
			p3 := self anchorOf: l explode: exp.
			pt := cam project: p3.
			pt ifNotNil: [
				lp := ((l at: 'at' ifAbsent: [ { 1480. 300 } ]) first) @ ((l at: 'at' ifAbsent: [ { 1480. 300 } ]) last).
				size := l at: 'size' ifAbsent: [ 28 ].
				text := l at: 'text'.
				col := (self colorNamed: (l at: 'color' ifAbsent: [ 'gold' ])) alpha: a.
				self leaderFrom: pt to: lp color: (col alpha: a * 0.8) on: c.
				nc circle: pt radius: 6 color: (col alpha: a * 0.55) on: c.
				nc circle: pt radius: 3 color: col on: c.
				nc roundRect: ((lp x + 8) @ (lp y - 26) corner: ((lp x + 18 + (nc widthOf: text size: size)) @ (lp y + 12))) radius: 6 color: (((scene at: 'light' ifAbsent: [ false ]) ifTrue: [ Color white ] ifFalse: [ Color black ]) alpha: a * 0.7) on: c.
				nc text: text at: (lp x + 14) @ (lp y - 24) size: size color: col on: c ] ] ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> leaderFrom: p to: q color: col on: c [
	"a thin quad from the part to the label, so the leader has width without a stroke paint"
	| dx dy l nx ny w pts |
	w := 1.6.
	dx := q x - p x. dy := q y - p y.
	l := ((dx * dx) + (dy * dy)) sqrt max: 0.001.
	nx := (dy / l) * w. ny := (dx / l) * w negated.
	pts := { (p x + nx) @ (p y + ny). (q x + nx) @ (q y + ny). (q x - nx) @ (q y - ny). (p x - nx) @ (p y - ny) }.
	c setPaint: col.
	c drawShape: (c createPath: [:b | b absolute. b moveTo: pts first. pts allButFirst do: [:r | b lineTo: r ]. b close ])
]

{ #category : 'keys' }
MK3DSceneTemplate >> cameraAt: t [
	| keys yaw pitch dist tgt |
	keys := scene at: 'camera' ifAbsent: [ { { 0. 0.6. 0.2. 900 } } ].
	yaw := self valueAt: t keys: keys column: 2.
	pitch := self valueAt: t keys: keys column: 3.
	dist := self valueAt: t keys: keys column: 4.
	tgt := scene at: 'target' ifAbsent: [ { 0. 0. 0 } ].
	^ MK3DCamera target: (MKVec3 x: (tgt at: 1) y: (tgt at: 2) z: (tgt at: 3)) yaw: yaw pitch: pitch distance: dist fov: (scene at: 'fov' ifAbsent: [ 38 ])
]

{ #category : 'keys' }
MK3DSceneTemplate >> valueAt: t keys: list column: i [
	"linear between keys, smoothed with a smoothstep so a move starts and stops gently"
	| a b fa den |
	list isEmpty ifTrue: [ ^ 0 ].
	list size = 1 ifTrue: [ ^ ((list first) at: i) asFloat ].
	t <= ((list first) at: 1) ifTrue: [ ^ ((list first) at: i) asFloat ].
	t >= ((list last) at: 1) ifTrue: [ ^ ((list last) at: i) asFloat ].
	a := list first.
	list do: [:k | (k at: 1) <= t ifTrue: [ a := k ] ].
	b := list detect: [:k | (k at: 1) > t ] ifNone: [ list last ].
	den := (((b at: 1) - (a at: 1)) max: 0.0001) asFloat.
	fa := ((t - (a at: 1)) / den) min: 1 max: 0.
	fa := fa * fa * (3 - (2 * fa)).
	^ (((a at: i) asFloat) + ((((b at: i) asFloat) - ((a at: i) asFloat)) * fa))
]

{ #category : 'keys' }
MK3DSceneTemplate >> anchorOf: l explode: exp [
	| pn pt |
	pn := l at: 'part' ifAbsent: [ nil ].
	pn ifNotNil: [ ^ (self model3D partNamed: pn) anchor: exp ].
	pt := l at: 'point' ifAbsent: [ { 0. 0. 0 } ].
	^ MKVec3 x: (pt at: 1) y: (pt at: 2) z: (pt at: 3)
]

{ #category : 'helpers' }
MK3DSceneTemplate >> rgb: aList [
	^ Color r: (aList at: 1) g: (aList at: 2) b: (aList at: 3)
]
