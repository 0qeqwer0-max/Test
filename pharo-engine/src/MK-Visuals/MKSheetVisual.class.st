"
spreadsheet grid (Manim Table idea: rows and columns of text with lines between, header row and row numbers). org = top-left, cs = {w. h}. Row 1 is the header strip with A, B, C. Returns {org. cs. nrows. ncols} for cellAt: and rangeBox:
Fluent builder for the sheet visual (the former class-side method MKSheets class>>sheet:). Setters: data, at, cell, size, start. start: defaults to 0.
"
Class {
	#name : 'MKSheetVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKSheetVisual class >> home [
	^ Smalltalk at: #MKSheets
]

{ #category : 'parameters' }
MKSheetVisual >> data: aValue [
	args at: #data put: aValue
]

{ #category : 'parameters' }
MKSheetVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKSheetVisual >> cell: aValue [
	args at: #cell put: aValue
]

{ #category : 'parameters' }
MKSheetVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKSheetVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKSheetVisual >> build [
	^ self sheet: (self param: #tl) data: (self param: #data) at: (self param: #at) cell: (self param: #cell) size: (self param: #size) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKSheetVisual >> sheet: tl data: rows at: org cell: cs size: px start: t [
	"spreadsheet grid (Manim Table idea: rows and columns of text with lines between, header row and row numbers). org = top-left, cs = {w. h}. Row 1 is the header strip with A, B, C. Returns {org. cs. nrows. ncols} for cellAt: and rangeBox:"
	| nr nc w h hw bg sh |
	nr := rows size. nc := (rows collect: [:r | r size ]) max. w := cs first. h := cs at: 2. hw := 70.
	bg := (Smalltalk at: #MKDevVisuals) box: hw + (nc * w) h: (nr + 1) * h at: (org x + ((hw + (nc * w)) / 2))@(org y + (((nr + 1) * h) / 2)) stroke: (Color r: 0.35 g: 0.4 b: 0.55) fill: (Color r: 0.05 g: 0.07 b: 0.13). tl add: bg. (Smalltalk at: #MKDevVisuals) fade: bg tl: tl from: t to: nil.
	0 to: nr + 1 do: [:i | | ln | i = 0 ifFalse: [ ln := MKMob line: org x@(org y + (i * h)) to: (org x + hw + (nc * w))@(org y + (i * h)). ln stroke: (Color r: 0.25 g: 0.3 b: 0.42). ln width: 2. tl add: ln. (Smalltalk at: #MKDevVisuals) fade: ln tl: tl from: t to: nil ] ].
	0 to: nc do: [:j | | ln | ln := MKMob line: (org x + hw + (j * w) - (j = 0 ifTrue: [ 0 ] ifFalse: [ 0 ]))@org y to: (org x + hw + (j * w))@(org y + ((nr + 1) * h)). ln stroke: (Color r: 0.25 g: 0.3 b: 0.42). ln width: 2. tl add: ln. (Smalltalk at: #MKDevVisuals) fade: ln tl: tl from: t to: nil ].
	1 to: nc do: [:j | | l | l := (Smalltalk at: #MKDevVisuals) label: (String with: (Character value: 64 + j)) size: px color: (Color r: 0.6 g: 0.65 b: 0.8) at: (org x + hw + ((j - 0.5) * w))@(org y + (h / 2)). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil ].
	1 to: nr do: [:i | | l | l := (Smalltalk at: #MKDevVisuals) label: i printString size: px color: (Color r: 0.6 g: 0.65 b: 0.8) at: (org x + (hw / 2))@(org y + (i * h) + (h / 2)). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil ].
	sh := { org. cs. nr. nc }.
	rows doWithIndex: [:r :i | r doWithIndex: [:v :j | v notNil ifTrue: [ self cellAt: tl sheet: sh row: i col: j text: v printString color: Color white start: t + 0.1 ] ] ].
	^ sh
]
