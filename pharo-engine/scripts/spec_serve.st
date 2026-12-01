"Keep-warm render worker: serves scene/still jobs from the MK_QUEUE directory until a stop file
appears or it has been idle for MK_IDLE seconds (default 900). The image is preloaded
(scripts/fresh_snap.sh), so nothing is loaded here. Publishes its pid so a later command can
tell a live worker from a stale queue directory."
[ | dir last idle running |
dir := (OSEnvironment current at: 'MK_QUEUE' ifAbsent: [ self error: 'set MK_QUEUE' ]) asFileReference ensureCreateDirectory.
idle := ((OSEnvironment current at: 'MK_IDLE' ifAbsent: [ '900' ]) asInteger max: 30) * 1000.
(dir / 'pid') writeStreamDo: [:s | s nextPutAll: LibC uniqueInstance getpid printString ].
(dir / 'ready') writeStreamDo: [:s | s nextPutAll: 'ready' ].
last := Time millisecondClockValue.
running := true.
[ running ] whileTrue: [
	(dir / 'stop') exists
		ifTrue: [ running := false ]
		ifFalse: [
			((dir filesMatching: 'job-*.json') sorted: [:a :b | a basename < b basename ]) do: [:jf | | id job result |
				id := jf basenameWithoutExtension.
				[ job := STON fromString: jf contents.
				  result := MKSpecRenderJob new runJob: job ]
					on: Error do: [:e | result := 'WORKER-ERROR ', e messageText ].
				(dir / (id, '.done.tmp')) writeStreamDo: [:s | s nextPutAll: result ].
				(dir / (id, '.done.tmp')) renameTo: (id, '.done').
				jf delete.
				last := Time millisecondClockValue ].
			(Time millisecondClockValue - last) > idle ifTrue: [ running := false ] ].
	running ifTrue: [ (Delay forMilliseconds: 25 ) wait ] ].
(dir / 'ready') ensureDelete.
(dir / 'pid') ensureDelete.
Stdio stdout nextPutAll: 'WORKER-EXIT'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'SERVER-ERROR ', e messageText; lf; flush ].
Smalltalk snapshot: false andQuit: true.
