"
Venn diagram. ss = { {name. color. centre. radius}. ... } (translucent discs, name outside the disc, away from the middle). ns = { {text. point. color}. ... } labels placed inside overlap regions, shown after the discs
Fluent builder for the venn visual (the former class-side method MKMathVisuals class>>venn:). Setters: sets, notes, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKVennVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKVennVisual class >> home [
	^ MKMathVisuals
]

{ #category : 'parameters' }
MKVennVisual >> sets: aValue [
	args at: #sets put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> notes: aValue [
	args at: #notes put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKVennVisual >> build [
	^ self venn: (self param: #tl) sets: (self param: #sets) notes: (self param: #notes) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKVennVisual >> venn: tl sets: ss notes: ns start: t gap: gp [
	"Venn diagram. ss = { {name. color. centre. radius}. ... } (translucent discs, name outside the disc, away from the middle). ns = { {text. point. color}. ... } labels placed inside overlap regions, shown after the discs"
	| mean |
	mean := (ss inject: 0@0 into: [:a :s | a + (s at: 3) ]) / ss size.
	ss doWithIndex: [:s :i | | d l dir tt c |
		tt := t + ((i - 1) * gp). c := s at: 2.
		d := MKMob circle: (s at: 4). d at: (s at: 3). d stroke: c. d width: 4. d fill: (Color r: c red g: c green b: c blue alpha: 0.28). tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil.
		dir := (s at: 3) - mean. dir := dir = (0@0) ifTrue: [ 0@(-1) ] ifFalse: [ dir / (dir r max: 1) ].
		l := MKDevVisuals label: (s first) size: 34 color: c at: ((s at: 3) + (dir * ((s at: 4) + 30))). l fitAt: ((s at: 3) + (dir * ((s at: 4) + 30)) + ((dir x * ((l textWidth / 2) + 16))@0)). tl add: l. MKDevVisuals fade: l tl: tl from: tt + 0.2 to: nil ].
	ns doWithIndex: [:n :i | | l |
		l := MKDevVisuals label: n first size: 28 color: (n at: 3) at: (n at: 2). tl add: l. MKDevVisuals fade: l tl: tl from: t + (ss size * gp) + ((i - 1) * 0.4) to: nil ].
	^ t + (ss size * gp) + (ns size * 0.4) + 0.5
]
