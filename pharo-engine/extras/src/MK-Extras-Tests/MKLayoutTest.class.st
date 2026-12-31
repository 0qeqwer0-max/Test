"
SUnit tests for the pure layout and chart maths: tidy tree layout, dagre-style ranking, flex and grid placement, nice axis ticks, force layout.
"
Class {
	#name : 'MKLayoutTest',
	#superclass : 'TestCase',
	#category : 'MK-Extras-Tests',
	#package : 'MK-Extras-Tests'
}

{ #category : 'tests' }
MKLayoutTest >> testFlexBetweenPutsEndsAtEdges [
	| xs |
	xs := MKWidgets flexXs: #(100 100 100) in: 600 gap: 0 justify: #between at: 0.
	self assert: (xs first closeTo: 50).
	self assert: (xs last closeTo: 550)
]

{ #category : 'tests' }
MKLayoutTest >> testForceLayoutReturnsSnapshotsOfAllNodes [
	| snaps |
	snaps := MKCharts forceLayout: 5 edges: #(#(1 2) #(2 3) #(3 4) #(4 5)) radius: 60.
	self assert: snaps notEmpty.
	snaps do: [:s | self assert: s size equals: 5 ].
	self deny: (snaps last allSatisfy: [:p | p = (0 @ 0) ])
]

{ #category : 'tests' }
MKLayoutTest >> testGridPointsRowMajor [
	| pts |
	pts := MKWidgets gridPoints: 4 cols: 2 cell: #(10 10) gap: #(0 0) at: 0 @ 0.
	self assert: pts size equals: 4.
	self assert: (pts at: 1) y equals: (pts at: 2) y.
	self assert: (pts at: 3) y > (pts at: 1) y
]

{ #category : 'tests' }
MKLayoutTest >> testNiceTicks [
	self assert: (MKCharts niceTicks: 0 to: 10 count: 5) equals: #(0 2 4 6 8 10)
]

{ #category : 'tests' }
MKLayoutTest >> testRankIgnoresBackEdges [
	| r |
	r := MKDiagrams rankOf: #(1 2 3) edges: #(#(1 2) #(2 3) #(3 1)).
	self assert: ((r first) at: 3) equals: 2.
	self assert: r second size equals: 1
]

{ #category : 'tests' }
MKLayoutTest >> testTreeLayoutParentAtMeanOfChildren [
	| children pos |
	children := Dictionary new.
	children at: 1 put: #(2 3).
	pos := MKDevVisuals treeLayout: children root: 1.
	self assert: (pos at: 1) x equals: ((pos at: 2) x + (pos at: 3) x) / 2.
	self assert: (pos at: 2) y equals: 1
]

{ #category : 'tests' }
MKLayoutTest >> testLayoutObjectsMatchWrappers [
	self assert: (MKFlexLayout widths: #(10 20) total: 100 gap: 5 justify: #center origin: 0) compute equals: (MKWidgets flexXs: #(10 20) in: 100 gap: 5 justify: #center at: 0).
	self assert: (MKGridLayout count: 3 cols: 2 cell: #(10 10) gap: #(2 2) origin: 0 @ 0) compute equals: (MKWidgets gridPoints: 3 cols: 2 cell: #(10 10) gap: #(2 2) at: 0 @ 0).
	self assert: (MKRankLayout ids: #(1 2) edges: #(#(1 2))) compute first equals: (MKDiagrams rankOf: #(1 2) edges: #(#(1 2))) first
]

{ #category : 'tests' }
MKLayoutTest >> testLayoutsAreMKLayouts [
	self assert: ((MKTreeLayout children: Dictionary new root: 1) isKindOf: MKLayout).
	self should: [ MKLayout new compute ] raise: Error
]
