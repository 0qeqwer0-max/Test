"
numbered circle badge (1, 2, 3 ...) for step markers
Fluent builder for the badge visual (the former class-side method MKCharts class>>badge:). Setters: number, at, color, start. start: defaults to 0.
"
Class {
	#name : 'MKBadgeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBadgeVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKBadgeVisual >> number: aValue [
	args at: #number put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKBadgeVisual >> build [
	^ self badge: (self param: #tl) number: (self param: #number) at: (self param: #at) color: (self param: #color) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKBadgeVisual >> badge: tl number: k at: p color: c start: t [
	"numbered circle badge (1, 2, 3 ...) for step markers"
	| d l |
	d := MKMob circle: 24. d at: p. d stroke: c. d fill: (c alpha: 0.25). d width: 3. tl add: d. (Smalltalk at: #MKDevVisuals) fade: d tl: tl from: t to: nil.
	l := (Smalltalk at: #MKDevVisuals) label: k printString size: 28 color: Color white at: p. tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil. ^ d
]
