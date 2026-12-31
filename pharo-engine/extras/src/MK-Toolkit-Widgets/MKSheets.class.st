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
	^ (MKCellAtVisual on: tl) sheet: sh; row: i; col: j; text: s; color: c; start: t; build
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
	^ (MKFormulaBarVisual on: tl) text: s; at: p; w: w; start: t; until: t1; build
]

{ #category : 'building' }
MKSheets class >> rangeBox: tl sheet: sh from: a to: b color: c start: t until: t1 [
	^ (MKRangeBoxVisual on: tl) sheet: sh; from: a; to: b; color: c; start: t; until: t1; build
]

{ #category : 'building' }
MKSheets class >> sheet: tl data: rows at: org cell: cs size: px start: t [
	^ (MKSheetVisual on: tl) data: rows; at: org; cell: cs; size: px; start: t; build
]
