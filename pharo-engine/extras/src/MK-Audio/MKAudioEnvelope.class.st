"
Loudness and spectrum of a PCM16 WAV file, read straight from the file, so visuals can follow a voice or music. rmsAt: gives the smoothed loudness 0..1 (relative to the loudest moment), bandAt:of: gives the energy 0..1 of one of n log-spaced frequency bands (Goertzel). Times are seconds.
"
Class {
	#name : 'MKAudioEnvelope',
	#superclass : 'Object',
	#instVars : [
		'samples',
		'rate',
		'hop',
		'rms',
		'peakBand',
		'bandCache'
	],
	#category : 'MK-Audio',
	#package : 'MK-Audio'
}

{ #category : 'instance creation' }
MKAudioEnvelope class >> fromSamples: arr rate: r [
	"arr: mono samples in -1..1"
	^ self new setSamples: arr rate: r
]

{ #category : 'instance creation' }
MKAudioEnvelope class >> fromWav: path [
	"PCM16, mono or stereo (channels averaged)"
	| bytes pos ch sr bits n id size dataStart dataSize arr |
	bytes := path asFileReference binaryReadStreamDo: [:s | s upToEnd ].
	(bytes size > 44 and: [ (bytes copyFrom: 1 to: 4) asString = 'RIFF' ]) ifFalse: [ self error: 'not a WAV file' ].
	pos := 13. ch := 1. sr := 44100. bits := 16. dataStart := nil.
	[ pos + 8 <= bytes size and: [ dataStart isNil ] ] whileTrue: [
		id := (bytes copyFrom: pos to: pos + 3) asString.
		size := (bytes at: pos + 4) + ((bytes at: pos + 5) << 8) + ((bytes at: pos + 6) << 16) + ((bytes at: pos + 7) << 24).
		id = 'fmt ' ifTrue: [
			ch := (bytes at: pos + 10) + ((bytes at: pos + 11) << 8).
			sr := (bytes at: pos + 12) + ((bytes at: pos + 13) << 8) + ((bytes at: pos + 14) << 16) + ((bytes at: pos + 15) << 24).
			bits := (bytes at: pos + 22) + ((bytes at: pos + 23) << 8) ].
		id = 'data'
			ifTrue: [ dataStart := pos + 8. dataSize := size min: bytes size - dataStart + 1 ]
			ifFalse: [ pos := pos + 8 + size + (size \\ 2) ] ].
	dataStart isNil ifTrue: [ self error: 'no data chunk' ].
	bits = 16 ifFalse: [ self error: 'only PCM16 supported' ].
	n := dataSize // (2 * ch).
	arr := Array new: n.
	1 to: n do: [:i | | acc |
		acc := 0.
		0 to: ch - 1 do: [:c | | p v |
			p := dataStart + (((i - 1) * ch + c) * 2).
			v := (bytes at: p) + ((bytes at: p + 1) << 8).
			v > 32767 ifTrue: [ v := v - 65536 ].
			acc := acc + v ].
		arr at: i put: acc / (ch * 32768.0) ].
	^ self fromSamples: arr rate: sr
]

{ #category : 'analysis' }
MKAudioEnvelope >> bandAt: t of: n [
	"energy 0..1 of band k (1..n) is read with bandAt:band:of:; this answers the whole spectrum as an Array of n values"
	^ (1 to: n) collect: [:k | self bandAt: t band: k of: n ]
]

{ #category : 'analysis' }
MKAudioEnvelope >> bandAt: t band: k of: n [
	"Goertzel on a 1024 sample window centred on t; band centres are log-spaced 90..3500 Hz; scaled by the loudest value seen for that band layout"
	| key v |
	key := { (t * 50) rounded. k. n }.
	^ bandCache at: key ifAbsentPut: [
		v := self goertzel: (90 * ((3500 / 90.0) raisedTo: (k - 0.5) / n)) at: t.
		(v / (self bandPeak: n) ) min: 1.0 ]
]

{ #category : 'analysis' }
MKAudioEnvelope >> bandPeak: n [
	"loudest band value over the whole file, sampled every 0.05 s (cached per n)"
	^ peakBand at: n ifAbsentPut: [ | m |
		m := 1.0e-9.
		0 to: (self duration / 0.05) floor do: [:i |
			1 to: n do: [:k | m := m max: (self goertzel: (90 * ((3500 / 90.0) raisedTo: (k - 0.5) / n)) at: i * 0.05) ] ].
		m ]
]

{ #category : 'accessing' }
MKAudioEnvelope >> duration [
	^ samples size / rate
]

{ #category : 'analysis' }
MKAudioEnvelope >> goertzel: freq at: t [
	| w c s0 s1 s2 centre from n |
	n := 1024. centre := (t * rate) rounded. from := centre - (n // 2).
	w := 2 * Float pi * freq / rate. c := 2 * w cos.
	s1 := 0.0. s2 := 0.0.
	1 to: n do: [:i | | idx x win |
		idx := from + i.
		x := (idx between: 1 and: samples size) ifTrue: [ samples at: idx ] ifFalse: [ 0.0 ].
		win := 0.5 - (0.5 * (2 * Float pi * i / n) cos).
		s0 := (x * win) + (c * s1) - s2.
		s2 := s1. s1 := s0 ].
	^ ((s1 * s1) + (s2 * s2) - (c * s1 * s2)) max: 0.0
]

{ #category : 'analysis' }
MKAudioEnvelope >> rmsAt: t [
	"smoothed loudness 0..1 relative to the loudest moment (hop 10 ms, linear interpolation); 0 outside the file"
	| p i f a b |
	(t < 0 or: [ t > self duration ]) ifTrue: [ ^ 0.0 ].
	p := t / hop. i := p floor. f := p - i.
	a := rms at: (i + 1 min: rms size) . b := rms at: (i + 2 min: rms size).
	^ a + ((b - a) * f)
]

{ #category : 'initialization' }
MKAudioEnvelope >> setSamples: arr rate: r [
	| win raw peak |
	samples := arr. rate := r. hop := 0.01. peakBand := Dictionary new. bandCache := Dictionary new.
	win := (rate * 0.03) rounded max: 1.
	raw := (0 to: (samples size / (rate * hop)) floor) collect: [:h | | from to s |
		from := ((h * hop * rate) rounded - (win // 2) max: 1).
		to := (from + win - 1) min: samples size.
		s := 0.0.
		from to: to do: [:j | s := s + ((samples at: j) squared) ].
		to >= from ifTrue: [ (s / (to - from + 1)) sqrt ] ifFalse: [ 0.0 ] ].
	peak := raw inject: 1.0e-9 into: [:m :v | m max: v ].
	rms := raw collect: [:v | v / peak ]
]
