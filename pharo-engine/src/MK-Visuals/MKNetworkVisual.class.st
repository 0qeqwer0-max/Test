"
network graph laid out by forceLayout:. Nodes slide through the simulation snapshots (gp seconds each), edges fade in once settled. Returns the end time
Fluent builder for the network visual (the former class-side method MKCharts class>>network:). Setters: labels, edges, at, radius, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKNetworkVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKNetworkVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKNetworkVisual >> labels: aValue [
	args at: #labels put: aValue
]

{ #category : 'parameters' }
MKNetworkVisual >> edges: aValue [
	args at: #edges put: aValue
]

{ #category : 'parameters' }
MKNetworkVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKNetworkVisual >> radius: aValue [
	args at: #radius put: aValue
]

{ #category : 'parameters' }
MKNetworkVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKNetworkVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKNetworkVisual >> build [
	^ self network: (self param: #tl) labels: (self param: #labels) edges: (self param: #edges) at: (self param: #at) radius: (self param: #radius) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKNetworkVisual >> network: tl labels: ls edges: es at: c radius: r start: t gap: gp [
	"network graph laid out by forceLayout:. Nodes slide through the simulation snapshots (gp seconds each), edges fade in once settled. Returns the end time"
	| snaps nodes now |
	snaps := self forceLayout: ls size edges: es radius: r every: 4. nodes := OrderedCollection new.
	ls doWithIndex: [:s :i | | d l g |
		d := MKMob circle: 34. d stroke: (Color r: 0.4 g: 0.8 b: 1). d fill: (Color r: 0.1 g: 0.2 b: 0.35). d width: 3. d at: c + ((snaps first) at: i). tl add: d. (Smalltalk at: #MKDevVisuals) fade: d tl: tl from: t to: nil.
		l := (Smalltalk at: #MKDevVisuals) label: s size: 26 color: Color white at: c + ((snaps first) at: i). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil. nodes add: { d. l } ].
	now := t + 0.6.
	2 to: snaps size do: [:k | nodes doWithIndex: [:nd :i | | dl |
		dl := ((snaps at: k) at: i) - ((snaps at: k - 1) at: i).
		nd do: [:m | tl play: ((MKShift on: m) by: dl; dur: gp; rate: #smooth:; yourself) at: now ] ]. now := now + gp ].
	"edges follow the nodes: one straight segment per snapshot, visible only while that snapshot holds (hard cut)"
	es do: [:e | 2 to: snaps size + 1 do: [:k | | sn a b ln t0 t1 u ks |
		sn := snaps at: (k min: snaps size). a := c + (sn at: e first). b := c + (sn at: (e at: 2)). u := (b - a) / ((b - a) r max: 0.01).
		ln := MKMob line: a + (u * 34) to: b - (u * 34). ln stroke: (Color r: 0.6 g: 0.7 b: 0.9). ln width: 3. tl add: ln.
		t0 := t + 0.6 + ((k - 2) * gp). t1 := k > snaps size ifTrue: [ t0 + 100 ] ifFalse: [ t0 + gp ].
		(Smalltalk at: #MKWidgets) show: ln tl: tl from: (k = 2 ifTrue: [ t ] ifFalse: [ t0 ]) to: (k > snaps size ifTrue: [ nil ] ifFalse: [ t1 ]) ] ].
	^ now + 1
]
