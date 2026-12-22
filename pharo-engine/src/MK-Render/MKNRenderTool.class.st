"
Renders scenes (or a toolkit timeline) to H.264 through an ffmpeg pipe, applying MKPostFx when installed.
"
Class {
	#name : 'MKNRenderTool',
	#superclass : 'Object',
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'operations' }
MKNRenderTool >> render: scenes w: w h: h fps: fps to: outPath [
	"same as the original render:, plus an optional per-frame post filter hook (global MKPostFx)"
	| surf nc ba libc stream fifo ffCmd o total i |
	o := Stdio stdout.
	fifo := '/tmp/mkn_fifo_', outPath hash printString.
	LibC uniqueInstance system: 'rm -f ', fifo, ' && mkfifo ', fifo.
	ffCmd := '(ffmpeg -y -loglevel error -f rawvideo -pix_fmt bgra -s ', w printString, 'x', h printString, ' -r ', fps printString, ' -i ', fifo, ' -c:v libx264 -preset fast -pix_fmt yuv420p ', outPath, ' > /tmp/mkn_ff.log 2>&1; touch /tmp/mkn_ff.done) &'.
	LibC uniqueInstance system: 'rm -f /tmp/mkn_ff.done'.
	LibC uniqueInstance system: ffCmd.
	nc := MKNCanvas width: w height: h.
	surf := nc surface.
	libc := LibC uniqueInstance.
	ba := ByteArray new: w*h*4.
	stream := (File named: fifo) writeStream binary.
	total := (scenes sum: [:s | s seconds]) * fps.
	i := 0.
	scenes do: [:sc | | frames |
		frames := (sc seconds * fps) rounded.
		1 to: frames do: [:f | | t |
			t := f / frames.
			nc draw: [:c | sc paint value: c value: nc value: t ].
			libc memCopy: surf getDataPtr to: ba size: w*h*4.
			(Smalltalk globals at: #MKPostActive ifAbsent: [ nil ]) ifNotNil: [:pf | pf apply: ba w: w h: h t: f / fps ].
			stream nextPutAll: ba.
			i := i + 1.
			i \\ 300 = 0 ifTrue: [ o nextPutAll: 'frame ', i printString, '/', total printString; lf; flush ] ] ].
	stream close.
	[ (File named: '/tmp/mkn_ff.done') exists ] whileFalse: [ (Delay forMilliseconds: 500) wait ].
	LibC uniqueInstance system: 'rm -f ', fifo.
	o nextPutAll: 'MKN-RENDER-DONE ', outPath; lf; flush
]

{ #category : 'operations' }
MKNRenderTool >> renderNative: scenes w: w h: h fps: fps to: outPath [ | nc surf enc |
	nc := MKNCanvas width: w height: h. surf := nc surface.
	enc := MKEncoder path: outPath w: w h: h fps: fps.
	scenes do: [:sc | | frames |
		frames := (sc seconds * fps) rounded.
		1 to: frames do: [:f |
			nc draw: [:c | sc paint value: c value: nc value: f / frames ].
			enc addPointer: surf getDataPtr ] ].
	enc finish.
	Stdio stdout nextPutAll: 'MKN-RENDER-DONE ', outPath; lf; flush
]

{ #category : 'operations' }
MKNRenderTool >> renderStill: scene w: w h: h to: outPath [
	"One frame at the canvas size: the scene is laid out for w x h and drawn fully revealed, then ffmpeg writes a PNG."
	| nc ba raw done cmd |
	nc := MKNCanvas width: w height: h.
	nc draw: [ :c | c setPaint: (Color r: 0.04 g: 0.07 b: 0.14). c drawShape: (0 @ 0 corner: w @ h) ].
	nc draw: [ :c | scene paint value: c value: nc value: 1.0 ].
	ba := ByteArray new: w * h * 4.
	LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: w * h * 4.
	raw := '/tmp/mkn_still_', outPath hash printString, '.bgra'.
	done := '/tmp/mkn_still_', outPath hash printString, '.done'.
	(File named: raw) writeStreamDo: [ :s | s binary; nextPutAll: ba ].
	LibC uniqueInstance system: 'rm -f ', done.
	cmd := '(ffmpeg -y -loglevel error -f rawvideo -pix_fmt bgra -s ', w printString, 'x', h printString, ' -i ', raw, ' -frames:v 1 ', outPath, ' > /tmp/mkn_still.log 2>&1; touch ', done, ') &'.
	LibC uniqueInstance system: cmd.
	[ done asFileReference exists ] whileFalse: [ (Delay forMilliseconds: 100) wait ].
	LibC uniqueInstance system: 'rm -f ', raw, ' ', done.
	Stdio stdout nextPutAll: 'MKN-STILL-DONE ', outPath; lf; flush
]
