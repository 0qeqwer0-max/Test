"
Moves a mobject along a polyline or Catmull-Rom path by arc length, optionally orienting it (Manim MoveAlongPath idea).
"
Class {
	#name : 'MKFollowPath',
	#superclass : 'MKAnim',
	#instVars : [
		'pts',
		'cum',
		'orient',
		'base'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKFollowPath >> apply: a at: t [
	| r |
	r := MKPathUtil point: pts lengths: cum at: a.
	mob st dx: mob st dx + ((r first x) - base x). mob st dy: mob st dy + ((r first y) - base y).
	orient ifTrue: [ mob st drot: mob st drot + (r last) ]
]

{ #category : 'accessing' }
MKFollowPath >> orient: b [
	orient := b
]

{ #category : 'operations' }
MKFollowPath >> path: ps closed: cl [
	"ps = control points; smoothed with Catmull-Rom. Manim MoveAlongPath: point = path.point_from_proportion(rate_func(alpha))"
	pts := MKPathUtil sample: ps closed: cl per: 24. cum := MKPathUtil lengths: pts. orient := false. base := mob pos
]
