"
A software renderer: takes the parts of a model at one instant, projects their vertices through an
MK3DCamera, drops the faces that turn away from the camera, shades the rest with a fixed world light
(Lambert plus a rim term plus a small specular), sorts what is left by depth, farthest first, and
paints the polygons with the Athens canvas. That is a painter's algorithm: there is no per-pixel
depth buffer, so two faces that cut through each other can come out in the wrong order.
"
Class {
	#name : 'MK3DRenderer',
	#superclass : 'Object',
	#instVars : [ 'camera', 'width', 'height', 'light', 'fill', 'fillStrength', 'ambient', 'diffuse', 'rimStrength', 'specular', 'shininess', 'faces', 'painted', 'culled', 'behind', 'shadeCache', 'shading', 'ao', 'band' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DRenderer class >> camera: cam width: w height: h [
	^ self new setCamera: cam width: w height: h
]

{ #category : 'initialization' }
MK3DRenderer >> setCamera: cam width: w height: h [
	camera := cam. width := w. height := h.
	light := (MKVec3 x: -0.30 y: 0.70 z: 0.65) normalized.
	fill := (MKVec3 x: 0.75 y: 0.15 z: 0.64) normalized.
	fillStrength := 0.20.
	ambient := 0.28. diffuse := 0.85. rimStrength := 0.40. specular := 0.35. shininess := 22.
	shading := #studio. ao := true. band := #vertex.
	shadeCache := Dictionary new.
	painted := 0. culled := 0. behind := 0
]

{ #category : 'accessing' }
MK3DRenderer >> shading [ ^ shading ifNil: [ #studio ] ]

{ #category : 'accessing' }
MK3DRenderer >> shading: aSymbol [
	"#studio adds the reflection band and the hemisphere fill; #classic is the shading of rounds 1-25,
	kept so a spec can reproduce an older render pixel for pixel"
	shading := aSymbol
]

{ #category : 'testing' }
MK3DRenderer >> studio [ ^ self shading = #studio ]

{ #category : 'accessing' }
MK3DRenderer >> ao [ ^ ao ifNil: [ true ] ]

{ #category : 'accessing' }
MK3DRenderer >> ao: aBoolean [
	"its own switch, separate from the shading one, so a scene can ask for studio without AO. #classic
	never carries AO - it is the shading of rounds 1-25 pixel for pixel - and aoActive is where that
	is decided, once, for both paths."
	ao := aBoolean
]

{ #category : 'testing' }
MK3DRenderer >> aoActive [ ^ self studio and: [ self ao ] ]

{ #category : 'shading' }
MK3DRenderer >> aoArrayFor: part [
	"the per vertex baked AO of this part as a Float64Array, or nil when AO is off for this frame or
	this part asked for it off: one lookup per part, not per vertex"
	^ self aoActive ifTrue: [ part aoArray ] ifFalse: [ nil ]
]

{ #category : 'shading' }
MK3DRenderer >> aoOf: part at: i [
	"the AO of one vertex, for the flat path's smooth fallback"
	^ self aoActive ifTrue: [ part aoArray ifNil: [ 1.0 ] ifNotNil: [ :a | a at: i ] ] ifFalse: [ 1.0 ]
]

{ #category : 'shading' }
MK3DRenderer >> aoOf: part face: f [
	"the AO of a flat face: the mean of its vertices' baked values, or 1.0 when AO is off"
	^ self aoActive ifTrue: [ part aoForFace: f ] ifFalse: [ 1.0 ]
]

{ #category : 'shading' }
MK3DRenderer >> studioTermNormal: n vd: vd roughness: r [
	"the studio look: a narrow reflection band around the horizon, its width following the roughness.
	A face whose reflection direction is far from the band gets exactly 0, so flat faces keep the
	classic shading pixel for pixel and only curvature near the reflection direction lights up. The
	hemisphere fill this started with was dropped: on a boxy object it read as a global brightness
	lift, which is worse than no change. Only +, - , * and / so the native path reproduces it exactly."
	| ndv rd t band rr |
	rr := r ifNil: [ 0.45 ].
	ndv := n dot: vd.
	rd := vd - (n * (2.0 * ndv)).
	t := ((rd y) - 0.10) / (0.015 + (rr * 0.20)).
	"a hard window, so a face outside the band gets exactly 0 and keeps its classic pixels"
	t abs > 1.0 ifTrue: [ ^ 0.0 ].
	band := (1.0 - (t * t)) squared.
	^ 0.6 * band * (1.0 - (0.6 * rr))
]

{ #category : 'accessing' }
MK3DRenderer >> camera [ ^ camera ]

{ #category : 'accessing' }
MK3DRenderer >> camera: c [ camera := c ]

{ #category : 'accessing' }
MK3DRenderer >> width [ ^ width ]

{ #category : 'accessing' }
MK3DRenderer >> width: w [ width := w ]

{ #category : 'accessing' }
MK3DRenderer >> height [ ^ height ]

{ #category : 'accessing' }
MK3DRenderer >> height: h [ height := h ]

{ #category : 'accessing' }
MK3DRenderer >> light: v [ light := v normalized ]

{ #category : 'accessing' }
MK3DRenderer >> ambient: a diffuse: d [
	ambient := a. diffuse := d
]

{ #category : 'accessing' }
MK3DRenderer >> faces [ ^ faces ]

{ #category : 'accessing' }
MK3DRenderer >> painted [ ^ painted ]

{ #category : 'accessing' }
MK3DRenderer >> culled [ ^ culled ]

{ #category : 'accessing' }
MK3DRenderer >> behind [ ^ behind ]

{ #category : 'accessing' }
MK3DRenderer >> stats [
	^ 'faces ', faces size printString, ' painted ', painted printString, ' culled ', culled printString, ' offscreen ', behind printString
]

{ #category : 'rendering' }
MK3DRenderer >> render: parts explode: amount on: c [
	"draws every part at this explode amount and answers the number of painted faces"
	camera prepareFor: width height: height.
	faces := OrderedCollection new.
	painted := 0. culled := 0. behind := 0.
	parts do: [:p | self addFacesOf: p explode: amount ].
	faces := faces asArray.
	faces sort: [:a :b | a depth >= b depth ].
	faces do: [:f | f drawOn: c. painted := painted + 1 ].
	^ painted
]

{ #category : 'rendering' }
MK3DRenderer >> addFacesOf: part explode: amount [
	| verts pts dep alpha |
	alpha := part alpha.
	alpha <= 0.02 ifTrue: [ ^ self ].
	verts := part worldVertices: amount.
	pts := Array new: verts size.
	dep := Array new: verts size.
	1 to: verts size do: [:i | | v |
		v := verts at: i.
		pts at: i put: (camera project: v).
		dep at: i put: camera lastDepth ].
	part mesh faces do: [:f | | sp n ctr d ok |
		ok := true. d := 0.
		sp := Array new: f size.
		1 to: f size do: [:k | | q |
			q := pts at: (f at: k).
			q isNil ifTrue: [ ok := false ] ifFalse: [ sp at: k put: q ].
			d := d + (dep at: (f at: k)) ].
		ok
			ifTrue: [ | vis |
				n := self normalOf: f verts: verts.
				ctr := self centerOf: f verts: verts.
				vis := camera seesNormal: n at: ctr.
				vis
					ifTrue: [ faces add: (MK3DFace points: sp depth: d / f size color: (self shade: part normal: n center: ctr ao: (self aoOf: part face: f)) part: part name) ]
					ifFalse: [ culled := culled + 1 ] ]
			ifFalse: [ behind := behind + 1 ] ]
]

{ #category : 'rendering' }
MK3DRenderer >> normalOf: f verts: verts [
	| a b c u v |
	a := verts at: (f at: 1). b := verts at: (f at: 2). c := verts at: (f at: 3).
	u := b - a. v := c - a.
	^ (u cross: v) normalized
]

{ #category : 'rendering' }
MK3DRenderer >> centerOf: f verts: verts [
	| s n |
	s := MKVec3 zero. n := f size.
	f do: [:i | s := s + (verts at: i) ].
	^ s * (1.0 / n)
]

{ #category : 'shading' }
MK3DRenderer >> shade: part normal: n center: ctr [
	^ self shade: part normal: n center: ctr ao: 1.0
]

{ #category : 'shading' }
MK3DRenderer >> shade: part normal: n center: ctr ao: a [
	"ambient + Lambert + rim, a little specular; cached per part and brightness so one frame does not
	build thousands of Color objects. a is this face's ambient occlusion and multiplies the ambient
	term only; the cache key stays (part, brightness, specular, alpha) because a is already inside k"
	| base lam lam2 vd h rim spec k key col bucket |
	base := part color.
	lam := (n dot: light) max: 0.
	lam2 := (n dot: fill) max: 0.
	vd := (ctr - camera eye) normalized.
	rim := 1.0 - ((n dot: vd) abs).
	h := (light + vd) normalized.
	spec := ((n dot: h) max: 0) raisedTo: shininess.
	k := (ambient * a) + (diffuse * lam) + (fillStrength * lam2) + (rimStrength * (rim raisedTo: 3)).
	self studio ifTrue: [ k := k + (self studioTermNormal: n vd: vd roughness: part roughness) ].
	bucket := (k * 48) rounded.
	key := part name, ':', bucket printString, ':', ((spec * 12) rounded) printString, ':', ((part alpha * 20) rounded) printString.
	col := shadeCache at: key ifAbsent: [ nil ].
	col ifNotNil: [ ^ col ].
	col := Color
		r: (((base red * k) + (spec * specular)) min: 1.0)
		g: (((base green * k) + (spec * specular)) min: 1.0)
		b: (((base blue * k) + (spec * specular * 1.1)) min: 1.0)
		alpha: part alpha.
	shadeCache at: key put: col.
	^ col
]

{ #category : 'shading' }
MK3DRenderer >> lightingConstants [
	"for the per-pixel path: light dir (3), fill dir (3), ambient, diffuse, fill strength, rim strength,
	specular, shininess"
	^ { light x. light y. light z. fill x. fill y. fill z. ambient. diffuse. fillStrength. rimStrength. specular. shininess }
]

{ #category : 'shading' }
MK3DRenderer >> eyePosition [ ^ camera eye ]

{ #category : 'shading' }
MK3DRenderer >> lightWord: n center: ctr [
	^ self lightWord: n center: ctr ao: 1.0
]

{ #category : 'shading' }
MK3DRenderer >> lightWord: n center: ctr ao: a [
	"the light only, for textured parts: red = diffuse factor / 2 (it can exceed 1), green = specular term.
	The rasteriser multiplies the texture colour by the first and adds the second per pixel. a is the
	vertex's baked AO, into the ambient term like every other shading path"
	| lam lam2 vd rim h spec k |
	lam := (n dot: light) max: 0.
	lam2 := (n dot: fill) max: 0.
	vd := (ctr - camera eye) normalized.
	rim := 1.0 - ((n dot: vd) abs).
	h := (light + vd) normalized.
	spec := ((n dot: h) max: 0) raisedTo: shininess.
	k := (ambient * a) + (diffuse * lam) + (fillStrength * lam2) + (rimStrength * (rim raisedTo: 3)).
	^ 4278190080
		+ (((k * 127.5) rounded min: 255 max: 0) bitShift: 16)
		+ (((spec * 255) rounded min: 255 max: 0) bitShift: 8)
]

{ #category : 'shading' }
MK3DRenderer >> shadeWord: part normal: n center: ctr [
	^ self shadeWord: part normal: n center: ctr ao: 1.0 r: part color red g: part color green b: part color blue
]

{ #category : 'shading' }
MK3DRenderer >> shadeWord: part normal: n center: ctr ao: a [
	^ self shadeWord: part normal: n center: ctr ao: a r: part color red g: part color green b: part color blue
]

{ #category : 'shading' }
MK3DRenderer >> shadeWord: part normal: n center: ctr r: br g: bg b: bb [
	^ self shadeWord: part normal: n center: ctr ao: 1.0 r: br g: bg b: bb
]

{ #category : 'shading' }
MK3DRenderer >> shadeWord: part normal: n center: ctr ao: a r: br g: bg b: bb [
	"the same light as shade:normal:center: but answers a packed ARGB word: the rasteriser needs one
	value per vertex and cannot afford a Color and a cache key for every vertex of a 27k triangle mesh.
	a is this vertex's baked ambient occlusion, multiplied into the ambient term only."
	| lam lam2 vd rim h spec k r g b |
	lam := (n dot: light) max: 0.
	lam2 := (n dot: fill) max: 0.
	vd := (ctr - camera eye) normalized.
	rim := 1.0 - ((n dot: vd) abs).
	h := (light + vd) normalized.
	spec := ((n dot: h) max: 0) raisedTo: shininess.
	k := (ambient * a) + (diffuse * lam) + (fillStrength * lam2) + (rimStrength * (rim raisedTo: 3)).
	self studio ifTrue: [ self bandPerPixel ifFalse: [ k := k + (self studioTermNormal: n vd: vd roughness: part roughness) ] ].
	r := ((br * k) + (spec * specular)) min: 1.0.
	g := ((bg * k) + (spec * specular)) min: 1.0.
	b := ((bb * k) + (spec * specular * 1.1)) min: 1.0.
	^ 4278190080
		+ (((r * 255) rounded min: 255 max: 0) bitShift: 16)
		+ (((g * 255) rounded min: 255 max: 0) bitShift: 8)
		+ ((b * 255) rounded min: 255 max: 0)
]

{ #category : 'accessing' }
MK3DRenderer >> band [ ^ band ifNil: [ #vertex ] ]

{ #category : 'accessing' }
MK3DRenderer >> band: aSymbol [
	"where the studio reflection band is evaluated. #vertex is the round 26 path: one band value per
	vertex, carried across the triangle by the Gouraud interpolation, which leaves a fine sawtooth on
	curvature because the band is narrow and the vertices are not. #pixel interpolates the normal and
	the unit view direction across the triangle and evaluates the band at every pixel. Its own switch:
	classic never carries a band at all, so this only reaches studio, and #vertex stays reachable."
	band := aSymbol
]

{ #category : 'testing' }
MK3DRenderer >> bandPerPixel [ ^ self studio and: [ self band = #pixel ] ]
