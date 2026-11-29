"
pointer marker: arrow pointing up at the cell plus its name; a group, move it with MKShift
Fluent builder for the pointer visual (the former class-side method MKDevVisuals class>>pointer:). Setters: label, at, color.
"
Class {
	#name : 'MKPointerVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKPointerVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKPointerVisual >> label: aValue [
	args at: #label put: aValue
]

{ #category : 'parameters' }
MKPointerVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKPointerVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'operations' }
MKPointerVisual >> build [
	^ self pointer: (self param: #tl) label: (self param: #label) at: (self param: #at) color: (self param: #color)
]

{ #category : 'private' }
MKPointerVisual >> pointer: tl label: s at: p color: c [
	"pointer marker: arrow pointing up at the cell plus its name; a group, move it with MKShift"
	| g a l |
	g := MKMob new. a := MKMob arrow: p x@(p y + 56) to: p x@(p y + 6). a stroke: c. a width: 4. g add: a.
	l := self label: s size: 26 color: c at: p x@(p y + 80). g add: l. tl add: g. ^ g
]
