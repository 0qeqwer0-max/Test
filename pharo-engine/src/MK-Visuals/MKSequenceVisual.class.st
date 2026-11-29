"
sequence / request-response diagram: actor boxes, lifelines, arrows with labels, a packet dot travels each arrow. messages {from. to. label}. Returns the end time
Fluent builder for the sequence visual (the former class-side method MKDevVisuals class>>sequence:). Setters: actors, messages, at, width, height, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKSequenceVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKSequenceVisual class >> home [
	^ MKDevVisuals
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

{ #category : 'operations' }
MKSequenceVisual >> build [
	^ self sequence: (self param: #tl) actors: (self param: #actors) messages: (self param: #messages) at: (self param: #at) width: (self param: #width) height: (self param: #height) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKSequenceVisual >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	"sequence / request-response diagram: actor boxes, lifelines, arrows with labels, a packet dot travels each arrow. messages {from. to. label}. Returns the end time"
	| n xs now |
	n := as size. xs := (1 to: n) collect: [:i | pos x + ((i - 0.5) * w / n) ].
	as doWithIndex: [:a :i | | b l ll |
		b := self box: 220 h: 60 at: (xs at: i)@pos y stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.15 g: 0.13 b: 0.08). tl add: b. self fade: b tl: tl from: t to: nil.
		l := self label: a size: 28 color: Color white at: (xs at: i)@pos y. tl add: l. self fade: l tl: tl from: t to: nil.
		ll := MKMob line: (xs at: i)@(pos y + 34) to: (xs at: i)@(pos y + h). ll stroke: (Color r: 0.4 g: 0.45 b: 0.58). ll width: 2. tl add: ll. self fade: ll tl: tl from: t to: nil ].
	now := t + 0.6.
	ms doWithIndex: [:m :k | | y x1 x2 ar lb pk |
		y := pos y + 100 + ((k - 1) * ((h - 120) / (ms size max: 1))). x1 := xs at: m first. x2 := xs at: (m at: 2).
		ar := MKMob arrow: x1@y to: x2@y. ar stroke: ((m at: 2) > m first ifTrue: [ Color r: 0.4 g: 0.85 b: 1 ] ifFalse: [ Color r: 0.5 g: 0.9 b: 0.6 ]). ar width: 4. tl add: ar. self fade: ar tl: tl from: now to: nil.
		lb := self label: (m at: 3) size: 26 color: Color white at: ((x1 + x2) / 2)@(y - 24). tl add: lb. self fade: lb tl: tl from: now to: nil.
		pk := MKMob dot: 10. pk at: x1@y. pk fill: Color white. pk stroke: Color white. tl add: pk. self fade: pk tl: tl from: now to: now + gp.
		tl play: ((MKFollowPath on: pk) path: { x1@y. x2@y } closed: false; dur: gp; rate: #smooth:; yourself) at: now.
		now := now + gp ].
	^ now
]
