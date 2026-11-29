| L M |
L := Smalltalk globals at: #MKAvLib.
L compile: 'muxVideo: v audio: a out: o bitrate: b ^ self ffiCall: #(int mkav_mux (char* v, char* a, char* o, int b))' classified: 'ffi'.
Object subclass: #MKMux instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
M := Smalltalk globals at: #MKMux.
M class compile: 'video: v audio: a to: o
	| r |
	r := MKAvLib uniqueInstance muxVideo: v audio: a out: o bitrate: 128000.
	r = 0 ifFalse: [ ^ self error: ''mux failed code '', r printString ].
	^ o' classified: 'api'.
