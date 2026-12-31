"
Trims silence from a WAV file. Not re-verified in the refactor.
"
Class {
	#name : 'MKSilenceTrimmer',
	#superclass : 'Object',
	#instVars : [
		'path',
		'threshold',
		'minSil',
		'pad',
		'rate',
		'bytes',
		'dataOff',
		'nSamples'
	],
	#category : 'MK-Audio',
	#package : 'MK-Audio'
}

{ #category : 'instance creation' }
MKSilenceTrimmer class >> on: aPath [ ^ self new initPath: aPath
]

{ #category : 'initialization' }
MKSilenceTrimmer >> initPath: p [ path := p. threshold := 700. minSil := 0.2. pad := 0.1. rate := 44100. bytes := p asFileReference binaryReadStream contents. self scanChunks
]

{ #category : 'operations' }
MKSilenceTrimmer >> keptIntervals [ | ints segStart i j minSilS padS | minSilS := (minSil * rate) rounded. padS := (pad * rate) rounded. ints := OrderedCollection new. segStart := 0. i := 0. [ i < nSamples ] whileTrue: [ (self loudAt: i) ifTrue: [ i := i + 1 ] ifFalse: [ j := i. [ j < nSamples and: [ (self loudAt: j) not ] ] whileTrue: [ j := j + 1 ]. (j - i) >= minSilS ifTrue: [ | s0 | s0 := segStart max: (ints isEmpty ifTrue: [ 0 ] ifFalse: [ (ints last at: 2) + 1 ]). ints add: (Array with: s0 with: ((i + padS - 1) min: (nSamples - 1))). segStart := (j - padS) max: 0 ]. i := j ] ]. ints add: (Array with: segStart with: nSamples - 1). ^ ints
]

{ #category : 'accessing' }
MKSilenceTrimmer >> le32At: i [ ^ (bytes at: i) + ((bytes at: i+1) bitShift: 8) + ((bytes at: i+2) bitShift: 16) + ((bytes at: i+3) bitShift: 24)
]

{ #category : 'operations' }
MKSilenceTrimmer >> loudAt: i [ | s | s := (bytes at: dataOff + (i * 2)) + ((bytes at: dataOff + (i * 2) + 1) bitShift: 8). s >= 32768 ifTrue: [ s := s - 65536 ]. ^ s abs >= threshold
]

{ #category : 'accessing' }
MKSilenceTrimmer >> minSilence: s [ minSil := s
]

{ #category : 'accessing' }
MKSilenceTrimmer >> padding: p [ pad := p
]

{ #category : 'accessing' }
MKSilenceTrimmer >> samplesData [ ^ bytes copyFrom: dataOff to: dataOff + (nSamples * 2) - 1
]

{ #category : 'operations' }
MKSilenceTrimmer >> scanChunks [ | off id sz | off := 13. [ off + 8 <= bytes size ] whileTrue: [ id := (bytes copyFrom: off to: off + 3) asString. sz := self le32At: off + 4. id = 'data' ifTrue: [ dataOff := off + 8. nSamples := sz // 2. ^ self ]. off := off + 8 + sz ]. self error: 'no data chunk'
]

{ #category : 'accessing' }
MKSilenceTrimmer >> threshold: t [ threshold := t
]

{ #category : 'operations' }
MKSilenceTrimmer >> trimTo: outPath [ | ints data ws hdr put16 put32 keptS | ints := self keptIntervals. keptS := ints inject: 0 into: [:a :iv | a + (iv at: 2) - (iv at: 1) + 1]. data := ByteArray new: keptS * 2. ws := data writeStream. ints do: [:iv | ws nextPutAll: (bytes copyFrom: dataOff + ((iv at: 1) * 2) to: dataOff + ((iv at: 2) * 2) + 1) ]. hdr := ByteArray new: 44. put16 := [:v :at | hdr at: at put: v \\ 256. hdr at: at + 1 put: (v bitShift: -8) ]. put32 := [:v :at | put16 value: v \\ 65536 value: at. put16 value: (v bitShift: -16) value: at + 2 ]. hdr replaceFrom: 1 to: 4 with: 'RIFF' startingAt: 1. put32 value: 36 + data size value: 5. hdr replaceFrom: 9 to: 12 with: 'WAVE' startingAt: 1. hdr replaceFrom: 13 to: 16 with: 'fmt ' startingAt: 1. put32 value: 16 value: 17. put16 value: 1 value: 21. put16 value: 1 value: 23. put32 value: rate value: 25. put32 value: rate * 2 value: 29. put16 value: 2 value: 33. put16 value: 16 value: 35. hdr replaceFrom: 37 to: 40 with: 'data' startingAt: 1. put32 value: data size value: 41. outPath asFileReference binaryWriteStreamDo: [:s | s nextPutAll: hdr; nextPutAll: data ]. ^ Dictionary new at: #orig put: (nSamples / 44.1) rounded; at: #kept put: (keptS / 44.1) rounded; yourself
]
