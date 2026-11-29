"
Fluent builder for the cellAt visual (the former class-side method MKSheets class>>cellAt:). Setters: sheet, row, col, text, color, start. start: defaults to 0.
"
Class {
	#name : 'MKCellAtVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKCellAtVisual class >> home [
	^ Smalltalk at: #MKSheets
]

{ #category : 'parameters' }
MKCellAtVisual >> sheet: aValue [
	args at: #sheet put: aValue
]

{ #category : 'parameters' }
MKCellAtVisual >> row: aValue [
	args at: #row put: aValue
]

{ #category : 'parameters' }
MKCellAtVisual >> col: aValue [
	args at: #col put: aValue
]

{ #category : 'parameters' }
MKCellAtVisual >> text: aValue [
	args at: #text put: aValue
]

{ #category : 'parameters' }
MKCellAtVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKCellAtVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKCellAtVisual >> build [
	^ self cellAt: (self param: #tl) sheet: (self param: #sheet) row: (self param: #row) col: (self param: #col) text: (self param: #text) color: (self param: #color) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKCellAtVisual >> cellAt: tl sheet: sh row: i col: j text: s color: c start: t [
	| l |
	l := (Smalltalk at: #MKDevVisuals) label: s size: ((sh at: 2) at: 2) * 0.5 color: c at: (self cellCentre: sh row: i col: j). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil. ^ l
]
