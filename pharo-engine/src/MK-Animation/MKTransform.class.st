"
Morphs one mobject outline into another by resampling both to equal point counts (Manim Transform).
"
Class {
	#name : 'MKTransform',
	#superclass : 'MKAnim',
	#instVars : [
		'target',
		'replace',
		'offset'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKTransform >> apply: a at: t [
	| src dst ra rb n |
	src := mob polys first. dst := target polys first. n := 96.
	ra := self resample: src closed: (mob closed first) n: n.
	rb := self resample: (dst collect: [:p | (p * target sc) + target pos - mob pos + offset ]) closed: (target closed first) n: n.
	mob st morph: { (1 to: n) collect: [:i | ((ra at: i) * (1 - a)) + ((rb at: i) * a) ] }.
	mob st col: (MKGfx mix: mob strokeCol with: target strokeCol k: a).
	mob st dx: mob st dx
]

{ #category : 'accessing' }
MKTransform >> into: m2 [
	target := m2. ^ self
]

{ #category : 'accessing' }
MKTransform >> offset: p [
	offset := p
]

{ #category : 'accessing' }
MKTransform >> replace [
	^ replace
]

{ #category : 'accessing' }
MKTransform >> replacing [
	replace := true
]

{ #category : 'operations' }
MKTransform >> resample: pl closed: cl n: n [
	| total pts acc |
	total := 0. 1 to: (cl ifTrue: [ pl size ] ifFalse: [ pl size - 1 ]) do: [:k | total := total + ((pl at: k) distanceTo: (pl at: (k \\ pl size) + 1)) ].
	pts := OrderedCollection new.
	0 to: n - 1 do: [:i | | want seg lenAcc p q l f |
		want := total * (i / (cl ifTrue: [ n ] ifFalse: [ n - 1 ])). lenAcc := 0. p := pl first. f := 0.
		1 to: (cl ifTrue: [ pl size ] ifFalse: [ pl size - 1 ]) do: [:k | | a b dd |
			a := pl at: k. b := pl at: (k \\ pl size) + 1. dd := a distanceTo: b.
			(lenAcc + dd >= want and: [ f = 0 ]) ifTrue: [ pts add: (dd > 0 ifTrue: [ a + ((b - a) * ((want - lenAcc) / dd)) ] ifFalse: [ a ]). f := 1 ].
			lenAcc := lenAcc + dd ].
		f = 0 ifTrue: [ pts add: pl last ] ].
	^ pts asArray
]

{ #category : 'initialization' }
MKTransform >> setMob: m [
	super setMob: m. replace := false. offset := 0@0
]

{ #category : 'accessing' }
MKTransform >> target [
	^ target
]
