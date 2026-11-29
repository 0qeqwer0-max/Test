"
Dagre-style rank assignment by longest path; back edges found by DFS are ignored. compute answers { rank dictionary. back edges. forward edges }. Built with MKRankLayout ids:edges:.
"
Class {
	#name : 'MKRankLayout',
	#superclass : 'MKLayout',
	#instVars : [
		'ids',
		'es'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKRankLayout class >> ids: ids edges: es [
	^ self new setUp: { ids. es }
]

{ #category : 'initialization' }
MKRankLayout >> setUp: args [
	ids := args at: 1. es := args at: 2
]

{ #category : 'layout' }
MKRankLayout >> compute [
	"dagre rank: longest path (rank(v) = max(rank(pred)+1)); back edges (cycles) found by DFS and ignored. Returns Dictionary id->rank, and the back edges as second element"
	| rk back state visit fwd succs rec |
	rk := Dictionary new. back := OrderedCollection new. fwd := OrderedCollection new. state := Dictionary new.
	succs := Dictionary new. ids do: [:i | succs at: i put: OrderedCollection new ]. es do: [:e | (succs at: e first) add: e ].
	visit := nil.
	visit := [:v | state at: v put: 1. (succs at: v) do: [:e | | w | w := e at: 2.
		(state at: w ifAbsent: [ 0 ]) = 1 ifTrue: [ back add: e ] ifFalse: [ fwd add: e. (state at: w ifAbsent: [ 0 ]) = 0 ifTrue: [ visit value: w ] ] ]. state at: v put: 2 ].
	ids do: [:i | (state at: i ifAbsent: [ 0 ]) = 0 ifTrue: [ visit value: i ] ].
	rec := nil.
	rec := [:v | rk at: v ifAbsent: [ | r | r := 0. fwd do: [:e | (e at: 2) = v ifTrue: [ r := r max: (rec value: e first) + 1 ] ]. rk at: v put: r. r ] ].
	ids do: [:i | rec value: i ].
	^ { rk. back asArray. fwd asArray }
]
