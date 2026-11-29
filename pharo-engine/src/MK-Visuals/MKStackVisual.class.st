"
call stack drawn bottom up; push/pop times per frame (pop nil = stays)
Fluent builder for the stack visual (the former class-side method MKDevVisuals class>>stack:). Setters: frames, at, width, size, push, pop.
"
Class {
	#name : 'MKStackVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKStackVisual class >> home [
	^ MKDevVisuals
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

{ #category : 'operations' }
MKStackVisual >> build [
	^ self stack: (self param: #tl) frames: (self param: #frames) at: (self param: #at) width: (self param: #width) size: (self param: #size) push: (self param: #push) pop: (self param: #pop)
]

{ #category : 'private' }
MKStackVisual >> stack: tl frames: names at: pos width: w size: px push: pushTimes pop: popTimes [
	"call stack drawn bottom up; push/pop times per frame (pop nil = stays)"
	names doWithIndex: [:nm :i | | b l y |
		y := pos y - ((i - 1) * px * 2.3).
		b := self box: w h: px * 1.6 at: pos x@y stroke: (Color r: 0.45 g: 0.65 b: 1) fill: (Color r: 0.1 g: 0.16 b: 0.3). tl add: b.
		l := self label: nm size: px color: Color white at: pos x@y. tl add: l.
		self fade: b tl: tl from: (pushTimes at: i) to: (popTimes at: i). self fade: l tl: tl from: (pushTimes at: i) to: (popTimes at: i) ]
]
