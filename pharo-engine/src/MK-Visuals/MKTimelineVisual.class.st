"
horizontal timeline; milestones {fraction 0..1. date. text}. Alternating above/below labels, line grows, markers pop in. Returns end time
Fluent builder for the timeline visual (the former class-side method MKDiagrams class>>timeline:). Setters: milestones, at, width, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKTimelineVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTimelineVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKTimelineVisual >> milestones: aValue [
	args at: #milestones put: aValue
]

{ #category : 'parameters' }
MKTimelineVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTimelineVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKTimelineVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTimelineVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKTimelineVisual >> build [
	^ self timeline: (self param: #tl) milestones: (self param: #milestones) at: (self param: #at) width: (self param: #width) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKTimelineVisual >> timeline: tl milestones: ms at: pos width: w start: t gap: gp [
	"horizontal timeline; milestones {fraction 0..1. date. text}. Alternating above/below labels, line grows, markers pop in. Returns end time"
	| ln |
	ln := MKMob line: pos to: (pos x + w)@pos y. ln stroke: (Color r: 0.6 g: 0.65 b: 0.75). ln width: 5. tl add: ln. (Smalltalk at: #MKDevVisuals) fade: ln tl: tl from: t to: nil.
	ms doWithIndex: [:m :i | | x d tt up l1 l2 st |
		x := pos x + (m first * w). tt := t + 0.4 + ((i - 1) * gp). up := i odd.
		d := MKMob circle: 18. d at: x@pos y. d stroke: Color white. d fill: (Color r: 0.95 g: 0.78 b: 0.3). tl add: d. (Smalltalk at: #MKDevVisuals) fade: d tl: tl from: tt to: nil.
		st := MKMob line: x@(pos y + (up ifTrue: [ -20 ] ifFalse: [ 20 ])) to: x@(pos y + (up ifTrue: [ -90 ] ifFalse: [ 90 ])). st stroke: (Color r: 0.5 g: 0.55 b: 0.7). st width: 3. tl add: st. (Smalltalk at: #MKDevVisuals) fade: st tl: tl from: tt to: nil.
		l1 := (Smalltalk at: #MKDevVisuals) label: (m at: 2) size: 34 color: (Color r: 0.95 g: 0.78 b: 0.3) at: x@(pos y + (up ifTrue: [ -170 ] ifFalse: [ 170 ])). tl add: l1. (Smalltalk at: #MKDevVisuals) fade: l1 tl: tl from: tt to: nil.
		l2 := (Smalltalk at: #MKDevVisuals) label: (m at: 3) size: 28 color: Color white at: x@(pos y + (up ifTrue: [ -118 ] ifFalse: [ 118 ])). tl add: l2. (Smalltalk at: #MKDevVisuals) fade: l2 tl: tl from: tt to: nil ].
	^ t + 0.4 + (ms size * gp) + 0.5
]
