| texts durs chunks totalS ws data hdr put16 put32 |
Smalltalk compiler evaluate: ('mk_silence_defs.st' asFileReference contents).
Smalltalk compiler evaluate: ('mk_tts_defs.st' asFileReference contents).
texts := { 'The processor. This is how your computer actually thinks.'.
  'Every second, your CPU runs billions of tiny steps.'.
  'And every one of those steps comes down to just three moves: fetch, decode, execute.'.
  'The cycle never stops. Fetch, decode, execute, over and over, billions of times a second.'.
  'That rhythm is the clock speed, measured in gigahertz: billions of cycles every second.'.
  'The fastest memory in your computer lives inside the CPU itself: the registers.'.
  'A register answers in about one cycle. RAM takes around two hundred.'.
  'RAM is a city of cells, each one holding a single piece of data.'.
  'Between them sits the cache hierarchy: small, fast, and close to the core.'.
  'A cache hit is instant. A miss costs a hundred times more.'.
  'Inside the chip, the ALU is the calculator that does the actual math.'.
  'Everything it can do comes from a small vocabulary of instructions.'.
  'The program counter keeps its place: the address of the next instruction.'.
  'Pipelining turns the whole thing into an assembly line.'.
  'But branches break the flow. If this, then that, or else something else entirely.'.
  'So the CPU guesses the future, and it''s right more than ninety percent of the time.'.
  'Then one brain became many.'.
  'Eight cores means eight things happening at the exact same time.'.
  'But speed is not free. It costs power.'.
  'And power becomes heat, and heat is the enemy.'.
  'For fifty years, Moore''s law doubled the transistor count every two years.'.
  'So: fetch, decode, execute, billions of times a second. That is the whole trick.'.
  'And this video was rendered entirely inside Pharo. No browser, no Chrome, no JavaScript.' }.
durs := Array new: texts size.
chunks := Array new: texts size.
texts withIndexDo: [:txt :i | | tts rep |
  tts := (Smalltalk globals at: #MKEdgeTTS) voice: 'en-US-GuyNeural'.
  tts say: txt to: '/tmp/v3_raw.mp3'.
  LibC uniqueInstance system: 'ffmpeg -y -v error -i /tmp/v3_raw.mp3 -ar 44100 -ac 1 /tmp/v3_raw.wav'.
  rep := ((Smalltalk globals at: #MKSilenceTrimmer) on: '/tmp/v3_raw.wav') trimTo: '/tmp/v3_trim.wav'.
  durs at: i put: ((rep at: #kept) / 1000.0) + 1.2.
  chunks at: i put: ((Smalltalk globals at: #MKSilenceTrimmer) on: '/tmp/v3_trim.wav') samplesData.
  Stdio stdout nextPutAll: 'V3 ', i printString, ' dur=', ((durs at: i) roundTo: 0.01) printString; cr; flush ].
totalS := durs inject: 0 into: [:a :d | a + (d * 44100) rounded ].
data := ByteArray new: totalS * 2.
ws := data writeStream.
texts withIndexDo: [:txt :i | | smp padB |
  smp := chunks at: i.
  ws nextPutAll: smp.
  padB := ((durs at: i) * 44100) rounded * 2 - smp size.
  ws nextPutAll: (ByteArray new: padB) ].
hdr := ByteArray new: 44.
put16 := [:v :at | hdr at: at put: v \\ 256. hdr at: at + 1 put: (v bitShift: -8) ].
put32 := [:v :at | put16 value: v \\ 65536 value: at. put16 value: (v bitShift: -16) value: at + 2 ].
hdr replaceFrom: 1 to: 4 with: 'RIFF' startingAt: 1. put32 value: 36 + data size value: 5.
hdr replaceFrom: 9 to: 12 with: 'WAVE' startingAt: 1. hdr replaceFrom: 13 to: 16 with: 'fmt ' startingAt: 1.
put32 value: 16 value: 17. put16 value: 1 value: 21. put16 value: 1 value: 23.
put32 value: 44100 value: 25. put32 value: 88200 value: 29. put16 value: 2 value: 33. put16 value: 16 value: 35.
hdr replaceFrom: 37 to: 40 with: 'data' startingAt: 1. put32 value: data size value: 41.
'/tmp/narration_final.wav' asFileReference binaryWriteStreamDo: [:s | s nextPutAll: hdr; nextPutAll: data ].
'/tmp/scene_durations.txt' asFileReference writeStreamDo: [:s | durs do: [:d | s nextPutAll: (d roundTo: 0.01) printString; cr ] ].
Stdio stdout nextPutAll: 'V3-TOTAL dur=', ((durs inject: 0 into: [:a :d | a + d]) roundTo: 0.1) printString; cr; flush.
Smalltalk snapshot: false andQuit: true.
