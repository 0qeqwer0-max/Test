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
