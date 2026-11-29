"
donut chart. Angles follow d3-shape pie(): k = (2 pi - n*pad) / sum, each arc a0..a1 in data order. Slices appear one by one, percentage labels outside
Fluent builder for the donut visual (the former class-side method MKWidgets class>>donut:). Setters: values, labels, at, outer, inner, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKDonutVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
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

{ #category : 'operations' }
MKDonutVisual >> build [
	^ self donut: (self param: #tl) values: (self param: #values) labels: (self param: #labels) at: (self param: #at) outer: (self param: #outer) inner: (self param: #inner) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKDonutVisual >> donut: tl values: vs labels: ls at: c outer: ro inner: ri start: t gap: gp [
	"donut chart. Angles follow d3-shape pie(): k = (2 pi - n*pad) / sum, each arc a0..a1 in data order. Slices appear one by one, percentage labels outside"
	| tot a0 pal k pad |
	pal := { Color r: 0.4 g: 0.7 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }.
	tot := vs sum. pad := 0.04. k := ((2 * Float pi) - (vs size * pad)) / tot. a0 := Float pi / -2.
	vs doWithIndex: [:v :i | | a1 pts sl mid lb col tt |
		a1 := a0 + (v * k). col := pal at: (i - 1) \\ pal size + 1. tt := t + ((i - 1) * gp).
		pts := OrderedCollection new.
		0 to: 24 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ro * a cos)@(ro * a sin)) ].
		24 to: 0 by: -1 do: [:j | | a | a := a0 + ((a1 - a0) * j / 24). pts add: c + ((ri * a cos)@(ri * a sin)) ].
		sl := MKMob polygon: pts asArray. sl fill: col. sl stroke: col. sl width: 2. tl add: sl. (Smalltalk at: #MKDevVisuals) fade: sl tl: tl from: tt to: nil.
		mid := (a0 + a1) / 2.
		lb := (Smalltalk at: #MKDevVisuals) label: (ls at: i), ' ', (v / tot * 100) rounded printString, '%' size: 28 color: Color white at: c + (((ro + 110) * mid cos)@((ro + 50) * mid sin)). tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: tt + 0.2 to: nil.
		a0 := a1 + pad ].
	^ t + (vs size * gp) + 0.5
]
