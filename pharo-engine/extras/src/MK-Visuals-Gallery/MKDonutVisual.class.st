"
donut chart. Angles follow d3-shape pie(): k = (2 pi - n*pad) / sum, each arc a0..a1 in data order. Slices appear one by one, percentage labels outside
Fluent builder for the donut visual (the former class-side method MKWidgets class>>donut:). Setters: values, labels, at, outer, inner, start, gap. start: defaults to 0.
Round 7: split into slicePolygon:to:, drawSlice:from:to:total: with defaults (outer 220, inner 120, start 0, gap 0.5) and aliases centre:, stagger:.
"
Class {
	#name : 'MKDonutVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKDonutVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKDonutVisual >> values: aValue [
	args at: #values put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> labels: aValue [
	args at: #labels put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> outer: aValue [
	args at: #outer put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> inner: aValue [
	args at: #inner put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKDonutVisual >> values [
	^ self param: #values
]

{ #category : 'accessing' }
MKDonutVisual >> labels [
	^ self param: #labels
]

{ #category : 'accessing' }
MKDonutVisual >> centre [
	^ self param: #at
]

{ #category : 'accessing' }
MKDonutVisual >> outerRadius [
	^ self param: #outer default: 220
]

{ #category : 'accessing' }
MKDonutVisual >> innerRadius [
	^ self param: #inner default: 120
]

{ #category : 'accessing' }
MKDonutVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKDonutVisual >> stepSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'accessing' }
MKDonutVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKDonutVisual >> centre: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKDonutVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKDonutVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKDonutVisual >> palette [
	^ { Color r: 0.4 g: 0.7 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }
]

{ #category : 'private' }
MKDonutVisual >> slicePadding [
	^ 0.04
]

{ #category : 'operations' }
MKDonutVisual >> build [
	"angles follow d3-shape pie(): k = (2 pi - n*pad) / sum"
	| a0 k tot |
	tot := self values sum. k := ((2 * Float pi) - (self values size * self slicePadding)) / tot. a0 := Float pi / -2.
	self values doWithIndex: [:v :i | | a1 |
		a1 := a0 + (v * k).
		self drawSlice: i from: a0 to: a1 total: tot.
		a0 := a1 + self slicePadding ].
	^ self startTime + (self values size * self stepSeconds) + 0.5
]

{ #category : 'private' }
MKDonutVisual >> slicePolygon: a0 to: a1 [
	| pts c ro ri |
	c := self centre. ro := self outerRadius. ri := self innerRadius.
	pts := OrderedCollection new.
	0 to: 24 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ro * a cos) @ (ro * a sin)) ].
	24 to: 0 by: -1 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ri * a cos) @ (ri * a sin)) ].
	^ pts asArray
]

{ #category : 'private' }
MKDonutVisual >> drawSlice: i from: a0 to: a1 total: tot [
	| sl mid lb col tt tl c ro v |
	tl := self timeline. c := self centre. ro := self outerRadius. v := self values at: i.
	col := self palette at: (i - 1) \\ self palette size + 1. tt := self startTime + ((i - 1) * self stepSeconds).
	sl := MKMob polygon: (self slicePolygon: a0 to: a1). sl fill: col. sl stroke: col. sl width: 2. tl add: sl. self dev fade: sl tl: tl from: tt to: nil.
	mid := (a0 + a1) / 2.
	lb := self dev label: (self labels at: i), ' ', (v / tot * 100) rounded printString, '%' size: 28 color: Color white at: c + (((ro + 110) * mid cos) @ ((ro + 50) * mid sin)). tl add: lb. self dev fade: lb tl: tl from: tt + 0.2 to: nil
]
