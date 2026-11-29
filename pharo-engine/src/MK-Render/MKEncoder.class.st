"
H.264 encoder through libmkav.
"
Class {
	#name : 'MKEncoder',
	#superclass : 'Object',
	#instVars : [
		'h',
		'w',
		'stride',
		'frames'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKEncoder class >> path: p w: w h: h fps: f [ ^ self new path: p w: w h: h fps: f; yourself
]

{ #category : 'operations' }
MKEncoder >> add: bytes [
  | r |
  bytes size = (stride * 0 + (w * 4 * (bytes size // (w * 4)))) ifFalse: [ ^ self error: 'bad frame size' ].
  r := MKAvLib uniqueInstance encFrame: h data: bytes stride: stride.
  r < 0 ifTrue: [ ^ self error: 'encode failed ', r printString ].
  frames := frames + 1
]

{ #category : 'operations' }
MKEncoder >> addPointer: ptr [
  | r |
  r := MKAvLib uniqueInstance encFrame: h data: ptr stride: stride.
  r < 0 ifTrue: [ ^ self error: 'encode failed ', r printString ].
  frames := frames + 1
]

{ #category : 'accessing' }
MKEncoder >> finish [ ^ MKAvLib uniqueInstance encClose: h
]

{ #category : 'accessing' }
MKEncoder >> frames [ ^ frames
]

{ #category : 'accessing' }
MKEncoder >> h [ ^ h
]

{ #category : 'operations' }
MKEncoder >> path: p w: aw h: ah fps: f [
  w := aw. h := ah. stride := aw * 4. frames := 0.
  h := (MKAvLib uniqueInstance encOpen: p w: aw h: ah fps: f crf: 23 preset: 'fast').
  h isNull ifTrue: [ ^ self error: 'encoder open failed' ]
]
