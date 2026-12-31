"
Parses the script text into scenes.
"
Class {
	#name : 'MKScript',
	#superclass : 'Object',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'building' }
MKScript class >> parse: path [
	| out |
	out := OrderedCollection new.
	path asFileReference contents lines do: [:ln | ln isEmpty ifFalse: [ | f cls |
		f := ln substrings: '|'.
		cls := Smalltalk globals at: ('MK', f first capitalized, 'Scene') asSymbol.
		out add: (cls new index: out size fields: (f allButFirst: 3) asArray num: (f at: 2) = '1' narr: (f at: 3)) ] ].
	^ out
]
