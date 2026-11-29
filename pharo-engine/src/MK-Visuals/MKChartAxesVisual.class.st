"
axes with d3-style nice ticks and tick labels. org = bottom-left corner, sz = {w. h}, xr / yr = {min. max}. Returns a block [:x :y | screen point]
Fluent builder for the axes visual (the former class-side method MKCharts class>>axes:). Setters: x, y, at, size, count, start, showX. start: defaults to 0.
"
Class {
	#name : 'MKChartAxesVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKChartAxesVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKChartAxesVisual >> x: aValue [
	args at: #x put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> y: aValue [
	args at: #y put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> count: aValue [
	args at: #count put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKChartAxesVisual >> showX: aValue [
	args at: #showX put: aValue
]

{ #category : 'operations' }
MKChartAxesVisual >> build [
	^ self axes: (self param: #tl) x: (self param: #x) y: (self param: #y) at: (self param: #at) size: (self param: #size) count: (self param: #count) start: (self param: #start default: 0) showX: (self param: #showX)
]

{ #category : 'private' }
MKChartAxesVisual >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: sx [
	"axes with d3-style nice ticks and tick labels. org = bottom-left corner, sz = {w. h}, xr / yr = {min. max}. Returns a block [:x :y | screen point]"
	| w h map ax ay now |
	w := sz first. h := sz at: 2.
	map := [:x :y | (org x + (((x - xr first) / (xr last - xr first)) * w))@(org y - (((y - yr first) / (yr last - yr first)) * h)) ].
	ax := MKMob arrow: org to: (org x + w + 30)@org y. ax stroke: (Color r: 0.7 g: 0.75 b: 0.9). ax width: 3. tl add: ax. (Smalltalk at: #MKDevVisuals) fade: ax tl: tl from: t to: nil.
	ay := MKMob arrow: org to: org x@(org y - h - 30). ay stroke: (Color r: 0.7 g: 0.75 b: 0.9). ay width: 3. tl add: ay. (Smalltalk at: #MKDevVisuals) fade: ay tl: tl from: t to: nil.
	(sx ifTrue: [ self niceTicks: xr first to: xr last count: cnt ] ifFalse: [ #() ]) do: [:v | | p tk lb |
		p := map value: v value: yr first.
		tk := MKMob line: p to: p x@(p y + 10). tk stroke: (Color r: 0.7 g: 0.75 b: 0.9). tk width: 2. tl add: tk. (Smalltalk at: #MKDevVisuals) fade: tk tl: tl from: t to: nil.
		lb := (Smalltalk at: #MKDevVisuals) label: (self numStr: v) size: 24 color: (Color r: 0.65 g: 0.7 b: 0.82) at: p x@(p y + 36). tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: t to: nil ].
	(self niceTicks: yr first to: yr last count: cnt) do: [:v | | p tk lb gl |
		p := map value: xr first value: v.
		gl := MKMob line: p to: (p x + w)@p y. gl stroke: (Color r: 0.2 g: 0.24 b: 0.34). gl width: 1. tl add: gl. (Smalltalk at: #MKDevVisuals) fade: gl tl: tl from: t to: nil.
		tk := MKMob line: p to: (p x - 10)@p y. tk stroke: (Color r: 0.7 g: 0.75 b: 0.9). tk width: 2. tl add: tk. (Smalltalk at: #MKDevVisuals) fade: tk tl: tl from: t to: nil.
		lb := (Smalltalk at: #MKDevVisuals) label: (self numStr: v) size: 24 color: (Color r: 0.65 g: 0.7 b: 0.82) at: (p x - 16 - ((self numStr: v) size * 7))@p y. tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: t to: nil ].
	^ map
]
