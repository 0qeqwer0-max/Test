"Conservative static-frame detector for spec scenes. Only known time-clamped animations are eligible. Any updater or unknown animation disables reuse. It never drops or interpolates animation frames."
Class {
 #name : 'MKSpecFrameMemo',
 #superclass : 'Object',
 #instVars : [ 'timeline', 'eligible', 'previous' ],
 #category : 'MK-Pipeline',
 #package : 'MK-Pipeline'
}

{ #category : 'initialization' }
MKSpecFrameMemo >> scene: sc [
 | mobs anims |
 timeline := sc paint receiver.
 eligible := timeline isKindOf: MKTimeline.
 eligible ifFalse: [ ^ self ].
 mobs := (timeline instVarNamed: 'mobs'), (timeline instVarNamed: 'hud').
 eligible := (mobs allSatisfy: [:m | m allMobs allSatisfy: [:x | (x instVarNamed: 'ups') isEmpty ] ]) and: [ (timeline instVarNamed: 'trackers') isEmpty ].
 anims := timeline instVarNamed: 'anims'.
 eligible := eligible and: [ anims allSatisfy: [:a | #('MKKeys' 'MKFadeIn' 'MKFadeOut' 'MKTransform' 'MKTypewriter' 'MKCreate' 'MKShift' 'MKScaleTo' 'MKRecolor') includes: a class name ] ].
 previous := nil
]

{ #category : 'testing' }
MKSpecFrameMemo >> unchangedAt: t [
 | signature same |
 eligible ifFalse: [ ^ false ].
 signature := (timeline instVarNamed: 'anims') collect: [:a | self stateOf: a at: t ].
 same := signature = previous. previous := signature.
 ^ same
]

{ #category : 'private' }
MKSpecFrameMemo >> stateOf: anim at: t [
 | keys j a b |
 anim class = MKKeys ifFalse: [ ^ t < anim start ifTrue: [ #before ] ifFalse: [ t >= anim end ifTrue: [ #after ] ifFalse: [ t ] ] ].
 keys := anim instVarNamed: 'keys'.
 keys isEmpty ifTrue: [ ^ #empty ].
 t <= keys first first ifTrue: [ ^ keys first last ].
 t >= keys last first ifTrue: [ ^ keys last last ].
 j := 1. [ (keys at: j + 1) first <= t ] whileTrue: [ j := j + 1 ].
 a := keys at: j. b := keys at: j + 1.
 ^ a last = b last ifTrue: [ a last ] ifFalse: [ t ]
]
