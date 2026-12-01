"
Spec scene kind scene3D: a product from MK3DModel, seen by an orbiting MK3DCamera, drawn by
MK3DRenderer, with the camera, the explode amount and the transparency of the shell all keyed in
time. Everything is optional except the model: a scene with no camera keys is a still orbit, a
scene with no explode keys stays assembled. Labels hang off a part or a world point and fade in
when their time comes.

Keys: model (camera), camera ([[t, yaw, pitch, distance], ...]), explode ([[t, amount], ...]),
shell ([[t, alpha], ...]), shellParts ([names]), labels ([{text, part|point, at, from, size}]),
fov, target ([x, y, z]), bgTop, bgBottom, shadow (true/false), plus the common heading/texts/caption.
"
Class {
	#name : 'MK3DSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#instVars : [ 'model3D', 'renderer' ],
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
	^ model3D ifNil: [ model3D := MK3DModel named: (scene at: 'model' ifAbsent: [ 'camera' ]) ]
]

{ #category : 'accessing' }
MK3DSceneTemplate >> renderer [
	^ renderer ifNil: [ renderer := MK3DRenderer camera: self defaultCamera width: 1920 height: 1080 ]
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
	self renderer render: parts explode: exp on: c.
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
		nc rect: (0 @ ((i - 1) * (1080 / n)) corner: 1920 @ (i * (1080 / n)))
			color: (Color r: (top red + ((bot red - top red) * f)) g: (top green + ((bot green - top green) * f)) b: (top blue + ((bot blue - top blue) * f)))
			on: c ].
	14 to: 1 by: -1 do: [:i | nc circle: 960 @ 470 radius: i * 44 color: ((Color r: 0.30 g: 0.42 b: 0.75) alpha: 0.012) on: c ]
]

{ #category : 'drawing' }
MK3DSceneTemplate >> shadow: c nc: nc [
	"a soft ellipse on the floor under the product: three passes, wider and fainter"
	#((300 62 0.16) (230 48 0.16) (160 34 0.14)) do: [:spec | | pts n rx ry |
		rx := spec first. ry := spec second. n := 44.
		pts := (1 to: n) collect: [:i | | a | a := (i - 1) / n * 2 * Float pi. (960 + (a cos * rx)) @ (790 + (a sin * ry)) ].
		c setPaint: ((Color black) alpha: (spec third)).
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
				nc roundRect: ((lp x + 8) @ (lp y - 26) corner: ((lp x + 18 + (nc widthOf: text size: size)) @ (lp y + 12))) radius: 6 color: ((Color black) alpha: a * 0.45) on: c.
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
