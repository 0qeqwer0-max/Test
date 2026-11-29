"
sequence / request-response diagram: actor boxes, lifelines, arrows with labels, a packet dot travels each arrow. messages {from. to. label}. Returns the end time
Fluent builder for the sequence visual (the former class-side method MKDevVisuals class>>sequence:). Setters: actors, messages, at, width, height, start, gap. start: defaults to 0.
Round 4: split into drawActor:index: and drawMessage:index:at: with defaults (at 60@230, width 1100, height 640, start 0, gap 1) and aliases position:, stagger:. MKDiagramSequenceVisual (with #call/#self/#return kinds) is not split.
"
Class {
	#name : 'MKSequenceVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKSequenceVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKSequenceVisual >> actors: aValue [
	args at: #actors put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> messages: aValue [
	args at: #messages put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> height: aValue [
	args at: #height put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKSequenceVisual >> actors [
	^ self param: #actors
]

{ #category : 'accessing' }
MKSequenceVisual >> messages [
	^ self param: #messages
]

{ #category : 'accessing' }
MKSequenceVisual >> position [
	^ self param: #at default: 60 @ 230
]

{ #category : 'accessing' }
MKSequenceVisual >> width [
	^ self param: #width default: 1100
]

{ #category : 'accessing' }
MKSequenceVisual >> height [
	^ self param: #height default: 640
]

{ #category : 'accessing' }
MKSequenceVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKSequenceVisual >> stepSeconds [
	^ self param: #gap default: 1
]

{ #category : 'accessing' }
MKSequenceVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKSequenceVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKSequenceVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'accessing' }
MKSequenceVisual >> actorX: i [
	^ self position x + ((i - 0.5) * self width / self actors size)
]

{ #category : 'operations' }
MKSequenceVisual >> build [
	| now |
	self actors doWithIndex: [:a :i | self drawActor: a index: i ].
	now := self startTime + 0.6.
	self messages doWithIndex: [:m :k |
		self drawMessage: m index: k at: now.
		now := now + self stepSeconds ].
	^ now
]

{ #category : 'private' }
MKSequenceVisual >> drawActor: a index: i [
	| b l ll x pos t tl |
	pos := self position. t := self startTime. tl := self timeline. x := self actorX: i.
	b := self box: 220 h: 60 at: x @ pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. self fade: b tl: tl from: t to: nil.
	l := self label: a size: 28 color: Color white at: x @ pos y. tl add: l. self fade: l tl: tl from: t to: nil.
	ll := MKMob line: x @ (pos y + 34) to: x @ (pos y + self height). ll stroke: (Color r: 0.4 g: 0.45 b: 0.58). ll width: 2. tl add: ll. self fade: ll tl: tl from: t to: nil
]

{ #category : 'private' }
MKSequenceVisual >> drawMessage: m index: k at: now [
	| y x1 x2 ar lb pk tl pos h gp |
	tl := self timeline. pos := self position. h := self height. gp := self stepSeconds.
	y := pos y + 100 + ((k - 1) * ((h - 120) / (self messages size max: 1))). x1 := self actorX: m first. x2 := self actorX: (m at: 2).
	ar := MKMob arrow: x1 @ y to: x2 @ y. ar stroke: ((m at: 2) > m first ifTrue: [ Color r: 0.4 g: 0.85 b: 1 ] ifFalse: [ Color r: 0.5 g: 0.9 b: 0.6 ]). ar width: 4. tl add: ar. self fade: ar tl: tl from: now to: nil.
	lb := self label: (m at: 3) size: 26 color: Color white at: ((x1 + x2) / 2) @ (y - 24). tl add: lb. self fade: lb tl: tl from: now to: nil.
	pk := MKMob dot: 10. pk at: x1 @ y. pk fill: Color white. pk stroke: Color white. tl add: pk. self fade: pk tl: tl from: now to: now + gp.
	tl play: ((MKFollowPath on: pk) path: { x1 @ y. x2 @ y } closed: false; dur: gp; rate: #smooth:; yourself) at: now
]
