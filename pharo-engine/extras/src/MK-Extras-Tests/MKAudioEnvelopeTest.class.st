"
SUnit tests for MKAudioEnvelope (synthetic samples: silence, a 440 Hz tone, a WAV round trip) and MKAudioPulse.
"
Class {
	#name : 'MKAudioEnvelopeTest',
	#superclass : 'TestCase',
	#category : 'MK-Extras-Tests',
	#package : 'MK-Extras-Tests'
}

{ #category : 'helpers' }
MKAudioEnvelopeTest >> toneThenSilence [
	"1 s of 440 Hz at 8000 Hz, then 1 s of silence"
	^ MKAudioEnvelope fromSamples: ((1 to: 16000) collect: [:i | i <= 8000 ifTrue: [ 0.5 * (2 * Float pi * 440 * i / 8000) sin ] ifFalse: [ 0.0 ] ]) rate: 8000
]

{ #category : 'tests' }
MKAudioEnvelopeTest >> testBandFollowsFrequency [
	| e best |
	e := self toneThenSilence.
	best := (1 to: 8) detectMax: [:k | e bandAt: 0.5 band: k of: 8 ].
	"440 Hz lies between 90 and 3500 Hz log-spaced: band centres 90*38.9^((k-0.5)/8); k=4 is ~ 390 Hz"
	self assert: (best between: 3 and: 5).
	self assert: (e bandAt: 1.5 band: best of: 8) < 0.01
]

{ #category : 'tests' }
MKAudioEnvelopeTest >> testPulseScalesMobWithLoudness [
	| e m p |
	e := self toneThenSilence.
	m := MKMob circle: 10.
	p := MKAudioPulse on: m envelope: e.
	p gain: 0.5.
	m st ds: 1. p applyAt: 0.5.
	self assert: ((m st ds - 1.5) abs < 0.05).
	m st ds: 1. p applyAt: 1.5.
	self assert: ((m st ds - 1.0) abs < 0.01)
]

{ #category : 'tests' }
MKAudioEnvelopeTest >> testRmsToneThenSilence [
	| e |
	e := self toneThenSilence.
	self assert: (e rmsAt: 0.5) > 0.9.
	self assert: (e rmsAt: 1.5) < 0.01.
	self assert: (e rmsAt: -1) = 0.
	self assert: (e rmsAt: 99) = 0.
	self assert: (e duration closeTo: 2)
]

{ #category : 'tests' }
MKAudioEnvelopeTest >> testWavRoundTrip [
	| f bytes n |
	f := FileReference newTempFilePrefix: 'mkenv' suffix: '.wav'.
	n := 800.
	bytes := ByteArray new: 44 + (n * 2).
	bytes replaceFrom: 1 to: 4 with: 'RIFF' asByteArray.
	bytes replaceFrom: 9 to: 16 with: 'WAVEfmt ' asByteArray.
	bytes at: 17 put: 16. bytes at: 21 put: 1. bytes at: 23 put: 1.
	bytes at: 25 put: 8000 \\ 256. bytes at: 26 put: 8000 // 256.
	bytes at: 35 put: 16.
	bytes replaceFrom: 37 to: 40 with: 'data' asByteArray.
	bytes at: 41 put: (n * 2) \\ 256. bytes at: 42 put: (n * 2) // 256.
	1 to: n do: [:i | | v |
		v := (16000 * (2 * Float pi * 400 * i / 8000) sin) rounded.
		v < 0 ifTrue: [ v := v + 65536 ].
		bytes at: 43 + ((i - 1) * 2) put: v \\ 256. bytes at: 44 + ((i - 1) * 2) put: v // 256 ].
	f binaryWriteStreamDo: [:s | s nextPutAll: bytes ].
	[ | e |
	e := MKAudioEnvelope fromWav: f fullName.
	self assert: ((e duration - 0.1) abs < 0.001).
	self assert: (e rmsAt: 0.05) > 0.9 ] ensure: [ f delete ]
]
