"
Checks a rendered video against its build specs (parseSpecs, parseScenes, sceneCount, specColorCount, nearPx:, between:).
"
Class {
	#name : 'MKQA',
	#superclass : 'Object',
	#instVars : [
		'video',
		'build',
		'specs',
		'scenes',
		'cols',
		'problems'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKQA class >> video: v build: b specs: s [ ^ self new setVideo: v build: b specs: s
]

{ #category : 'operations' }
MKQA >> between: a and: b in: s from: i [ | x y | x := s findString: a startingAt: i. x = 0 ifTrue: [ ^ nil ]. x := x + a size. y := s findString: b startingAt: x. y = 0 ifTrue: [ ^ nil ]. ^ s copyFrom: x to: y - 1
]

{ #category : 'operations' }
MKQA >> keysIn: body [ | keys i k | keys := Set new. i := 1.
	[ (i := body findString: 'ar: ''' startingAt: i) > 0 ] whileTrue: [ k := self between: 'ar: ''' and: '''' in: body from: i. k ifNotNil: [ keys add: k ]. i := i + 5 ].
	^ keys
]

{ #category : 'operations' }
MKQA >> nearPx: o in: buf to: c [ ^ (((buf byteAt: o + 1) - (c at: 1)) abs <= 14) and: [ (((buf byteAt: o + 2) - (c at: 2)) abs <= 14) and: [ ((buf byteAt: o + 3) - (c at: 3)) abs <= 14 ] ]
]

{ #category : 'operations' }
MKQA >> parseScenes [ | i j starts |
	scenes := OrderedCollection new.
	starts := OrderedCollection new. i := 1.
	[ (j := build findString: 'scenes add: ((' startingAt: i) > 0 ] whileTrue: [ starts add: j. i := j + 5 ].
	starts doWithIndex: [:st :n | | end body s d |
		end := n < starts size ifTrue: [ (starts at: n + 1) - 1 ] ifFalse: [ build size ].
		body := build copyFrom: st to: end.
		s := (self between: '((' and: ')' in: body from: 1) asNumber.
		d := (self between: 'seconds: ' and: ' paint:' in: body from: 1) asNumber.
		scenes add: { s. d. body } ]
]

{ #category : 'operations' }
MKQA >> parseSpecs [ | i k c |
	cols := Dictionary new. i := 1.
	[ k := self between: 'd at: ''' and: '''' in: specs from: i. k notNil ] whileTrue: [
		i := specs findString: 'd at: ''' startingAt: i.
		c := self between: '#(' and: ')' in: specs from: (specs findString: 'd at: ''' startingAt: i) + 8.
		c ifNotNil: [ cols at: k put: ((c substrings: ' ') collect: [:x | (x asNumber * 255) rounded ]) ].
		i := i + 8 ]
]

{ #category : 'operations' }
MKQA >> run [
	| lib v buf tb want bright found targets |
	lib := MKAvLib uniqueInstance. v := lib vidOpen: video. v isNull ifTrue: [ ^ { 'cannot open video' } ].
	buf := ExternalAddress allocate: 960 * 540 * 3. tb := ExternalAddress allocate: 8.
	scenes doWithIndex: [:sc :n |
		want := ((self keysIn: (sc at: 3)) select: [:k | (cols at: k ifAbsent: [ nil ]) notNil and: [ (cols at: k) min < 200 ] ]) collect: [:k | cols at: k ].
		want := want asSet asArray. bright := 0. found := Dictionary new. want do: [:c | found at: c put: 0 ].
		#(0.4 0.7 0.95) do: [:f |
			lib vidSetNext: v t: (sc first + ((sc at: 2) * f)).
			(lib vidNext: v step: 1000.0 w: 960 h: 540 out: buf t: tb) = 1 ifTrue: [
				0 to: 538 by: 2 do: [:y | 0 to: 958 by: 2 do: [:x | | o |
					o := (y * 960 + x) * 3.
					((buf byteAt: o + 1) + (buf byteAt: o + 2) + (buf byteAt: o + 3)) > 480 ifTrue: [ bright := bright + 1 ].
					((x < 75 and: [ y < 75 ]) or: [ (x > 885 and: [ y > 470 ]) or: [ y < 44 ] ]) ifFalse: [
						want do: [:c | (self nearPx: o in: buf to: c) ifTrue: [ found at: c put: (found at: c) + 1 ] ] ] ] ] ] ].
		bright < 30 ifTrue: [ problems add: 'scene ', n printString, ': almost no text pixels' ].
		want do: [:c | (found at: c) < 25 ifTrue: [ problems add: 'scene ', n printString, ': color ', c printString, ' too rare (', (found at: c) printString, ' px)' ] ] ].
	lib vidClose: v. buf free. tb free. ^ problems
]

{ #category : 'accessing' }
MKQA >> sceneCount [ ^ scenes size
]

{ #category : 'initialization' }
MKQA >> setVideo: v build: b specs: s [ video := v. build := b asFileReference contents. specs := s asFileReference contents. problems := OrderedCollection new. self parseSpecs. self parseScenes
]

{ #category : 'accessing' }
MKQA >> specColorCount [ ^ cols size
]
