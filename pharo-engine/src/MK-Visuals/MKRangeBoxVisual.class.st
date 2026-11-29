"
coloured box around a range of cells (a, b = {row. col}); hard cut in and out
Fluent builder for the rangeBox visual (the former class-side method MKSheets class>>rangeBox:). Setters: sheet, from, to, color, start, until. start: defaults to 0.
"
Class {
	#name : 'MKRangeBoxVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKRangeBoxVisual class >> home [
	^ Smalltalk at: #MKSheets
]

{ #category : 'parameters' }
MKRangeBoxVisual >> sheet: aValue [
	args at: #sheet put: aValue
]

{ #category : 'parameters' }
MKRangeBoxVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKRangeBoxVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKRangeBoxVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKRangeBoxVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKRangeBoxVisual >> until: aValue [
	args at: #until put: aValue
]

{ #category : 'operations' }
MKRangeBoxVisual >> build [
	^ self rangeBox: (self param: #tl) sheet: (self param: #sheet) from: (self param: #from) to: (self param: #to) color: (self param: #color) start: (self param: #start default: 0) until: (self param: #until)
]

{ #category : 'private' }
MKRangeBoxVisual >> rangeBox: tl sheet: sh from: a to: b color: c start: t until: t1 [
	"coloured box around a range of cells (a, b = {row. col}); hard cut in and out"
	| p1 p2 cs bx |
	cs := sh at: 2. p1 := self cellCentre: sh row: a first col: a last. p2 := self cellCentre: sh row: b first col: b last.
	bx := (Smalltalk at: #MKDevVisuals) box: ((p2 x - p1 x) abs + cs first - 8) h: ((p2 y - p1 y) abs + (cs at: 2) - 8) at: ((p1 x + p2 x) / 2)@((p1 y + p2 y) / 2) stroke: c fill: (Color r: c red g: c green b: c blue alpha: 0.2). bx width: 4. tl add: bx. (Smalltalk globals at: #MKWidgets) show: bx tl: tl from: t to: t1. ^ bx
]
