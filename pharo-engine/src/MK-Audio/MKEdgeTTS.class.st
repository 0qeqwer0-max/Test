"
Wrapper around the edge-tts command-line voice. Not re-verified in the refactor.
"
Class {
	#name : 'MKEdgeTTS',
	#superclass : 'Object',
	#instVars : [
		'voice',
		'rate'
	],
	#category : 'MK-Audio',
	#package : 'MK-Audio'
}

{ #category : 'instance creation' }
MKEdgeTTS class >> voice: aVoice [ ^ self new initVoice: aVoice
]

{ #category : 'initialization' }
MKEdgeTTS >> initVoice: v [ voice := v. rate := '+0%'
]

{ #category : 'accessing' }
MKEdgeTTS >> rate: r [ rate := r
]

{ #category : 'operations' }
MKEdgeTTS >> say: text to: outPath [ | ms rc | '/tmp/mk_tts_text.txt' asFileReference writeStreamDo: [:s | s nextPutAll: text ]. ms := Time millisecondsToRun: [ rc := LibC uniqueInstance system: 'edge-tts --voice ', voice, ' --rate ', rate, ' --file /tmp/mk_tts_text.txt --write-media ', outPath, ' >/dev/null 2>&1' ]. rc = 0 ifFalse: [ self error: 'edge-tts failed' ]. ^ ms
]
