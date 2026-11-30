"
Answer of a layout strategy. positions: id -> centre point; sizes: id -> w@h; routes: edge key -> points. Everything is in frame pixels with y pointing DOWN (the video and Roassal convention); the Graphviz inch / y-up conversion happens once, in MKGraphvizLayout class>>parsePlain:. fittedTo: scales and moves the centres so all boxes lie inside a rectangle.
"
Class {
	#name : 'MKLayoutResult',
	#superclass : 'Object',
	#instVars : [
		'positions',
		'sizes',
		'routes',
		'order',
		'name',
		'usedFallback',
		'warning',
		'scale'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKLayoutResult class >> new [
	^ super new initResult
]

{ #category : 'initialization' }
MKLayoutResult >> initResult [
	positions := Dictionary new. sizes := Dictionary new. routes := Dictionary new. order := OrderedCollection new.
	name := ''. usedFallback := false. warning := ''. scale := 1
]

{ #category : 'accessing' }
MKLayoutResult >> name [
	^ name
]

{ #category : 'accessing' }
MKLayoutResult >> name: aValue [
	name := aValue
]

{ #category : 'accessing' }
MKLayoutResult >> usedFallback [
	^ usedFallback
]

{ #category : 'accessing' }
MKLayoutResult >> usedFallback: aValue [
	usedFallback := aValue
]

{ #category : 'accessing' }
MKLayoutResult >> warning [
	^ warning
]

{ #category : 'accessing' }
MKLayoutResult >> warning: aValue [
	warning := aValue
]

{ #category : 'accessing' }
MKLayoutResult >> scale [
	^ scale
]

{ #category : 'accessing' }
MKLayoutResult >> scale: aValue [
	scale := aValue
]

{ #category : 'accessing' }
MKLayoutResult >> positions [
	"id -> centre point, frame pixels, y DOWN"
	^ positions
]

{ #category : 'accessing' }
MKLayoutResult >> sizes [
	"id -> width @ height in pixels"
	^ sizes
]

{ #category : 'accessing' }
MKLayoutResult >> routes [
	"edge key (from, '->', to) -> array of points in the same space as positions; empty when the engine gave none"
	^ routes
]

{ #category : 'accessing' }
MKLayoutResult >> ids [
	^ order copy
]

{ #category : 'accessing' }
MKLayoutResult >> size [
	^ order size
]

{ #category : 'accessing' }
MKLayoutResult >> includesId: id [
	^ positions includesKey: id
]

{ #category : 'accessing' }
MKLayoutResult >> at: id [
	^ positions at: id
]

{ #category : 'accessing' }
MKLayoutResult >> sizeOf: id [
	^ sizes at: id ifAbsent: [ 0 @ 0 ]
]

{ #category : 'accessing' }
MKLayoutResult >> at: id put: aPoint [
	(positions includesKey: id) ifFalse: [ order add: id ].
	positions at: id put: aPoint
]

{ #category : 'accessing' }
MKLayoutResult >> at: id put: aPoint size: aSize [
	self at: id put: aPoint. sizes at: id put: aSize
]

{ #category : 'accessing' }
MKLayoutResult >> routeKey: a to: b [
	^ a, '->', b
]

{ #category : 'accessing' }
MKLayoutResult >> routeFrom: a to: b [
	^ routes at: (self routeKey: a to: b) ifAbsent: [ #() ]
]

{ #category : 'geometry' }
MKLayoutResult >> bounds [
	"rectangle that contains every node box (centre +- size / 2)"
	| x0 y0 x1 y1 |
	order isEmpty ifTrue: [ ^ 0 @ 0 corner: 0 @ 0 ].
	x0 := y0 := Float infinity. x1 := y1 := Float infinity negated.
	order do: [:id | | p s |
		p := positions at: id. s := self sizeOf: id.
		x0 := x0 min: p x - (s x / 2). x1 := x1 max: p x + (s x / 2).
		y0 := y0 min: p y - (s y / 2). y1 := y1 max: p y + (s y / 2) ].
	^ x0 @ y0 corner: x1 @ y1
]

{ #category : 'geometry' }
MKLayoutResult >> copyResult [
	| c |
	c := MKLayoutResult new name: name; usedFallback: usedFallback; warning: warning; scale: scale; yourself.
	order do: [:id | c at: id put: (positions at: id) size: (self sizeOf: id) ].
	routes keysAndValuesDo: [:k :v | c routes at: k put: v copy ].
	^ c
]

{ #category : 'geometry' }
MKLayoutResult >> fittedTo: aRectangle [
	^ self fittedTo: aRectangle maxScale: 1.6
]

{ #category : 'geometry' }
MKLayoutResult >> fittedTo: aRectangle maxScale: maxScale [
	"answers a copy: node CENTRES are scaled uniformly about their own middle and moved so that every node box lies inside aRectangle (box sizes are not scaled). The factor is kept in #scale. Routes are mapped the same way."
	| c x0 y0 x1 y1 mw mh s ctr target mapPoint |
	order isEmpty ifTrue: [ ^ self copyResult ].
	x0 := y0 := Float infinity. x1 := y1 := Float infinity negated. mw := mh := 0.
	order do: [:id | | p sz |
		p := positions at: id. sz := self sizeOf: id.
		x0 := x0 min: p x. x1 := x1 max: p x. y0 := y0 min: p y. y1 := y1 max: p y.
		mw := mw max: sz x. mh := mh max: sz y ].
	s := maxScale.
	(x1 - x0) > 0.001 ifTrue: [ s := s min: (aRectangle width - mw max: 1) / (x1 - x0) ].
	(y1 - y0) > 0.001 ifTrue: [ s := s min: (aRectangle height - mh max: 1) / (y1 - y0) ].
	ctr := (x0 + x1) / 2 @ ((y0 + y1) / 2). target := aRectangle center.
	mapPoint := [:p | target + ((p - ctr) * s) ].
	c := self copyResult. c scale: scale * s.
	order do: [:id | c positions at: id put: (mapPoint value: (positions at: id)) ].
	routes keysAndValuesDo: [:k :v | c routes at: k put: (v collect: mapPoint) ].
	^ c
]

{ #category : 'geometry' }
MKLayoutResult >> spreadApartBy: pad [
	"pushes node boxes apart (along the axis of smaller overlap) until no two boxes closer than pad overlap, at most 120 passes; answers self. Routes are not updated, they are only valid before this call."
	120 timesRepeat: [ | moved |
		moved := false.
		1 to: order size do: [:i | i + 1 to: order size do: [:j | | a b dx dy ox oy sa sb |
			a := order at: i. b := order at: j. sa := self sizeOf: a. sb := self sizeOf: b.
			dx := (positions at: b) x - (positions at: a) x. dy := (positions at: b) y - (positions at: a) y.
			ox := (sa x + sb x / 2 + pad) - dx abs. oy := (sa y + sb y / 2 + pad) - dy abs.
			(ox > 0 and: [ oy > 0 ]) ifTrue: [
				moved := true.
				ox < oy
					ifTrue: [ | d | d := (dx >= 0 ifTrue: [ 1 ] ifFalse: [ -1 ]) * (ox / 2 + 1). positions at: a put: (positions at: a) - (d @ 0). positions at: b put: (positions at: b) + (d @ 0) ]
					ifFalse: [ | d | d := (dy >= 0 ifTrue: [ 1 ] ifFalse: [ -1 ]) * (oy / 2 + 1). positions at: a put: (positions at: a) - (0 @ d). positions at: b put: (positions at: b) + (0 @ d) ] ] ] ].
		moved ifFalse: [ ^ self ] ]
]

{ #category : 'printing' }
MKLayoutResult >> printOn: aStream [
	aStream nextPutAll: 'MKLayoutResult(', name, ', ', order size printString, ' nodes'. usedFallback ifTrue: [ aStream nextPutAll: ', fallback' ]. aStream nextPut: $)
]
