"
Row-major grid (Manim arrange_in_grid logic). compute answers the centre point of every cell. Built with MKGridLayout count:cols:cell:gap:origin:.
"
Class {
	#name : 'MKGridLayout',
	#superclass : 'MKLayout',
	#instVars : [
		'n',
		'c0',
		'cs',
		'gp',
		'org'
	],
	#category : 'MK-Layout-Gallery',
	#package : 'MK-Layout-Gallery'
}

{ #category : 'instance creation' }
MKGridLayout class >> count: n cols: c0 cell: cs gap: gp origin: org [
	^ self new setUp: { n. c0. cs. gp. org }
]

{ #category : 'initialization' }
MKGridLayout >> setUp: args [
	n := args at: 1. c0 := args at: 2. cs := args at: 3. gp := args at: 4. org := args at: 5
]

{ #category : 'layout' }
MKGridLayout >> compute [
	"Manim arrange_in_grid logic: cols default ceil(sqrt n), rows = ceil(n/cols); row-major flow. Returns centre points; org = centre of the whole grid"
	| cols rows pts w h |
	cols := c0 isNil ifTrue: [ n sqrt ceiling ] ifFalse: [ c0 ]. rows := (n / cols) ceiling.
	w := (cols * cs first) + ((cols - 1) * gp first). h := (rows * (cs at: 2)) + ((rows - 1) * (gp at: 2)).
	pts := (0 to: n - 1) collect: [:i | | r cc | r := i // cols. cc := i \\ cols.
		(org x - (w / 2) + (cs first / 2) + (cc * (cs first + gp first)))@(org y - (h / 2) + ((cs at: 2) / 2) + (r * ((cs at: 2) + (gp at: 2)))) ].
	^ pts
]
