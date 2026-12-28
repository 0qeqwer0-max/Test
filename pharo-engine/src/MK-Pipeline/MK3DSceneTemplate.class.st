"
Spec scene kind scene3D: a product from MK3DModel, seen by an orbiting MK3DCamera, drawn by
MK3DRenderer, with the camera, the explode amount and the transparency of the shell all keyed in
time. Everything is optional except the model: a scene with no camera keys is a still orbit, a
scene with no explode keys stays assembled. Labels hang off a part or a world point and fade in
when their time comes.

Keys: model (camera), camera ([[t, yaw, pitch, distance], ...]), explode ([[t, amount], ...]),
shell ([[t, alpha], ...]), shellParts ([names]), labels ([{text, part|point, at, from, size}]),
fov, target ([x, y, z]), bgTop, bgBottom, shadow (true/false), shading ('studio'/'classic'),
ao (true/false: the baked ambient occlusion, its own switch), grid (true/false: the background
grid), floor (the shadow plane's world y, default: the product's lowest point), plus the common
heading/texts/caption.
"
Class {
	#name : 'MK3DSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [ 'model3D', 'renderer', 'rasterizer', 'textures' ],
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
		renderer ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> rasterizer [
	^ rasterizer ifNil: [ rasterizer := MK3DRasterizer renderer: self renderer width: 1920 height: 1080 samples: (scene at: 'aa' ifAbsent: [ 1 ]) ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> usesDepthBuffer [
	^ (scene at: 'renderer' ifAbsent: [ 'painter' ]) = 'depth'
]

{ #category : 'drawing' }
MK3DSceneTemplate >> render3D: parts explode: exp on: c [
	^ self usesDepthBuffer
		ifTrue: [ self rasterizer quality: (scene at: 'quality' ifAbsent: [ Dictionary new ]); render: parts explode: exp on: c ]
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
	(scene at: 'shadow' ifAbsent: [ true ]) ifTrue: [ self shadow: c nc: nc ].
	cam := self cameraAt: t.
	self renderer camera: cam.
	exp := self valueAt: t keys: (scene at: 'explode' ifAbsent: [ { { 0. 0 } } ]) column: 2.
	shellAlpha := self valueAt: t keys: (scene at: 'shell' ifAbsent: [ { { 0. 1 } } ]) column: 2.
	parts := self model3D parts.
	parts do: [:p | ((scene at: 'shellParts' ifAbsent: [ { 'shell' } ]) includes: p name) ifTrue: [ p alpha: shellAlpha ] ].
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
	(scene at: 'glow' ifAbsent: [ true ]) ifTrue: [ 14 to: 1 by: -1 do: [:i | nc circle: 960 @ 470 radius: i * 44 color: ((Color r: 0.30 g: 0.42 b: 0.75) alpha: 0.012) on: c ] ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> shadow: c nc: nc [
	"a soft ellipse on the floor under the product: three passes, wider and fainter"
	#((300 62 0.16) (230 48 0.16) (160 34 0.14)) do: [:spec | | pts n rx ry |
		rx := spec first. ry := spec second. n := 44.
		pts := (1 to: n) collect: [:i | | a | a := (i - 1) / n * 2 * Float pi. (960 + (a cos * rx)) @ (790 + (a sin * ry)) ].
		c setPaint: ((Color black) alpha: (spec third * ((scene at: 'light' ifAbsent: [ false ]) ifTrue: [ 0.45 ] ifFalse: [ 1.0 ]))).
		c drawShape: (c createPath: [:b | b absolute. b moveTo: pts first. pts allButFirst do: [:q | b lineTo: q ]. b close ]) ]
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
