"
Text letters ride a wave.
"
Class {
	#name : 'MKWaveText',
	#superclass : 'MKAnim',
	#instVars : [
		'amp',
		'freq'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKWaveText >> apply: a at: t [
	| ls n |
	ls := mob leaves. n := ls size.
	ls doWithIndex: [:l :i | l st dy: l st dy + (amp * (MKRate thereAndBack: a) * ((((t - start) * freq) - (i / n * 1.5)) * 2 * Float pi) sin) ]
]

{ #category : 'initialization' }
MKWaveText >> setMob: m [
	super setMob: m. rate := #linear:. dur := 3. amp := 22. freq := 1.2
]
