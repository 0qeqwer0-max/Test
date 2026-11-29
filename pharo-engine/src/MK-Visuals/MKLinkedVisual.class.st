"
linked list: value boxes joined by arrows, ends in null
Fluent builder for the linked visual (the former class-side method MKDevVisuals class>>linked:). Setters: values, at, cell, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKLinkedVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKLinkedVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKLinkedVisual >> values: aValue [
	args at: #values put: aValue
]

{ #category : 'parameters' }
MKLinkedVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKLinkedVisual >> cell: aValue [
	args at: #cell put: aValue
]

{ #category : 'parameters' }
MKLinkedVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKLinkedVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKLinkedVisual >> build [
	^ self linked: (self param: #tl) values: (self param: #values) at: (self param: #at) cell: (self param: #cell) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKLinkedVisual >> linked: tl values: vs at: pos cell: cs start: t gap: gp [
	"linked list: value boxes joined by arrows, ends in null"
	| out |
	out := OrderedCollection new.
	vs doWithIndex: [:v :i | | b l tt p |
		p := (pos x + ((i - 1) * cs * 1.9))@pos y. tt := t + ((i - 1) * gp).
		b := self box: cs h: cs * 0.8 at: p stroke: (Color r: 0.95 g: 0.78 b: 0.3) fill: (Color r: 0.2 g: 0.17 b: 0.08). tl add: b. self fade: b tl: tl from: tt to: nil.
		l := self label: v printString size: cs * 0.4 color: Color white at: p. tl add: l. self fade: l tl: tl from: tt to: nil.
		i < vs size ifTrue: [ | ar | ar := MKMob arrow: (p x + (cs / 2) + 4)@p y to: (p x + (cs * 1.9) - (cs / 2) - 6)@p y. ar stroke: (Color r: 0.8 g: 0.85 b: 0.95). ar width: 3. tl add: ar. self fade: ar tl: tl from: tt + (gp * 0.5) to: nil ]
		ifFalse: [ | nl | nl := self label: 'null' size: cs * 0.32 color: (Color r: 0.55 g: 0.6 b: 0.7) at: (p x + (cs * 1.3))@p y. tl add: nl. self fade: nl tl: tl from: tt to: nil ].
		out add: b ].
	^ out asArray
]
