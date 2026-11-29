"
Counts bright edge pixels in a frame buffer (margin and step settings) to detect content touching the frame edge.
"
Class {
	#name : 'MKEdge',
	#superclass : 'Object',
	#instVars : [
		'margin',
		'step'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKEdge class >> new [ ^ super new setUp
]

{ #category : 'operations' }
MKEdge >> brightEdgePixels: buf [
	| n |
	n := 0.
	0 to: 539 do: [:y | | edgeRow |
		edgeRow := y < margin or: [ y >= (540 - margin) ].
		0 to: 959 do: [:x |
			(edgeRow or: [ x < margin or: [ x >= (960 - margin) ] ]) ifTrue: [
				((x < 80 and: [ y < 80 ]) or: [ (x > 880 and: [ y > 460 ]) or: [ (x < 80 and: [ y > 460 ]) or: [ x > 880 and: [ y < 80 ] ] ] ]) ifFalse: [ | o |
					o := (y * 960 + x) * 3.
					((buf byteAt: o + 1) + (buf byteAt: o + 2) + (buf byteAt: o + 3)) > 600 ifTrue: [ n := n + 1 ] ] ] ] ].
	^ n
]

{ #category : 'operations' }
MKEdge >> check: aPath [
	| lib v buf tb bad t k |
	lib := MKAvLib uniqueInstance. v := lib vidOpen: aPath. v isNull ifTrue: [ ^ self error: 'open failed' ].
	buf := ExternalAddress allocate: 960 * 540 * 3. tb := ExternalAddress allocate: 8. bad := OrderedCollection new. k := 0.
	[ (lib vidNext: v step: step w: 960 h: 540 out: buf t: tb) = 1 ] whileTrue: [ | n | n := self brightEdgePixels: buf. n > 40 ifTrue: [ bad add: (k * step) -> n ]. k := k + 1 ].
	lib vidClose: v. buf free. tb free. ^ bad
]

{ #category : 'initialization' }
MKEdge >> setUp [ margin := 22. step := 3.0
]

{ #category : 'accessing' }
MKEdge >> step: s [ step := s
]
