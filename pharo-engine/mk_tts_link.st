| texts idx |
Smalltalk compiler evaluate: ('mk_silence_defs.st' asFileReference contents).
Smalltalk compiler evaluate: ('mk_tts_defs.st' asFileReference contents).
texts := { 'The processor. This is how your computer actually thinks.'.
  'Every second, your CPU runs billions of tiny steps.'.
  'And every one of those steps comes down to just three moves: fetch, decode, execute.' }.
idx := 0.
texts do: [:txt | | i tts ms1 ms2 rep |
  idx := idx + 1. i := idx printString.
  tts := (Smalltalk globals at: #MKEdgeTTS) voice: 'en-US-GuyNeural'.
  ms1 := tts say: txt to: '/tmp/tts_link_', i, '.mp3'.
  ms2 := Time millisecondsToRun: [ LibC uniqueInstance system: 'ffmpeg -y -v error -i /tmp/tts_link_', i, '.mp3 -ar 44100 -ac 1 /tmp/tts_link_', i, '.wav' ].
  rep := ((Smalltalk globals at: #MKSilenceTrimmer) on: '/tmp/tts_link_', i, '.wav') trimTo: '/tmp/tts_linktrim_', i, '.wav'.
  Stdio stdout nextPutAll: 'LINK ', i, ' tts=', ms1 printString, 'ms cvt=', ms2 printString, 'ms speech=', (rep at: #kept) printString, 'ms removed=', ((rep at: #orig) - (rep at: #kept)) printString, 'ms'; cr; flush ].
Smalltalk snapshot: false andQuit: true.
