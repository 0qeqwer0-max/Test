"
Spec scene kind terminal: lines typed in a terminal window. Parameters: file or code (lines), from / until, at, size, start, speed, lineGap, heading, texts, caption, seconds (default 14).
"
Class {
	#name : 'MKTerminalSceneTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKTerminalSceneTemplate class >> kind [
	^ #terminal
]

{ #category : 'timing' }
MKTerminalSceneTemplate >> autoSeconds [
	^ 14
]

{ #category : 'building' }
MKTerminalSceneTemplate >> build [
	| tl |
	tl := MKTimeline new.
	self decorate: tl.
	((Smalltalk at: #MKTerminalVisual) on: tl)
		lines: self sourceLines;
		position: (self pointAt: 'at' default: 100 @ 220); fontSize: (scene at: 'size' ifAbsent: [ 30 ]); start: (scene at: 'start' ifAbsent: [ 0.6 ]); typingSpeed: (scene at: 'speed' ifAbsent: [ 40 ]); lineGap: (scene at: 'lineGap' ifAbsent: [ 0.4 ]);
		build.
	^ tl sceneSeconds: self plannedSeconds
]
