"
network layer stack (top layer first): each layer is a bar, a packet dot travels down through all of them (encapsulation) then back up; notes are the header added by each layer, shown on the right. Returns end time
Fluent builder for the layers visual (the former class-side method MKDiagrams class>>layers:). Setters: names, notes, at, width, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKLayersVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKLayersVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKLayersVisual >> names: aValue [
	args at: #names put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> notes: aValue [
	args at: #notes put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKLayersVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKLayersVisual >> build [
	^ self layers: (self param: #tl) names: (self param: #names) notes: (self param: #notes) at: (self param: #at) width: (self param: #width) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKLayersVisual >> layers: tl names: ns notes: nts at: pos width: w size: px start: t gap: gp [
	"network layer stack (top layer first): each layer is a bar, a packet dot travels down through all of them (encapsulation) then back up; notes are the header added by each layer, shown on the right. Returns end time"
	| h now dot dn |
	h := px * 2.6. now := t.
	ns doWithIndex: [:n :i | | b l nt y |
		y := pos y + ((i - 1) * (h + 12)) + (h / 2).
		b := (Smalltalk at: #MKDevVisuals) box: w h: h at: (pos x + (w / 2))@y stroke: (Color r: 0.4 g: 0.8 b: 1) fill: (Color r: 0.07 g: 0.12 b: 0.2). tl add: b. (Smalltalk at: #MKDevVisuals) fade: b tl: tl from: t + ((i - 1) * 0.3) to: nil.
		l := (Smalltalk at: #MKDevVisuals) label: n size: px color: Color white at: (pos x + (w / 2))@y. tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t + ((i - 1) * 0.3) to: nil.
		nt := (Smalltalk at: #MKDevVisuals) label: (nts at: i) size: px * 0.8 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (pos x + w + 330)@y. tl add: nt. (Smalltalk at: #MKDevVisuals) fade: nt tl: tl from: now + (ns size * 0.3) + ((i - 1) * gp) to: nil ].
	dot := MKMob dot: 16. dot fill: Color white. dot stroke: Color white. dot at: (pos x + (w / 2))@(pos y + (h / 2)). tl add: dot. (Smalltalk at: #MKDevVisuals) fade: dot tl: tl from: now + (ns size * 0.3) to: now + (ns size * 0.3) + (ns size * gp * 2).
	dn := (1 to: ns size) collect: [:i | (pos x + (w / 2))@(pos y + ((i - 1) * (h + 12)) + (h / 2)) ].
	tl play: ((MKFollowPath on: dot) path: dn , dn reverse closed: false; dur: ns size * gp * 2; rate: #smooth:; yourself) at: now + (ns size * 0.3).
	^ now + (ns size * 0.3) + (ns size * gp * 2) + 0.5
]
