"
Finds a native shared library by file name, without a hardcoded path. Search order: the MK_NATIVE_DIR environment variable, the image directory, a native/ folder at the engine root (the folder that holds src/ and scripts/, or MK_REPO), the legacy /downloads/pharo folder, and finally the bare file name so the system loader searches its own paths. Answers a path string, never nil, so a missing library fails at the first call with the loader's own message instead of a nil error here.
"
Class {
	#name : 'MKNativeLibrary',
	#superclass : 'Object',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKNativeLibrary class >> env [
	^ OSEnvironment current
]

{ #category : 'accessing' }
MKNativeLibrary class >> engineRoot [
	"the folder that holds src/ and scripts/, from MK_REPO or by walking up from the image"
	| d |
	(self env at: 'MK_REPO' ifAbsent: [ nil ]) ifNotNil: [ :p | ^ p asFileReference ].
	d := Smalltalk imageDirectory.
	8 timesRepeat: [
		d ifNil: [ ^ nil ].
		((d / 'src') exists and: [ (d / 'scripts') exists ]) ifTrue: [ ^ d ].
		d := d parent ].
	^ nil
]

{ #category : 'accessing' }
MKNativeLibrary class >> legacyDirectories [
	^ Array with: '/downloads/pharo' asFileReference
]

{ #category : 'accessing' }
MKNativeLibrary class >> searchDirectories [
	"where a built library may live, in order; used by resolve:"
	| dirs |
	dirs := OrderedCollection new.
	(self env at: 'MK_NATIVE_DIR' ifAbsent: [ nil ]) ifNotNil: [ :p | dirs add: p asFileReference ].
	Smalltalk imageDirectory ifNotNil: [ :d | dirs add: d ].
	self engineRoot ifNotNil: [ :d | dirs add: d / 'native' ].
	dirs addAll: self legacyDirectories.
	^ dirs
]

{ #category : 'resolving' }
MKNativeLibrary class >> resolve: aName [
	^ self resolve: aName in: self searchDirectories
]

{ #category : 'resolving' }
MKNativeLibrary class >> resolve: aName in: directories [
	"the first directory that holds aName, as a full path; aName itself when none does"
	directories do: [ :dir | | f |
		f := dir asFileReference / aName.
		f exists ifTrue: [ ^ f fullName ] ].
	^ aName
]

{ #category : 'resolving' }
MKNativeLibrary class >> resolveAny: names [
	"the first of names that exists somewhere in the search path, or the first name"
	names do: [ :n | | p |
		p := self resolve: n.
		(p includes: $/) ifTrue: [ ^ p ] ].
	^ names ifEmpty: [ nil ] ifNotEmpty: [ :n | n first ]
]

{ #category : 'resolving' }
MKNativeLibrary class >> resolveAny: names in: directories [
	names do: [ :n | | p |
		p := self resolve: n in: directories.
		(p includes: $/) ifTrue: [ ^ p ] ].
	^ names ifEmpty: [ nil ] ifNotEmpty: [ :n | n first ]
]
