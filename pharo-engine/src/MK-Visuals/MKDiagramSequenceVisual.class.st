"
sequence diagram v2 (mermaid svgDraw ideas: activation rectangles on the lifeline, offset 10px per nesting level; self calls draw a loop to the right). messages {from. to. label. kind} kind = #call (opens an activation on the target), #return (dashed-look arrow, closes the sender's activation), #self (self call: loop, opens a nested activation). Returns end time
Fluent builder for the sequence visual (the former class-side method MKDiagrams class>>sequence:). Setters: actors, messages, at, width, height, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKDiagramSequenceVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKDiagramSequenceVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> actors: aValue [
	args at: #actors put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> messages: aValue [
	args at: #messages put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> height: aValue [
	args at: #height put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKDiagramSequenceVisual >> build [
	^ self sequence: (self param: #tl) actors: (self param: #actors) messages: (self param: #messages) at: (self param: #at) width: (self param: #width) height: (self param: #height) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKDiagramSequenceVisual >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	"sequence diagram v2 (mermaid svgDraw ideas: activation rectangles on the lifeline, offset 10px per nesting level; self calls draw a loop to the right). messages {from. to. label. kind} kind = #call (opens an activation on the target), #return (dashed-look arrow, closes the sender's activation), #self (self call: loop, opens a nested activation). Returns end time"
	| n xs now acts rowH ys |
	n := as size. xs := (1 to: n) collect: [:i | pos x + ((i - 0.5) * w / n) ]. rowH := (h - 140) / (ms size max: 1).
	as doWithIndex: [:a :i | | b l ll |
		b := (Smalltalk at: #MKDevVisuals) box: 230 h: 60 at: (xs at: i)@pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. (Smalltalk at: #MKDevVisuals) fade: b tl: tl from: t to: nil.
		l := (Smalltalk at: #MKDevVisuals) label: a size: 28 color: Color white at: (xs at: i)@pos y. tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil.
		ll := MKMob line: (xs at: i)@(pos y + 34) to: (xs at: i)@(pos y + h). ll stroke: (Color r: 0.35 g: 0.4 b: 0.52). ll width: 2. tl add: ll. (Smalltalk at: #MKDevVisuals) fade: ll tl: tl from: t to: nil ].
	acts := Dictionary new. "actor index -> stack of {startTime. startY. level}"
	now := t + 0.6. ys := OrderedCollection new.
	ms doWithIndex: [:m :k | | y x1 x2 kind lb col act |
		y := pos y + 110 + ((k - 1) * rowH). kind := m size > 3 ifTrue: [ m at: 4 ] ifFalse: [ #call ].
		x1 := xs at: m first. x2 := xs at: (m at: 2). col := kind = #return ifTrue: [ Color r: 0.5 g: 0.9 b: 0.6 ] ifFalse: [ Color r: 0.4 g: 0.85 b: 1 ].
		kind = #self
			ifTrue: [ | lvl |
				lvl := (acts at: m first ifAbsent: [ #() ]) size. x1 := x1 + (10 * lvl).
				self path: tl pts: (self rounded: { x1@y. (x1 + 70)@y. (x1 + 70)@(y + 34). (x1 + 10)@(y + 34) } radius: 10) color: col width: 4 head: true from: now.
				lb := (Smalltalk at: #MKDevVisuals) label: (m at: 3) size: 24 color: Color white at: (x1 + 190)@(y + 17 - 12) ]
			ifFalse: [ | a b |
				a := x1 + (kind = #return ifTrue: [ 10 * ((acts at: m first ifAbsent: [ #() ]) size) ] ifFalse: [ 0 ]). b := x2 + (kind = #return ifTrue: [ 0 ] ifFalse: [ 10 * ((acts at: (m at: 2) ifAbsent: [ #() ]) size) ]).
				self path: tl pts: { a@y. b@y } color: col width: 4 head: true from: now.
				lb := (Smalltalk at: #MKDevVisuals) label: (m at: 3) size: 24 color: (kind = #return ifTrue: [ Color r: 0.7 g: 0.9 b: 0.75 ] ifFalse: [ Color white ]) at: ((x1 + x2) / 2)@(y - 22) ].
		tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: now to: nil.
		"activations"
		(kind = #call or: [ kind = #self ]) ifTrue: [ (acts at: (m at: 2) ifAbsentPut: [ OrderedCollection new ]) add: { now. y. (acts at: (m at: 2)) size } ].
		kind = #return ifTrue: [ | st |
			st := acts at: m first ifAbsent: [ nil ].
			(st notNil and: [ st notEmpty ]) ifTrue: [ | s r | s := st removeLast.
				r := MKMob rect: 18 h: y - (s at: 2). r at: ((xs at: m first) + (10 * (s at: 3)))@((y + (s at: 2)) / 2). r stroke: (Color r: 0.95 g: 0.78 b: 0.3). r fill: (Color r: 0.35 g: 0.3 b: 0.12). r width: 2. tl add: r. (Smalltalk at: #MKDevVisuals) fade: r tl: tl from: (s first) to: nil ] ].
		now := now + gp ].
	^ now + 0.5
]
