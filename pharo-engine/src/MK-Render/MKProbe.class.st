"
Reads container metadata with libavformat.
"
Class {
	#name : 'MKProbe',
	#superclass : 'Object',
	#instVars : [
		'path',
		'ctx',
		'ps'
	],
	#classVars : [
		'DurOff',
		'NbOff'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'building' }
MKProbe class >> calibrated [ ^ DurOff notNil
]

{ #category : 'building' }
MKProbe class >> durOff [ ^ DurOff
]

{ #category : 'instance creation' }
MKProbe class >> seconds: aPath [ | p d | p := self new. p open: aPath. d := p durationSeconds. p close. ^ d
]

{ #category : 'operations' }
MKProbe >> calibrate: refPath seconds: s [
  | target |
  self open: refPath. target := s * 1000000.
  DurOff := (0 to: 1200 by: 8) detect: [:o | (self rawAt: o) = target] ifNone: [ self close. ^ self error: 'duration offset not found' ].
  self close
]

{ #category : 'accessing' }
MKProbe >> close [ ps ifNotNil: [ MKAvFormatLib uniqueInstance close: ps. ps free. ps := nil ]
]

{ #category : 'accessing' }
MKProbe >> durationSeconds [ ^ (self rawAt: DurOff) / 1000000.0
]

{ #category : 'operations' }
MKProbe >> open: aPath [
  | lib r |
  MKAvUtilLib uniqueInstance logLevel: -8.
  path := aPath. lib := MKAvFormatLib uniqueInstance.
  ps := ExternalAddress allocate: 8. ps pointerAtOffset: 0 put: ExternalAddress null.
  r := lib open: ps url: path fmt: ExternalAddress null opts: ExternalAddress null. r < 0 ifTrue: [ ^ self error: 'open failed ', r printString ].
  ctx := ps pointerAtOffset: 0.
  lib findInfo: ctx opts: ExternalAddress null.
]

{ #category : 'accessing' }
MKProbe >> rawAt: off [ ^ ctx signedLongLongAt: off + 1
]
