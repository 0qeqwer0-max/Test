"
Narration and typing pace helpers: seconds needed for N words at a given wpm, or N characters at a given cps.
"
Class {
	#name : 'MKPace',
	#superclass : 'Object',
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'building' }
MKPace class >> narration: s wpm: w [
	"seconds to speak s at w words per minute, plus a short breath"
	| words |
	words := (s substrings: ' ') size.
	^ (words / (w / 60.0)) + 0.4
]

{ #category : 'building' }
MKPace class >> typing: s cps: c [
	^ s size / c asFloat
]
