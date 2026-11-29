"
Tidy tree layout (Manim graph.py / SageMath): leaves take the next free x on their level, parents sit at the mean of their children. compute answers node -> (x @ depth). Built with MKTreeLayout children:root:.
"
Class {
	#name : 'MKTreeLayout',
	#superclass : 'MKLayout',
	#instVars : [
		'children',
		'r'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKTreeLayout class >> children: children root: r [
	^ self new setUp: { children. r }
]

{ #category : 'initialization' }
MKTreeLayout >> setUp: args [
	children := args at: 1. r := args at: 2
]

{ #category : 'layout' }
MKTreeLayout >> compute [
	"Manim graph.py _tree_layout (SageMath tidy tree): leaves take the next free x on their level, a parent sits at the mean of its children, subtrees are slid right to avoid overlap. Returns node -> (x @ depth)"
	| pos obstruction place |
	pos := Dictionary new. obstruction := Dictionary new.
	place := nil.
	place := [:v :depth | | cs x ox |
		cs := children at: v ifAbsent: [ #() ].
		cs do: [:c | place value: c value: depth + 1 ].
		cs isEmpty
			ifTrue: [ x := obstruction at: depth ifAbsent: [ 0 ]. pos at: v put: x@depth ]
			ifFalse: [ x := (cs inject: 0 into: [:a :c | a + (pos at: c) x ]) / cs size.
				ox := obstruction at: depth ifAbsent: [ 0 ].
				x < ox ifTrue: [ self slide: cs by: ox - x pos: pos children: children obstruction: obstruction. x := ox ].
				pos at: v put: x@depth ].
		obstruction at: depth put: x + 1 ].
	place value: r value: 0.
	^ pos
]

{ #category : 'private' }
MKTreeLayout >> slide: nodes by: dx pos: pos children: children obstruction: ob [
	| level |
	level := nodes asOrderedCollection.
	[ level isEmpty ] whileFalse: [ | next |
		next := OrderedCollection new.
		level do: [:u | | p | p := pos at: u. pos at: u put: (p x + dx)@p y. ob at: p y put: ((ob at: p y ifAbsent: [ 0 ]) max: p x + dx + 1). next addAll: (children at: u ifAbsent: [ #() ]) ].
		level := next ]
]
