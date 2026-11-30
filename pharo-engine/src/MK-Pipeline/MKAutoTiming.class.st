"
Timing rules in one place, so scene lengths follow the content (text length, number of shapes) and nobody types seconds by hand. A scene can still override with a seconds entry in the spec.
"
Class {
	#name : 'MKAutoTiming',
	#superclass : 'Object',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'timing' }
MKAutoTiming class >> readSeconds: aString [
	"time to read a caption: 14 characters per second plus 1.2 s, at least 2.5 s"
	^ ((aString size / 14.0) + 1.2) max: 2.5
]

{ #category : 'timing' }
MKAutoTiming class >> gapForNodes: n [
	"seconds between shapes appearing: 6 s spread over the nodes, between 0.08 and 0.3"
	^ ((6.0 / (n max: 1)) min: 0.3) max: 0.08
]

{ #category : 'timing' }
MKAutoTiming class >> buildSecondsNodes: n gap: g [
	"start delay 0.3 + all shapes + 2 s to look at it"
	^ 0.3 + (n * g) + 2
]
