"
Interpolates between two strings (Motion Canvas textLerp).
"
Class {
	#name : 'MKTextLerp',
	#superclass : 'MKAnim',
	#instVars : [
		'from',
		'to'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKTextLerp >> apply: a at: t [
	mob setText: (self textLerp: a) size: mob fontSize arabic: false
]

{ #category : 'operations' }
MKTextLerp >> from: f to: x [
	from := f. to := x
]

{ #category : 'operations' }
MKTextLerp >> textLerp: value [
	"Motion Canvas textLerp (tweening/interpolationFunctions.ts)"
	| f tt cur curLen txt |
	f := from. tt := to.
	tt size >= f size
		ifTrue: [ cur := (tt size * value) floor. curLen := (((f size - 1) + (((tt size - (f size - 1))) * value))) floor.
			txt := WriteStream on: String new.
			1 to: tt size do: [:i | i - 1 < cur ifTrue: [ txt nextPut: (tt at: i) ] ifFalse: [ ((i <= f size) or: [ i - 1 <= curLen ]) ifTrue: [ txt nextPut: (i <= f size ifTrue: [ f at: i ] ifFalse: [ tt at: i ]) ] ] ].
			^ txt contents ]
		ifFalse: [ cur := (f size * (1 - value)) rounded. curLen := ((f size + 1) + ((tt size - (f size + 1)) * value)) floor.
			txt := OrderedCollection new.
			f size to: 1 by: -1 do: [:i | i - 1 < cur ifTrue: [ txt addFirst: (f at: i) ] ifFalse: [ ((i <= tt size) or: [ i - 1 < curLen ]) ifTrue: [ txt addFirst: (i <= tt size ifTrue: [ tt at: i ] ifFalse: [ f at: i ]) ] ] ].
			^ String withAll: txt ]
]
