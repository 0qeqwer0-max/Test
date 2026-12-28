"One spec-render worker. Renders one scene or a still per scene, scales the fixed 1920x1080 authoring canvas, and profiles build/draw/copy/pipe/wait time. Can run one job from the environment or serve a file queue of jobs in one persistent image (serveQueue:). Per-scene FIFOs and temp files stay unique per job, so scenes stay isolated even in a shared image."
Class {
 #name : 'MKSpecRenderJob',
 #superclass : 'Object',
 #category : 'MK-Pipeline',
 #package : 'MK-Pipeline'
}

{ #category : 'running' }
MKSpecRenderJob >> run [
 | env d r |
 env := OSEnvironment current.
 d := Dictionary new
  at: 'spec' put: (env at: 'MK_SPEC');
  at: 'mode' put: (env at: 'MK_MODE' ifAbsent: [ 'scene' ]);
  at: 'w' put: (env at: 'MK_W' ifAbsent: [ '960' ]) asInteger;
  at: 'h' put: (env at: 'MK_H' ifAbsent: [ '540' ]) asInteger;
  at: 'fps' put: (env at: 'MK_FPS' ifAbsent: [ '10' ]) asInteger;
  at: 'target' put: (env at: 'MK_TARGET');
  at: 'scene' put: ((env at: 'MK_SCENE' ifAbsent: [ '0' ]) asInteger);
  at: 'preset' put: (env at: 'MK_PRESET' ifAbsent: [ 'veryfast' ]);
  at: 'memo' put: ((env at: 'MK_MEMO' ifAbsent: [ '1' ]) = '1' ifTrue: [ 1 ] ifFalse: [ 0 ]);
  at: 'strict' put: ((env at: 'MK_STRICT' ifAbsent: [ '0' ]) = '1' ifTrue: [ 1 ] ifFalse: [ 0 ]);
  at: 'manifest' put: ((env at: 'MK_MANIFEST' ifAbsent: [ '1' ]) = '1' ifTrue: [ 1 ] ifFalse: [ 0 ]);
  yourself.
 r := self runJob: d. Stdio stdout nextPutAll: r; lf; flush
]

{ #category : 'running' }
MKSpecRenderJob >> runJob: job [
 | spec mode index w h fps out nc sc build draw copy pipe wait frames ba stream fifo done log cmd memo reused man previous strict hashMs want manifestOn |
 spec := MKVideoSpec readFrom: (job at: 'spec').
 mode := job at: 'mode'.
 w := job at: 'w'. h := job at: 'h'. fps := job at: 'fps'.
 out := job at: 'target'.
 draw := 0. copy := 0. pipe := 0. wait := 0. build := 0.
 mode = 'sheet' ifTrue: [
  spec scenes doWithIndex: [:d :i | | target |
   build := build + (Time millisecondsToRun: [ sc := (spec templateFor: d) build ]).
   nc := MKNCanvas width: w height: h.
   draw := draw + (Time millisecondsToRun: [ self draw: sc on: nc fraction: 0.75 width: w height: h ]).
   target := out asFileReference / ('scene-', i printString, '.bgra').
   ba := ByteArray new: w*h*4. LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w*h*4.
   target binaryWriteStreamDo: [:raw | raw nextPutAll: ba ] ].
  Stdio stdout nextPutAll: 'PROFILE build_ms=', build printString, ' draw_ms=', draw printString; lf; flush.
  ^ 'PROFILE build_ms=', build printString, ' draw_ms=', draw printString ].
 index := job at: 'scene'.
 build := Time millisecondsToRun: [ sc := (spec templateFor: (spec scenes at: index)) build ].
 nc := MKNCanvas width: w height: h.
 memo := MKSpecFrameMemo new scene: sc. reused := 0.
 frames := (sc seconds * fps) rounded max: 1.
 manifestOn := job at: 'manifest' ifAbsent: [ 1 ].
 man := MKManifest forSpec: (job at: 'spec') output: out.
 manifestOn = 1 ifTrue: [ man hashSourcesFrom: (job at: 'engineRoot' ifAbsent: [ nil ]) ].
 man frameCount: frames.
 strict := job at: 'strict' ifAbsent: [ 0 ].
 hashMs := 0.
 (strict = 1 and: [ (out, '.build.json') asFileReference exists ])
  ifTrue: [ previous := MKManifest readFrom: out, '.build.json' ]
  ifFalse: [ strict := 0 ].
 ba := ByteArray new: w*h*4.
 fifo := out, '.fifo'. done := out, '.done'. log := out, '.fflog'.
 LibC uniqueInstance system: 'rm -f ', done.
 (job at: 'fifoReady' ifAbsent: [ 0 ]) = 1 ifFalse: [ LibC uniqueInstance system: 'rm -f ', fifo, '; mkfifo ', fifo ].
 cmd := '(ffmpeg -y -loglevel error -threads 1 -f rawvideo -pix_fmt bgra -s ', w printString, 'x', h printString, ' -r ', fps printString, ' -i ', fifo, ' -an -c:v libx264 -preset ', (job at: 'preset' ifAbsent: [ 'veryfast' ]), ' -threads 1 -crf 23 -pix_fmt yuv420p ', out, ' 2>', log, '; touch ', done, ') &'.
 LibC uniqueInstance system: cmd.
 stream := (File named: fifo) writeStream binary.
 [ 1 to: frames do: [:f |
  ((job at: 'memo' ifAbsent: [ 1 ]) = 1 and: [ memo unchangedAt: f / frames * sc seconds ]) ifTrue: [ reused := reused + 1 ] ifFalse: [
   draw := draw + (Time millisecondsToRun: [ self draw: sc on: nc fraction: f / frames width: w height: h ]).
   copy := copy + (Time millisecondsToRun: [ LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w*h*4 ]) ].
  pipe := pipe + (Time millisecondsToRun: [ stream nextPutAll: ba ]).
  manifestOn = 1 ifTrue: [ hashMs := hashMs + (Time millisecondsToRun: [ man addFrame: ba ]) ].
  strict = 1 ifTrue: [
   want := previous verifyFrame: ba index: f.
   want ifNotNil: [ Error signal: 'MK_STRICT ', want ] ] ] ] ensure: [ stream close ].
 wait := Time millisecondsToRun: [ [ done asFileReference exists ] whileFalse: [ (Delay forMilliseconds: 20) wait ] ].
 LibC uniqueInstance system: 'rm -f ', fifo, ' ', done.
 manifestOn = 1 ifTrue: [
  man seal.
  man writeTo: out, '.build.json' ].
 ^ 'PROFILE scene=', index printString, ' frames=', frames printString, ' reused=', reused printString, ' build_ms=', build printString, ' draw_ms=', draw printString, ' copy_ms=', copy printString, ' pipe_ms=', pipe printString, ' encode_tail_ms=', wait printString, ' hash_ms=', hashMs printString, ' manifest=', (out, '.build.json'), ' frames_hashed=', man frames size printString, ' frame_algorithm=', man frameAlgorithm
]

{ #category : 'running' }
MKSpecRenderJob class >> serveQueue: dirPath [
 "One image, many jobs: watches dir for job-N.json (STON dictionary with the runJob: keys), writes job-N.done with the profile line or the error. Stops on a stop file. State between scenes: fresh MKVideoSpec per job; class-level content-keyed caches (font widths, Arabic forms) persist, which is the point of keeping the image warm."
 | dir |
 dir := dirPath asFileReference ensureCreateDirectory.
 (dir / 'ready') writeStreamDo: [:s | s nextPutAll: 'ready' ].
 [ (dir / 'stop') exists ] whileFalse: [
  ((dir filesMatching: 'job-*.json') sorted: [:a :b | a basename < b basename ]) do: [:jf | | id job result |
   id := jf basenameWithoutExtension.
   [ job := STON fromString: jf contents.
     result := self new runJob: job ]
    on: Error do: [:e | result := 'WORKER-ERROR ', e messageText ].
   (dir / (id, '.done')) writeStreamDo: [:s | s nextPutAll: result ].
   jf delete ].
  (Delay forMilliseconds: 80 ) wait ].
 ^ 'stopped'
]

{ #category : 'drawing' }
MKSpecRenderJob >> draw: scene on: nc fraction: u width: w height: h [
 nc draw: [:c | c pathTransform restoreAfter: [
  c pathTransform scaleX: w / 1920.0 Y: h / 1080.0.
  scene paint value: c value: nc value: u ] ]
]
