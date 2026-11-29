"
Per-frame animation state of a mobject (offsets, scale, rotation, opacity, draw fraction, colour mix). Reset every frame by the timeline and written by MKAnim subclasses.
"
Class {
	#name : 'MKState',
	#superclass : 'Object',
	#instVars : [
		'dx',
		'dy',
		'ds',
		'drot',
		'dop',
		'draw',
		'fillK',
		'col',
		'morph',
		'wave',
		'passing',
		'reveal'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'accessing' }
MKState >> col [
	^ col
]

{ #category : 'accessing' }
MKState >> col: v [
	col := v
]

{ #category : 'accessing' }
MKState >> dop [
	^ dop
]

{ #category : 'accessing' }
MKState >> dop: v [
	dop := v
]

{ #category : 'drawing' }
MKState >> draw [
	^ draw
]

{ #category : 'drawing' }
MKState >> draw: v [
	draw := v
]

{ #category : 'accessing' }
MKState >> drot [
	^ drot
]

{ #category : 'accessing' }
MKState >> drot: v [
	drot := v
]

{ #category : 'accessing' }
MKState >> ds [
	^ ds
]

{ #category : 'accessing' }
MKState >> ds: v [
	ds := v
]

{ #category : 'accessing' }
MKState >> dx [
	^ dx
]

{ #category : 'accessing' }
MKState >> dx: v [
	dx := v
]

{ #category : 'accessing' }
MKState >> dy [
	^ dy
]

{ #category : 'accessing' }
MKState >> dy: v [
	dy := v
]

{ #category : 'accessing' }
MKState >> fillK [
	^ fillK
]

{ #category : 'accessing' }
MKState >> fillK: v [
	fillK := v
]

{ #category : 'accessing' }
MKState >> morph [
	^ morph
]

{ #category : 'accessing' }
MKState >> morph: v [
	morph := v
]

{ #category : 'accessing' }
MKState >> passing [
	^ passing
]

{ #category : 'accessing' }
MKState >> passing: v [
	passing := v
]

{ #category : 'accessing' }
MKState >> reset [
	dx := 0. dy := 0. ds := 1. drot := 0. dop := 1. draw := 1. fillK := 1. col := nil. morph := nil. wave := nil. passing := nil. reveal := 1
]

{ #category : 'accessing' }
MKState >> reveal [
	^ reveal
]

{ #category : 'accessing' }
MKState >> reveal: v [
	reveal := v
]

{ #category : 'accessing' }
MKState >> wave [
	^ wave
]

{ #category : 'accessing' }
MKState >> wave: v [
	wave := v
]
