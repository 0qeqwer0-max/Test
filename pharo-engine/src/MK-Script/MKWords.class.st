"
Narration word list with start times (from whisper output).
"
Class {
	#name : 'MKWords',
	#superclass : 'Object',
	#instVars : [
		'starts',
		'ends',
		'norms'
	],
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'instance creation' }
MKWords class >> fromFile: path [
	| w |
	w := self new.
	w load: path.
	^ w
]

{ #category : 'operations' }
MKWords >> load: path [
	starts := OrderedCollection new. ends := OrderedCollection new. norms := OrderedCollection new.
	path asFileReference contents lines do: [:ln | | f |
		f := ln substrings: '|'.
		f size >= 3 ifTrue: [
			starts add: f first asNumber. ends add: (f at: 2) asNumber.
			norms add: (MKText norm: (f at: 3)) ] ]
]

{ #category : 'accessing' }
MKWords >> norms [
	^ norms
]

{ #category : 'accessing' }
MKWords >> starts [
	^ starts
]
