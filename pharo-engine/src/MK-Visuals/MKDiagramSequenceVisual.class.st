"
sequence diagram v2 (mermaid svgDraw ideas: activation rectangles on the lifeline, offset 10px per nesting level; self calls draw a loop to the right). messages {from. to. label. kind} kind = #call (opens an activation on the target), #return (dashed-look arrow, closes the sender's activation), #self (self call: loop, opens a nested activation). Returns end time
Fluent builder for the sequence visual (the former class-side method MKDiagrams class>>sequence:). Setters: actors, messages, at, width, height, start, gap. start: defaults to 0.
Round 6: split into drawActor:index:, drawMessage:index:at: and openOrCloseActivation:kind:y:at: with defaults (at 60@240, width 900, height 620, start 0, gap 0.9) and aliases position:, stagger:.
"
Class {
	#name : 'MKDiagramSequenceVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'activations'
	],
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

{ #category : 'accessing' }
MKDiagramSequenceVisual >> actors [
	^ self param: #actors
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> messages [
	^ self param: #messages
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> position [
	^ self param: #at default: 60 @ 240
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> width [
	^ self param: #width default: 900
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> height [
	^ self param: #height default: 620
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> stepSeconds [
	^ self param: #gap default: 0.9
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKDiagramSequenceVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKDiagramSequenceVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> actorX: i [
	^ self position x + ((i - 0.5) * self width / self actors size)
]

{ #category : 'accessing' }
MKDiagramSequenceVisual >> levelOf: actorIndex [
	^ (activations at: actorIndex ifAbsent: [ #() ]) size
]

{ #category : 'operations' }
MKDiagramSequenceVisual >> build [
	| now |
	activations := Dictionary new.
	self actors doWithIndex: [:a :i | self drawActor: a index: i ].
	now := self startTime + 0.6.
	self messages doWithIndex: [:m :k |
		self drawMessage: m index: k at: now.
		now := now + self stepSeconds ].
	^ now + 0.5
]

{ #category : 'private' }
MKDiagramSequenceVisual >> drawActor: a index: i [
	| b l ll x pos t tl |
	pos := self position. t := self startTime. tl := self timeline. x := self actorX: i.
	b := self dev box: 230 h: 60 at: x @ pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. self dev fade: b tl: tl from: t to: nil.
	l := self dev label: a size: 28 color: Color white at: x @ pos y. tl add: l. self dev fade: l tl: tl from: t to: nil.
	ll := MKMob line: x @ (pos y + 34) to: x @ (pos y + self height). ll stroke: (Color r: 0.35 g: 0.4 b: 0.52). ll width: 2. tl add: ll. self dev fade: ll tl: tl from: t to: nil
]

{ #category : 'private' }
MKDiagramSequenceVisual >> drawMessage: m index: k at: now [
	| y x1 x2 kind lb col rowH tl |
	tl := self timeline. rowH := (self height - 140) / (self messages size max: 1).
	y := self position y + 110 + ((k - 1) * rowH). kind := m size > 3 ifTrue: [ m at: 4 ] ifFalse: [ #call ].
	x1 := self actorX: m first. x2 := self actorX: (m at: 2). col := kind = #return ifTrue: [ Color r: 0.5 g: 0.9 b: 0.6 ] ifFalse: [ Color r: 0.4 g: 0.85 b: 1 ].
	kind = #self
		ifTrue: [ | lvl |
			lvl := self levelOf: m first. x1 := x1 + (10 * lvl).
			self path: tl pts: (self rounded: { x1 @ y. (x1 + 70) @ y. (x1 + 70) @ (y + 34). (x1 + 10) @ (y + 34) } radius: 10) color: col width: 4 head: true from: now.
			lb := self dev label: (m at: 3) size: 24 color: Color white at: (x1 + 190) @ (y + 17 - 12) ]
		ifFalse: [ | a b |
			a := x1 + (kind = #return ifTrue: [ 10 * (self levelOf: m first) ] ifFalse: [ 0 ]). b := x2 + (kind = #return ifTrue: [ 0 ] ifFalse: [ 10 * (self levelOf: (m at: 2)) ]).
			self path: tl pts: { a @ y. b @ y } color: col width: 4 head: true from: now.
			lb := self dev label: (m at: 3) size: 24 color: (kind = #return ifTrue: [ Color r: 0.7 g: 0.9 b: 0.75 ] ifFalse: [ Color white ]) at: ((x1 + x2) / 2) @ (y - 22) ].
	tl add: lb. self dev fade: lb tl: tl from: now to: nil.
	self openOrCloseActivation: m kind: kind y: y at: now
]

{ #category : 'private' }
MKDiagramSequenceVisual >> openOrCloseActivation: m kind: kind y: y at: now [
	"call and self calls open an activation on the target; a return closes the sender's"
	| st s r tl |
	tl := self timeline.
	(kind = #call or: [ kind = #self ]) ifTrue: [ (activations at: (m at: 2) ifAbsentPut: [ OrderedCollection new ]) add: { now. y. (activations at: (m at: 2)) size } ].
	kind = #return ifTrue: [
		st := activations at: m first ifAbsent: [ nil ].
		(st notNil and: [ st notEmpty ]) ifTrue: [
			s := st removeLast.
			r := MKMob rect: 18 h: y - (s at: 2). r at: ((self actorX: m first) + (10 * (s at: 3))) @ ((y + (s at: 2)) / 2). r stroke: (Color r: 0.95 g: 0.78 b: 0.3). r fill: (Color r: 0.35 g: 0.3 b: 0.12). r width: 2. tl add: r. self dev fade: r tl: tl from: s first to: nil ] ]
]
