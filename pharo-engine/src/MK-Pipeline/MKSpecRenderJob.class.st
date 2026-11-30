"One isolated spec-render worker. Renders one scene or a still per scene, scales the fixed 1920x1080 authoring canvas, and profiles draw/copy/pipe/wait time. The coordinator supplies cache paths and owns concurrency."
Class {
 #name : 'MKSpecRenderJob',
 #superclass : 'Object',
 #category : 'MK-Pipeline',
 #package : 'MK-Pipeline'
}

{ #category : 'running' }
MKSpecRenderJob >> run [
 | env spec mode index w h fps out nc sc build draw copy pipe wait total frames ba stream fifo done log cmd start ms memo reused |
 env := OSEnvironment current.
 spec := MKVideoSpec readFrom: (env at: 'MK_SPEC').
 mode := env at: 'MK_MODE' ifAbsent: [ 'scene' ].
 w := (env at: 'MK_W' ifAbsent: [ '960' ]) asInteger.
 h := (env at: 'MK_H' ifAbsent: [ '540' ]) asInteger.
 fps := (env at: 'MK_FPS' ifAbsent: [ '10' ]) asInteger.
 out := env at: 'MK_TARGET'.
 draw := 0. copy := 0. pipe := 0. wait := 0. build := 0. total := 0.
 mode = 'sheet' ifTrue: [
  spec scenes doWithIndex: [:d :i | | target |
   build := build + (Time millisecondsToRun: [ sc := (spec templateFor: d) build ]).
   nc := MKNCanvas width: w height: h.
   draw := draw + (Time millisecondsToRun: [ self draw: sc on: nc fraction: 0.75 width: w height: h ]).
   target := out asFileReference / ('scene-', i printString, '.bgra').
   ba := ByteArray new: w*h*4. LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w*h*4.
   target binaryWriteStreamDo: [:raw | raw nextPutAll: ba ] ].
  Stdio stdout nextPutAll: 'PROFILE build_ms=', build printString, ' draw_ms=', draw printString; lf; flush.
  ^ self ].
 index := (env at: 'MK_SCENE') asInteger.
 build := Time millisecondsToRun: [ sc := (spec templateFor: (spec scenes at: index)) build ].
 nc := MKNCanvas width: w height: h.
 memo := MKSpecFrameMemo new scene: sc. reused := 0.
 frames := (sc seconds * fps) rounded max: 1.
 ba := ByteArray new: w*h*4.
 fifo := out, '.fifo'. done := out, '.done'. log := out, '.fflog'.
 LibC uniqueInstance system: 'rm -f ', fifo, ' ', done, '; mkfifo ', fifo.
 cmd := '(ffmpeg -y -loglevel error -threads 1 -f rawvideo -pix_fmt bgra -s ', w printString, 'x', h printString, ' -r ', fps printString, ' -i ', fifo, ' -an -c:v libx264 -preset veryfast -threads 1 -crf 23 -pix_fmt yuv420p ', out, ' 2>', log, '; touch ', done, ') &'.
 LibC uniqueInstance system: cmd.
 stream := (File named: fifo) writeStream binary.
 [ 1 to: frames do: [:f |
  ((env at: 'MK_MEMO' ifAbsent: [ '1' ]) = '1' and: [ memo unchangedAt: f / frames * sc seconds ]) ifTrue: [ reused := reused + 1 ] ifFalse: [
   draw := draw + (Time millisecondsToRun: [ self draw: sc on: nc fraction: f / frames width: w height: h ]).
   copy := copy + (Time millisecondsToRun: [ LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w*h*4 ]) ].
  pipe := pipe + (Time millisecondsToRun: [ stream nextPutAll: ba ]) ] ] ensure: [ stream close ].
 wait := Time millisecondsToRun: [ [ done asFileReference exists ] whileFalse: [ (Delay forMilliseconds: 20) wait ] ].
 LibC uniqueInstance system: 'rm -f ', fifo, ' ', done.
 Stdio stdout nextPutAll: 'PROFILE scene=', index printString, ' frames=', frames printString, ' reused=', reused printString, ' build_ms=', build printString, ' draw_ms=', draw printString, ' copy_ms=', copy printString, ' pipe_ms=', pipe printString, ' encode_tail_ms=', wait printString; lf; flush
]

{ #category : 'drawing' }
MKSpecRenderJob >> draw: scene on: nc fraction: u width: w height: h [
 nc draw: [:c | c pathTransform restoreAfter: [
  c pathTransform scaleX: w / 1920.0 Y: h / 1080.0.
  scene paint value: c value: nc value: u ] ]
]
