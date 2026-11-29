Object subclass: #MKEdgeTTS instanceVariableNames: 'voice rate' classVariableNames: '' package: 'MontageKit'.
(Smalltalk globals at: #MKEdgeTTS) class compile: 'voice: aVoice ^ self new initVoice: aVoice' classified: 'instance creation'.
(Smalltalk globals at: #MKEdgeTTS) compile: 'initVoice: v voice := v. rate := ''+0%''' classified: 'init'.
(Smalltalk globals at: #MKEdgeTTS) compile: 'rate: r rate := r' classified: 'tuning'.
(Smalltalk globals at: #MKEdgeTTS) compile: 'say: text to: outPath | ms rc | ''/tmp/mk_tts_text.txt'' asFileReference writeStreamDo: [:s | s nextPutAll: text ]. ms := Time millisecondsToRun: [ rc := LibC uniqueInstance system: ''edge-tts --voice '', voice, '' --rate '', rate, '' --file /tmp/mk_tts_text.txt --write-media '', outPath, '' >/dev/null 2>&1'' ]. rc = 0 ifFalse: [ self error: ''edge-tts failed'' ]. ^ ms' classified: 'action'.
