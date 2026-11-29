"
Muxes video and audio through libmkav.
"
Class {
	#name : 'MKMux',
	#superclass : 'Object',
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'building' }
MKMux class >> video: v audio: a to: o [
	| r |
	r := MKAvLib uniqueInstance muxVideo: v audio: a out: o bitrate: 128000.
	r = 0 ifFalse: [ ^ self error: 'mux failed code ', r printString ].
	^ o
]
