"
Drives a mobject from an MKAudioEnvelope: scale (and optionally opacity) follow the loudness, or, with spectrum: true, each leaf follows its own frequency band (a ring or row of dots becomes an equalizer). Build with MKAudioPulse on: mob envelope: env, then set gain:, floor:, spectrum:; play it over the whole audio.
"
Class {
	#name : 'MKAudioPulse',
	#superclass : 'MKAnim',
	#instVars : [
		'env',
		'gain',
		'base',
		'spectrum',
		'opacityGain'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'instance creation' }
MKAudioPulse class >> on: m envelope: e [
	^ (self on: m) setEnvelope: e
]

{ #category : 'animation hooks' }
MKAudioPulse >> apply: a at: t [
	| ls |
	spectrum
		ifTrue: [
			ls := mob leaves.
			ls doWithIndex: [:l :i | | v |
				v := env bandAt: t band: i of: ls size.
				l st ds: l st ds * (base + (gain * v)).
				opacityGain > 0 ifTrue: [ l st dop: l st dop * ((1 - opacityGain) + (opacityGain * v)) ] ] ]
		ifFalse: [ | v |
			v := env rmsAt: t.
			mob st ds: mob st ds * (base + (gain * v)).
			opacityGain > 0 ifTrue: [ mob st dop: mob st dop * ((1 - opacityGain) + (opacityGain * v)) ] ]
]

{ #category : 'accessing' }
MKAudioPulse >> base: b [
	"scale when silent (default 1)"
	base := b
]

{ #category : 'accessing' }
MKAudioPulse >> gain: g [
	"extra scale at full loudness (default 0.3)"
	gain := g
]

{ #category : 'accessing' }
MKAudioPulse >> opacityGain: g [
	"0 = opacity untouched; 1 = invisible when silent"
	opacityGain := g
]

{ #category : 'initialization' }
MKAudioPulse >> setEnvelope: e [
	env := e. gain := 0.3. base := 1. spectrum := false. opacityGain := 0. rate := #linear:. dur := e duration
]

{ #category : 'accessing' }
MKAudioPulse >> spectrum: b [
	spectrum := b
]
