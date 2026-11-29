"
call stack drawn bottom up; push/pop times per frame (pop nil = stays)
Fluent builder for the stack visual (the former class-side method MKDevVisuals class>>stack:). Setters: frames, at, width, size, push, pop.
Round 4: split into drawFrame:index: with defaults (at 330@900, width 360, size 30) and aliases position:, fontSize:.
"
Class {
	#name : 'MKStackVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKStackVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKStackVisual >> frames: aValue [
	args at: #frames put: aValue
]

{ #category : 'parameters' }
MKStackVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKStackVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKStackVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKStackVisual >> push: aValue [
	args at: #push put: aValue
]

{ #category : 'parameters' }
MKStackVisual >> pop: aValue [
	args at: #pop put: aValue
]

{ #category : 'accessing' }
MKStackVisual >> frames [
	^ self param: #frames
]

{ #category : 'accessing' }
MKStackVisual >> position [
	^ self param: #at default: 330 @ 900
]

{ #category : 'accessing' }
MKStackVisual >> width [
	^ self param: #width default: 360
]

{ #category : 'accessing' }
MKStackVisual >> fontSize [
	^ self param: #size default: 30
]

{ #category : 'accessing' }
MKStackVisual >> pushTimes [
	^ self param: #push
]

{ #category : 'accessing' }
MKStackVisual >> popTimes [
	^ self param: #pop
]

{ #category : 'accessing' }
MKStackVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKStackVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKStackVisual >> fontSize: aValue [
	self size: aValue
]

{ #category : 'operations' }
MKStackVisual >> build [
	self frames doWithIndex: [:name :i | self drawFrame: name index: i ]
]

{ #category : 'private' }
MKStackVisual >> drawFrame: name index: i [
	| box label y pos px |
	pos := self position. px := self fontSize.
	y := pos y - ((i - 1) * px * 2.3).
	box := self box: self width h: px * 1.6 at: pos x @ y stroke: (Color r: 0.45 g: 0.65 b: 1) fill: (Color r: 0.1 g: 0.16 b: 0.3). self timeline add: box.
	label := self label: name size: px color: Color white at: pos x @ y. self timeline add: label.
	self fade: box tl: self timeline from: (self pushTimes at: i) to: (self popTimes at: i).
	self fade: label tl: self timeline from: (self pushTimes at: i) to: (self popTimes at: i)
]
