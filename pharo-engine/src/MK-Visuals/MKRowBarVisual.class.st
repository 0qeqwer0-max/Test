"
Fluent builder for the rowBar visual (the former class-side method MKDevVisuals class>>rowBar:). Setters: at, width, height, from, to, color.
"
Class {
	#name : 'MKRowBarVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKRowBarVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKRowBarVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKRowBarVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKRowBarVisual >> height: aValue [
	args at: #height put: aValue
]

{ #category : 'parameters' }
MKRowBarVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKRowBarVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKRowBarVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'operations' }
MKRowBarVisual >> build [
	^ self rowBar: (self param: #tl) at: (self param: #at) width: (self param: #width) height: (self param: #height) from: (self param: #from) to: (self param: #to) color: (self param: #color)
]

{ #category : 'private' }
MKRowBarVisual >> rowBar: tl at: pos width: w height: h from: t0 to: t1 color: c [
	| b |
	b := self box: w h: h at: pos stroke: c fill: (c alpha: 0.15). tl add: b. self fade: b tl: tl from: t0 to: t1. ^ b
]
