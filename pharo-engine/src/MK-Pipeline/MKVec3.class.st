"
A 3D vector: a position or a direction. Operations answer new vectors; nothing is mutated in place.
"
Class {
	#name : 'MKVec3',
	#superclass : 'Object',
	#instVars : [ 'x', 'y', 'z' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKVec3 class >> x: a y: b z: c [
	^ self new setX: a y: b z: c
]

{ #category : 'instance creation' }
MKVec3 class >> zero [
	^ self x: 0 y: 0 z: 0
]

{ #category : 'initialization' }
MKVec3 >> setX: a y: b z: c [
	x := a asFloat. y := b asFloat. z := c asFloat
]

{ #category : 'accessing' }
MKVec3 >> x [ ^ x ]

{ #category : 'accessing' }
MKVec3 >> y [ ^ y ]

{ #category : 'accessing' }
MKVec3 >> z [ ^ z ]

{ #category : 'arithmetic' }
MKVec3 >> + a [ ^ MKVec3 x: x + a x y: y + a y z: z + a z ]

{ #category : 'arithmetic' }
MKVec3 >> - a [ ^ MKVec3 x: x - a x y: y - a y z: z - a z ]

{ #category : 'arithmetic' }
MKVec3 >> * a [ ^ MKVec3 x: x * a y: y * a z: z * a ]

{ #category : 'arithmetic' }
MKVec3 >> negated [ ^ MKVec3 x: x negated y: y negated z: z negated ]

{ #category : 'testing' }
MKVec3 >> isZero [ ^ x = 0 and: [ y = 0 and: [ z = 0 ] ] ]

{ #category : 'arithmetic' }
MKVec3 >> dot: a [ ^ (x * a x) + (y * a y) + (z * a z) ]

{ #category : 'arithmetic' }
MKVec3 >> cross: a [
	^ MKVec3 x: (y * a z) - (z * a y) y: (z * a x) - (x * a z) z: (x * a y) - (y * a x)
]

{ #category : 'arithmetic' }
MKVec3 >> length [ ^ (self dot: self) sqrt ]

{ #category : 'arithmetic' }
MKVec3 >> normalized [
	| l |
	l := self length.
	l = 0 ifTrue: [ ^ MKVec3 zero ].
	^ self * (1.0 / l)
]

{ #category : 'transform' }
MKVec3 >> rotatedBy: r [
	"r holds Euler angles in radians, applied X then Y then Z"
	| cx sx cy sy cz sz a b |
	cx := r x cos. sx := r x sin. cy := r y cos. sy := r y sin. cz := r z cos. sz := r z sin.
	a := MKVec3 x: x y: (y * cx) - (z * sx) z: (y * sx) + (z * cx).
	b := MKVec3 x: (a x * cy) + (a z * sy) y: a y z: (a z * cy) - (a x * sy).
	^ MKVec3 x: (b x * cz) - (b y * sz) y: (b x * sz) + (b y * cz) z: b z
]

{ #category : 'printing' }
MKVec3 >> printOn: s [
	s nextPutAll: 'MKVec3('; print: x; space; print: y; space; print: z; nextPut: $)
]
