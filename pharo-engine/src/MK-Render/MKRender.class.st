"
Render driver for a scenes file plus audio to an output file (instance variables scenesFile, audio, out, video, log).
"
Class {
	#name : 'MKRender',
	#superclass : 'Object',
	#instVars : [
		'scenesFile',
		'audio',
		'out',
		'video',
		'log'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKRender class >> scenes: s audio: a to: o [ ^ self new setScenes: s audio: a out: o
]

{ #category : 'operations' }
MKRender >> run [
	| t0 scenes q e |
	t0 := Time millisecondClockValue.
	Smalltalk compiler evaluate: scenesFile asFileReference contents.
	Smalltalk compiler evaluate: ('/downloads/pharo/mk_enc.st' asFileReference contents).
	scenes := (Smalltalk globals at: #MKScenes) collect: [:x | x value ].
	(Smalltalk globals at: #MKNRenderTool) new renderNative: scenes asArray w: 1920 h: 1080 fps: 20 to: video.
	self say: 'render ms ', (Time millisecondClockValue - t0) printString.
	t0 := Time millisecondClockValue.
	MKMux video: video audio: audio to: out.
	self say: 'mux ms ', (Time millisecondClockValue - t0) printString.
	e := MKEdge new check: out.
	self say: 'edge ', (e isEmpty ifTrue: [ 'PASS' ] ifFalse: [ e printString ]).
	^ out
]

{ #category : 'accessing' }
MKRender >> say: x [ log add: x. Transcript show: 'MKR ', x; cr
]

{ #category : 'initialization' }
MKRender >> setScenes: s audio: a out: o [ scenesFile := s. audio := a. out := o. video := '/tmp/mkrender_video.mp4'. log := OrderedCollection new
]
