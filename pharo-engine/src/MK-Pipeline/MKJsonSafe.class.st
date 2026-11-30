"
Makes a dictionary tree safe to write as JSON: copies every array and string so no object is shared (STON's writer rejects shared references), and writes symbols by name. Used by MKErdModel asDictionary and MKVideoSpec json.
"
Class {
	#name : 'MKJsonSafe',
	#superclass : 'Object',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'copying' }
MKJsonSafe class >> of: anObject [
	"a copy of a dictionary / array tree in which no object appears twice, every Symbol is written as its name and every String is its own object. STON's JSON writer refuses shared references (the empty Array literal #() is one shared instance), and this removes that problem for any spec written to a file."
	anObject isDictionary
		ifTrue: [ | d |
			d := OrderedDictionary new.
			anObject keysAndValuesDo: [:k :v | d at: (self keyOf: k) put: (self of: v) ].
			^ d ].
	anObject isSymbol ifTrue: [ ^ anObject printString copyWithout: $# ].
	anObject isString ifTrue: [ ^ anObject copy ].
	anObject isNumber ifTrue: [ ^ anObject ].
	(anObject isCollection and: [ anObject isSequenceable ]) ifTrue: [ ^ (anObject collect: [:each | self of: each ]) asArray ].
	^ anObject
]

{ #category : 'copying' }
MKJsonSafe class >> keyOf: aKey [
	^ aKey isSymbol ifTrue: [ aKey printString copyWithout: $# ] ifFalse: [ aKey ]
]
