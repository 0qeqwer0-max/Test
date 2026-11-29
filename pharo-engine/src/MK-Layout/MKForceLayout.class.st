"
d3-force style simulation layout (many-body repulsion, link springs, centring). compute answers an Array of snapshots, each an Array of n points centred on 0@0. Built with MKForceLayout nodes:edges:radius:every:.
"
Class {
	#name : 'MKForceLayout',
	#superclass : 'MKLayout',
	#instVars : [
		'n',
		'es',
		'r',
		'ev'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKForceLayout class >> nodes: n edges: es radius: r every: ev [
	^ self new setUp: { n. es. r. ev }
]

{ #category : 'initialization' }
MKForceLayout >> setUp: args [
	n := args at: 1. es := args at: 2. r := args at: 3. ev := args at: 4
]

{ #category : 'layout' }
MKForceLayout >> compute [
	"d3-force style simulation (many-body repulsion, link springs, centring, velocityDecay 0.6, alpha decays to alphaMin 0.001 over 300 ticks). Returns an Array of snapshots; each snapshot is an Array of n points (pixels, centred on 0@0), taken every 20 ticks"
	| px py vx vy alpha decay snaps |
	px := (1 to: n) collect: [:i | | rad ang | rad := 18 * (0.5 + i) sqrt * (r / 120). ang := i * 2.399963. rad * ang cos ].
	py := (1 to: n) collect: [:i | | rad ang | rad := 18 * (0.5 + i) sqrt * (r / 120). ang := i * 2.399963. rad * ang sin ].
	px := px asArray. py := py asArray. vx := Array new: n withAll: 0. vy := Array new: n withAll: 0.
	alpha := 1.0. decay := 1 - (0.001 raisedTo: 1 / 300). snaps := OrderedCollection new. snaps add: ((1 to: n) collect: [:i | (px at: i)@(py at: i) ]).
	1 to: 200 do: [:tick |
		alpha := alpha + ((0 - alpha) * decay).
		es do: [:e | | a b dx dy d f |
			a := e first. b := e at: 2. dx := (px at: b) - (px at: a). dy := (py at: b) - (py at: a). d := ((dx * dx) + (dy * dy)) sqrt max: 0.01.
			f := (d - (r * 1.3)) / d * 0.3 * alpha.
			vx at: b put: (vx at: b) - (dx * f * 0.5). vy at: b put: (vy at: b) - (dy * f * 0.5). vx at: a put: (vx at: a) + (dx * f * 0.5). vy at: a put: (vy at: a) + (dy * f * 0.5) ].
		1 to: n do: [:i | i + 1 to: n do: [:j | | dx dy d2 f |
			dx := (px at: j) - (px at: i). dy := (py at: j) - (py at: i). d2 := ((dx * dx) + (dy * dy)) max: 25.
			f := (r * r * 3.0) * alpha / d2.
			vx at: j put: (vx at: j) + (dx * f / d2 sqrt). vy at: j put: (vy at: j) + (dy * f / d2 sqrt). vx at: i put: (vx at: i) - (dx * f / d2 sqrt). vy at: i put: (vy at: i) - (dy * f / d2 sqrt) ] ].
		1 to: n do: [:i | vx at: i put: (vx at: i) - ((px at: i) * 0.02 * alpha). vy at: i put: (vy at: i) - ((py at: i) * 0.02 * alpha).
			vx at: i put: (vx at: i) * 0.6. vy at: i put: (vy at: i) * 0.6. px at: i put: (px at: i) + (vx at: i). py at: i put: (py at: i) + (vy at: i) ].
		tick \\ ev = 0 ifTrue: [ snaps add: ((1 to: n) collect: [:i | (px at: i)@(py at: i) ]) ] ].
	^ snaps asArray
]
