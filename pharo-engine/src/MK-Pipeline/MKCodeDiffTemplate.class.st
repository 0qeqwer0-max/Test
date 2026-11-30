"
Spec scene kind diff: old code morphs into new code (changed tokens animate). Parameters: old and new (lists of lines), size, at, diffAt, diffDur, heading, caption (a note under the code), texts, seconds (default 9).
"
Class {
	#name : 'MKCodeDiffTemplate',
	#superclass : 'MKSceneTemplate',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKCodeDiffTemplate class >> kind [
	^ #diff
]

{ #category : 'timing' }
MKCodeDiffTemplate >> autoSeconds [
	^ 9
]

{ #category : 'building' }
MKCodeDiffTemplate >> build [
	| tl blk sz |
	tl := MKTimeline new.
	self decorate: tl.
	sz := scene at: 'size' ifAbsent: [ 36 ].
	blk := (Smalltalk at: #MKMob) codeBlock: ((scene at: 'old') collect: [:l | l asString ]) asArray size: sz.
	blk at: (self pointAt: 'at' default: 260 @ 330).
	tl add: blk.
	tl codeDiffTokens: blk to: ((scene at: 'new') collect: [:l | l asString ]) asArray size: sz at: (scene at: 'diffAt' ifAbsent: [ 2.0 ]) dur: (scene at: 'diffDur' ifAbsent: [ 2.0 ]).
	^ tl sceneSeconds: self plannedSeconds
]
