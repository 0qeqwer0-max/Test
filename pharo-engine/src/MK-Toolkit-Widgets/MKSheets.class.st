"
Spreadsheet visual: grid with headers, cell values, formula bar and range boxes.
"
Class {
	#name : 'MKSheets',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKSheets class >> cellAt: tl sheet: sh row: i col: j text: s color: c start: t [
	| l |
	l := MKDevVisuals label: s size: ((sh at: 2) at: 2) * 0.5 color: c at: (self cellCentre: sh row: i col: j). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil. ^ l
]

{ #category : 'building' }
MKSheets class >> cellCentre: sh row: i col: j [
	"centre of data cell (row i, col j), row 1 = first data row"
	| cs |
	cs := sh at: 2.
	^ ((sh first x) + 70 + ((j - 0.5) * cs first)) @ ((sh first y) + (i * (cs at: 2)) + ((cs at: 2) / 2))
]

{ #category : 'building' }
MKSheets class >> formulaBar: tl text: s at: p w: w start: t until: t1 [
	"formula bar: fx badge and a monospace formula, shown in [t, t1)"
	| bx fx f T4 |
	T4 := Smalltalk globals at: #MKWidgets.
	bx := MKDevVisuals box: w h: 60 at: p stroke: (Color r: 0.35 g: 0.4 b: 0.55) fill: (Color r: 0.04 g: 0.06 b: 0.12). tl add: bx. MKDevVisuals fade: bx tl: tl from: t to: nil.
	fx := MKDevVisuals label: 'fx' size: 30 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (p x - (w / 2) + 40)@(p y). tl add: fx. MKDevVisuals fade: fx tl: tl from: t to: nil.
	f := MKDevVisuals mono: s size: 32 color: Color white at: (p x - (w / 2) + 90)@(p y). tl add: f. T4 show: f tl: tl from: t to: t1. ^ f
]

{ #category : 'building' }
MKSheets class >> rangeBox: tl sheet: sh from: a to: b color: c start: t until: t1 [
	"coloured box around a range of cells (a, b = {row. col}); hard cut in and out"
	| p1 p2 cs bx |
	cs := sh at: 2. p1 := self cellCentre: sh row: a first col: a last. p2 := self cellCentre: sh row: b first col: b last.
	bx := MKDevVisuals box: ((p2 x - p1 x) abs + cs first - 8) h: ((p2 y - p1 y) abs + (cs at: 2) - 8) at: ((p1 x + p2 x) / 2)@((p1 y + p2 y) / 2) stroke: c fill: (Color r: c red g: c green b: c blue alpha: 0.2). bx width: 4. tl add: bx. (Smalltalk globals at: #MKWidgets) show: bx tl: tl from: t to: t1. ^ bx
]

{ #category : 'building' }
MKSheets class >> sheet: tl data: rows at: org cell: cs size: px start: t [
	"spreadsheet grid (Manim Table idea: rows and columns of text with lines between, header row and row numbers). org = top-left, cs = {w. h}. Row 1 is the header strip with A, B, C. Returns {org. cs. nrows. ncols} for cellAt: and rangeBox:"
	| nr nc w h hw bg sh |
	nr := rows size. nc := (rows collect: [:r | r size ]) max. w := cs first. h := cs at: 2. hw := 70.
	bg := MKDevVisuals box: hw + (nc * w) h: (nr + 1) * h at: (org x + ((hw + (nc * w)) / 2))@(org y + (((nr + 1) * h) / 2)) stroke: (Color r: 0.35 g: 0.4 b: 0.55) fill: (Color r: 0.05 g: 0.07 b: 0.13). tl add: bg. MKDevVisuals fade: bg tl: tl from: t to: nil.
	0 to: nr + 1 do: [:i | | ln | i = 0 ifFalse: [ ln := MKMob line: org x@(org y + (i * h)) to: (org x + hw + (nc * w))@(org y + (i * h)). ln stroke: (Color r: 0.25 g: 0.3 b: 0.42). ln width: 2. tl add: ln. MKDevVisuals fade: ln tl: tl from: t to: nil ] ].
	0 to: nc do: [:j | | ln | ln := MKMob line: (org x + hw + (j * w) - (j = 0 ifTrue: [ 0 ] ifFalse: [ 0 ]))@org y to: (org x + hw + (j * w))@(org y + ((nr + 1) * h)). ln stroke: (Color r: 0.25 g: 0.3 b: 0.42). ln width: 2. tl add: ln. MKDevVisuals fade: ln tl: tl from: t to: nil ].
	1 to: nc do: [:j | | l | l := MKDevVisuals label: (String with: (Character value: 64 + j)) size: px color: (Color r: 0.6 g: 0.65 b: 0.8) at: (org x + hw + ((j - 0.5) * w))@(org y + (h / 2)). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil ].
	1 to: nr do: [:i | | l | l := MKDevVisuals label: i printString size: px color: (Color r: 0.6 g: 0.65 b: 0.8) at: (org x + (hw / 2))@(org y + (i * h) + (h / 2)). tl add: l. MKDevVisuals fade: l tl: tl from: t to: nil ].
	sh := { org. cs. nr. nc }.
	rows doWithIndex: [:r :i | r doWithIndex: [:v :j | v notNil ifTrue: [ self cellAt: tl sheet: sh row: i col: j text: v printString color: Color white start: t + 0.1 ] ] ].
	^ sh
]
