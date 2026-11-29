| L E |
FFILibrary subclass: #MKAvLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L := Smalltalk globals at: #MKAvLib.
L compile: 'unixLibraryName ^ ''/downloads/pharo/libmkav.so''' classified: 'lib'.
L compile: 'encOpen: path w: w h: h fps: f crf: c preset: p ^ self ffiCall: #(void* mkav_enc_open (char* path, int w, int h, int f, int c, char* p))' classified: 'ffi'.
L compile: 'encFrame: e data: d stride: s ^ self ffiCall: #(int mkav_enc_frame (void* e, void* d, int s))' classified: 'ffi'.
L compile: 'encClose: e ^ self ffiCall: #(int mkav_enc_close (void* e))' classified: 'ffi'.
Object subclass: #MKEncoder instanceVariableNames: 'h w stride frames' classVariableNames: '' package: 'MontageKit-Native'.
E := Smalltalk globals at: #MKEncoder.
E compile: 'h ^ h' classified: 'acc'.
E compile: 'frames ^ frames' classified: 'acc'.
E compile: 'path: p w: aw h: ah fps: f
  w := aw. h := ah. stride := aw * 4. frames := 0.
  h := (MKAvLib uniqueInstance encOpen: p w: aw h: ah fps: f crf: 23 preset: ''fast'').
  h isNull ifTrue: [ ^ self error: ''encoder open failed'' ]' classified: 'api'.
E compile: 'add: bytes
  | r |
  bytes size = (stride * 0 + (w * 4 * (bytes size // (w * 4)))) ifFalse: [ ^ self error: ''bad frame size'' ].
  r := MKAvLib uniqueInstance encFrame: h data: bytes stride: stride.
  r < 0 ifTrue: [ ^ self error: ''encode failed '', r printString ].
  frames := frames + 1' classified: 'api'.
E compile: 'finish ^ MKAvLib uniqueInstance encClose: h' classified: 'api'.
E class compile: 'path: p w: w h: h fps: f ^ self new path: p w: w h: h fps: f; yourself' classified: 'api'.
Transcript show: 'ENC-LOADED'; cr.
(Smalltalk globals at: #MKNRenderTool) compile: 'renderNative: scenes w: w h: h fps: fps to: outPath | nc surf enc |
	nc := MKNCanvas width: w height: h. surf := nc surface.
	enc := MKEncoder path: outPath w: w h: h fps: fps.
	scenes do: [:sc | | frames |
		frames := (sc seconds * fps) rounded.
		1 to: frames do: [:f |
			nc draw: [:c | sc paint value: c value: nc value: f / frames ].
			enc addPointer: surf getDataPtr ] ].
	enc finish.
	Stdio stdout nextPutAll: ''MKN-RENDER-DONE '', outPath; lf; flush' classified: 'render'.
(Smalltalk globals at: #MKEncoder) compile: 'addPointer: ptr
  | r |
  r := MKAvLib uniqueInstance encFrame: h data: ptr stride: stride.
  r < 0 ifTrue: [ ^ self error: ''encode failed '', r printString ].
  frames := frames + 1' classified: 'api'.
(Smalltalk globals at: #MKNCanvas) compile: 'arPaint: name on: c
	| cache key |
	cache := Smalltalk globals at: #MKArPaintCache ifAbsentPut: [ Dictionary new ].
	key := name -> c identityHash.
	^ cache at: key ifAbsentPut: [ (self arForm: name) asAthensPaintOn: c ]' classified: 'arabic'.
(Smalltalk globals at: #MKNCanvas) compile: 'ar: name rightX: x y: y alpha: a on: c | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: x - img width + 10 Y: y.
		c setPaint: (self arPaint: name on: c).
		c drawShape: (0@0 corner: img extent) ]' classified: 'arabic'.
(Smalltalk globals at: #MKNCanvas) compile: 'arCentered: name y: y on: c | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: (w - img width) / 2 Y: y.
		c setPaint: (self arPaint: name on: c).
		c drawShape: (0@0 corner: img extent) ]' classified: 'arabic'.
