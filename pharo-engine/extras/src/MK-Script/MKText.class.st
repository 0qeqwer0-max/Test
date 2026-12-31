"
Text clean-up and normalisation helpers for narration alignment.
"
Class {
	#name : 'MKText',
	#superclass : 'Object',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'building' }
MKText class >> clean: s [
	| bad |
	bad := Set withAll: { 16rFD3F. 16rFD3E. 34. 16r201C. 16r201D. 16rAB. 16rBB. 45. 16r2014. 46. 58 }.
	^ (s reject: [:ch | bad includes: ch asInteger ]) trimBoth
]

{ #category : 'building' }
MKText class >> endsPhrase: tok [
	^ #(16r60C 16r61B 16r61F 44 33 46 59) includes: tok last asInteger
]

{ #category : 'building' }
MKText class >> norm: s [
	^ String streamContents: [:out | s do: [:ch | | v |
		v := ch asInteger.
		(v = 16r640 or: [ v between: 16r64B and: 16r652 ]) ifFalse: [
			(#(16r623 16r625 16r622) includes: v) ifTrue: [ v := 16r627 ].
			v = 16r629 ifTrue: [ v := 16r647 ].
			v = 16r649 ifTrue: [ v := 16r64A ].
			(v between: 16r621 and: 16r64A) ifTrue: [ out nextPut: (Character value: v) ] ] ] ]
]
