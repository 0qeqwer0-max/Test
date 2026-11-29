"
Reads the RMS of an audio file in 10 ms hops through libmkav so silences can be found.
"
Class {
	#name : 'MKSilence',
	#superclass : 'Object',
	#instVars : [
		'le',
		'hop'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKSilence class >> of: aPath [ | s | s := self new. s load: aPath. ^ s
]

{ #category : 'operations' }
MKSilence >> load: aPath [
	| buf n e sm |
	hop := 0.01. buf := ExternalAddress allocate: 4 * 400000.
	n := MKAvLib uniqueInstance rmsPath: aPath hop: 10 out: buf max: 400000.
	n < 0 ifTrue: [ buf free. ^ self error: 'decode failed ', n printString ].
	e := (1 to: n) collect: [:i | buf floatAt: (i - 1) * 4 + 1 ]. buf free.
	sm := (1 to: n) collect: [:i | | lo hi | lo := (i - 3) max: 1. hi := (i + 3) min: n. ((lo to: hi) inject: 0 into: [:a :j | a + (e at: j)]) / 7 ].
	le := sm collect: [:v | (v + 1.0e-5) ln ]
]

{ #category : 'operations' }
MKSilence >> prominenceAt: i [
	| v lm rm j |
	v := le at: i. lm := v. j := i - 1. [ j >= 1 and: [ (le at: j) >= v ] ] whileTrue: [ lm := lm max: (le at: j). j := j - 1 ].
	rm := v. j := i + 1. [ j <= le size and: [ (le at: j) >= v ] ] whileTrue: [ rm := rm max: (le at: j). j := j + 1 ].
	^ (lm min: rm) - v
]

{ #category : 'accessing' }
MKSilence >> valleyTimes [ ^ self valleys collect: [:v | v first ]
]

{ #category : 'operations' }
MKSilence >> valleys [
	| cand kept |
	cand := OrderedCollection new.
	2 to: le size - 1 do: [:i | ((le at: i) < (le at: i - 1) and: [ (le at: i) <= (le at: i + 1) ]) ifTrue: [ | p | p := self prominenceAt: i. p >= 0.5 ifTrue: [ cand add: i -> p ] ] ].
	cand := cand asSortedCollection: [:a :b | (le at: a key) <= (le at: b key) ].
	kept := OrderedCollection new.
	cand do: [:c | (kept allSatisfy: [:k | (k key - c key) abs >= 15 ]) ifTrue: [ kept add: c ] ].
	^ (kept asSortedCollection: [:a :b | a key <= b key ]) asArray collect: [:c | { (c key - 1) * hop. c value } ]
]
