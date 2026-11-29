"
Polyline sampling and arc-length helpers used by MKFollowPath and text-along-path.
"
Class {
	#name : 'MKPathUtil',
	#superclass : 'Object',
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'building' }
MKPathUtil class >> lengths: pts [
	"cumulative arc length table"
	| acc cum |
	cum := OrderedCollection with: 0. acc := 0.
	2 to: pts size do: [:i | acc := acc + ((pts at: i) distanceTo: (pts at: i - 1)). cum add: acc ].
	^ cum asArray
]

{ #category : 'building' }
MKPathUtil class >> point: pts lengths: cum at: p [
	"Manim point_from_proportion: walk the arc length table; returns point and tangent angle"
	| target i f a b |
	target := (p max: 0 min: 1) * cum last. i := 2.
	[ i < cum size and: [ (cum at: i) < target ] ] whileTrue: [ i := i + 1 ].
	a := pts at: i - 1. b := pts at: i.
	f := ((cum at: i) - (cum at: i - 1)) > 0 ifTrue: [ (target - (cum at: i - 1)) / ((cum at: i) - (cum at: i - 1)) ] ifFalse: [ 0 ].
	^ { a + ((b - a) * f). (b y - a y) arcTan: (b x - a x) }
]

{ #category : 'building' }
MKPathUtil class >> sample: pts closed: cl per: n [
	"Catmull-Rom spline through pts, n samples per segment; returns an Array of points"
	| out cnt |
	out := OrderedCollection new. cnt := pts size.
	1 to: (cl ifTrue: [ cnt ] ifFalse: [ cnt - 1 ]) do: [:i | | p0 p1 p2 p3 |
		p1 := pts at: i. p2 := pts at: (i \\ cnt) + 1.
		p0 := cl ifTrue: [ pts at: ((i - 2) \\ cnt) + 1 ] ifFalse: [ pts at: (i - 1 max: 1) ].
		p3 := cl ifTrue: [ pts at: ((i + 1) \\ cnt) + 1 ] ifFalse: [ pts at: (i + 2 min: cnt) ].
		0 to: n - 1 do: [:k | | u |
			u := k / n.
			out add: ((p1 * 2) + ((p2 - p0) * u) + (((p0 * 2) - (p1 * 5) + (p2 * 4) - p3) * (u * u)) + (((p0 negated) + (p1 * 3) - (p2 * 3) + p3) * (u * u * u))) * 0.5 ] ].
	cl ifFalse: [ out add: pts last ] ifTrue: [ out add: out first ].
	^ out asArray
]
