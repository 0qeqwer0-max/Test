"
One painted polygon: its screen points, the depth its order was decided by, the colour the shader
worked out for it (with alpha) and the name of the part it belongs to (for callouts and debugging).
"
Class {
	#name : 'MK3DFace',
	#superclass : 'Object',
	#instVars : [ 'points', 'depth', 'color', 'partName' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DFace class >> points: pts depth: d color: col part: n [
	^ self new setPoints: pts depth: d color: col part: n
]

{ #category : 'initialization' }
MK3DFace >> setPoints: pts depth: d color: col part: n [
	points := pts. depth := d. color := col. partName := n
]

{ #category : 'accessing' }
MK3DFace >> points [ ^ points ]

{ #category : 'accessing' }
MK3DFace >> depth [ ^ depth ]

{ #category : 'accessing' }
MK3DFace >> color [ ^ color ]

{ #category : 'accessing' }
MK3DFace >> color: c [ color := c ]

{ #category : 'accessing' }
MK3DFace >> partName [ ^ partName ]

{ #category : 'drawing' }
MK3DFace >> drawOn: c [
	| p |
	points size < 3 ifTrue: [ ^ self ].
	p := c createPath: [:b |
		b absolute.
		b moveTo: points first.
		points allButFirst do: [:q | b lineTo: q ].
		b close ].
	c setPaint: color.
	c drawShape: p
]
