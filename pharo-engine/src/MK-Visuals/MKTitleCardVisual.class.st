"
big title with a growing gold underline and a smaller subtitle
Fluent builder for the titleCard visual (the former class-side method MKTransitions class>>titleCard:). Setters: title, sub, at, start. start: defaults to 0.
"
Class {
	#name : 'MKTitleCardVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTitleCardVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKTitleCardVisual >> title: aValue [
	args at: #title put: aValue
]

{ #category : 'parameters' }
MKTitleCardVisual >> sub: aValue [
	args at: #sub put: aValue
]

{ #category : 'parameters' }
MKTitleCardVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTitleCardVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKTitleCardVisual >> build [
	^ self titleCard: (self param: #tl) title: (self param: #title) sub: (self param: #sub) at: (self param: #at) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKTitleCardVisual >> titleCard: tl title: ti sub: sb at: p start: t [
	"big title with a growing gold underline and a smaller subtitle"
	| l1 l2 ul |
	l1 := (Smalltalk at: #MKDevVisuals) label: ti size: 90 color: Color white at: p. tl add: l1. (Smalltalk at: #MKDevVisuals) fade: l1 tl: tl from: t to: nil.
	ul := MKMob line: (p x - (l1 textWidth / 2))@(p y + 80) to: (p x + (l1 textWidth / 2))@(p y + 80). ul stroke: (Color r: 0.95 g: 0.78 b: 0.3). ul width: 6. tl add: ul. tl play: ((MKCreate on: ul) dur: 0.8; yourself) at: t + 0.3.
	l2 := (Smalltalk at: #MKDevVisuals) label: sb size: 40 color: (Color r: 0.65 g: 0.7 b: 0.82) at: p x@(p y + 140). tl add: l2. (Smalltalk at: #MKDevVisuals) fade: l2 tl: tl from: t + 0.6 to: nil. ^ l1
]
