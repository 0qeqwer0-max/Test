"
CSS-flex style row layout (justify start, center, end, between, around). compute answers the x centre of every item. Built with MKFlexLayout widths:total:gap:justify:origin:.
"
Class {
	#name : 'MKFlexLayout',
	#superclass : 'MKLayout',
	#instVars : [
		'widths',
		'total',
		'g',
		'j',
		'x0'
	],
	#category : 'MK-Layout-Gallery',
	#package : 'MK-Layout-Gallery'
}

{ #category : 'instance creation' }
MKFlexLayout class >> widths: widths total: total gap: g justify: j origin: x0 [
	^ self new setUp: { widths. total. g. j. x0 }
]

{ #category : 'initialization' }
MKFlexLayout >> setUp: args [
	widths := args at: 1. total := args at: 2. g := args at: 3. j := args at: 4. x0 := args at: 5
]

{ #category : 'layout' }
MKFlexLayout >> compute [
	"Motion Canvas / CSS flex justifyContent for a row: #start #center #end #between #around. Returns the x centre of every item"
	| used free n start sp xs x |
	n := widths size. used := widths sum + ((n - 1) * g). free := total - used. sp := g. start := 0.
	j = #center ifTrue: [ start := free / 2 ]. j = #end ifTrue: [ start := free ].
	j = #between ifTrue: [ sp := g + (n > 1 ifTrue: [ free / (n - 1) ] ifFalse: [ 0 ]) ].
	j = #around ifTrue: [ sp := g + (free / n). start := free / n / 2 ].
	xs := OrderedCollection new. x := x0 + start.
	widths do: [:w | xs add: x + (w / 2). x := x + w + sp ]. ^ xs asArray
]
