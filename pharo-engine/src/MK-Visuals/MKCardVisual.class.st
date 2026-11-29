"
card: rounded box, gold title, grey body line. sz = {w. h}
Fluent builder for the card visual (the former class-side method MKWidgets class>>card:). Setters: title, body, at, size, start. start: defaults to 0.
"
Class {
	#name : 'MKCardVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKCardVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKCardVisual >> title: aValue [
	args at: #title put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> body: aValue [
	args at: #body put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKCardVisual >> build [
	^ self card: (self param: #tl) title: (self param: #title) body: (self param: #body) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKCardVisual >> card: tl title: ti body: bd at: p size: sz start: t [
	"card: rounded box, gold title, grey body line. sz = {w. h}"
	| b l1 l2 |
	b := (Smalltalk at: #MKDevVisuals) box: sz first h: (sz at: 2) at: p stroke: (Color r: 0.35 g: 0.45 b: 0.7) fill: (Color r: 0.09 g: 0.12 b: 0.2). tl add: b. (Smalltalk at: #MKDevVisuals) fade: b tl: tl from: t to: nil.
	l1 := (Smalltalk at: #MKDevVisuals) label: ti size: 34 color: (Color r: 0.95 g: 0.78 b: 0.3) at: p x@(p y - 26). tl add: l1. (Smalltalk at: #MKDevVisuals) fade: l1 tl: tl from: t to: nil.
	l2 := (Smalltalk at: #MKDevVisuals) label: bd size: 26 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x@(p y + 30). tl add: l2. (Smalltalk at: #MKDevVisuals) fade: l2 tl: tl from: t to: nil.
	l2 fitScale: sz first - 40. ^ b
]
