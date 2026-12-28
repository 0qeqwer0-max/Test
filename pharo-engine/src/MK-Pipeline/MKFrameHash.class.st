"
Hashes bytes for the render manifest. One algorithm is chosen once per image: 'sha256' through libcrypto when it loads, otherwise 'none' and the manifest records that frames are not hashed rather than falling back to the SHA256 class in the image, which needs about 4 s for one 1080p frame (measured) and would dominate a render. algorithm: forces a choice, which the tests use.
"
Class {
	#name : 'MKFrameHash',
	#superclass : 'Object',
	#classVars : [ 'Algorithm' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'accessing' }
MKFrameHash class >> algorithm [
	^ Algorithm ifNil: [ Algorithm := MKCryptoLib available ifTrue: [ 'sha256' ] ifFalse: [ 'none' ] ]
]

{ #category : 'accessing' }
MKFrameHash class >> algorithm: aString [
	Algorithm := aString
]

{ #category : 'accessing' }
MKFrameHash class >> reset [
	Algorithm := nil
]

{ #category : 'hashing' }
MKFrameHash class >> hashBytes: aByteArray [
	^ self hashBytes: aByteArray using: self algorithm
]

{ #category : 'hashing' }
MKFrameHash class >> hashBytes: aByteArray using: aString [
	"the hex digest of the whole buffer, or nil when the algorithm cannot run here"
	aString = 'sha256' ifTrue: [ ^ self sha256Hex: aByteArray ].
	^ nil
]

{ #category : 'hashing' }
MKFrameHash class >> sha256Hex: aByteArray [
	| out |
	out := ByteArray new: 32.
	MKCryptoLib uniqueInstance sha256: aByteArray len: aByteArray size out: out.
	^ self hexOf: out
]

{ #category : 'hashing' }
MKFrameHash class >> sha256HexOfString: aString [
	^ self sha256Hex: aString utf8Encoded
]

{ #category : 'hashing' }
MKFrameHash class >> hexOf: bytes [
	| s h |
	s := WriteStream on: String new.
	bytes do: [ :b |
		h := b printStringBase: 16.
		h size < 2 ifTrue: [ s nextPut: $0 ].
		s nextPutAll: h asLowercase ].
	^ s contents
]

{ #category : 'hashing' }
MKFrameHash class >> chain: aCollection [
	"one digest over a list of frame digests, so an edited entry in the list is detectable"
	| s |
	aCollection isEmpty ifTrue: [ ^ nil ].
	s := WriteStream on: String new.
	aCollection do: [ :each | each ifNotNil: [ s nextPutAll: each ] ].
	^ self hashBytes: s contents utf8Encoded
]
