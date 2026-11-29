"
A scene = seconds plus a paint block, used by the native renderer.
"
Class {
	#name : 'MKNScene',
	#superclass : 'Object',
	#instVars : [
		'seconds',
		'paint'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKNScene class >> seconds: s paint: aBlock [ | inst | inst := self new. inst seconds: s; paint: aBlock. ^ inst
]

{ #category : 'drawing' }
MKNScene >> paint [ ^ paint
]

{ #category : 'drawing' }
MKNScene >> paint: b [ paint := b
]

{ #category : 'accessing' }
MKNScene >> seconds [ ^ seconds
]

{ #category : 'accessing' }
MKNScene >> seconds: s [ seconds := s
]
