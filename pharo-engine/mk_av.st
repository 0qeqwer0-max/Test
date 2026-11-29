| L1 L2 P |
FFILibrary subclass: #MKAvFormatLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L1 := Smalltalk globals at: #MKAvFormatLib.
L1 compile: 'unixLibraryName ^ ''libavformat.so.58''' classified: 'lib'.
L1 compile: 'open: ps url: u fmt: f opts: o ^ self ffiCall: #(int avformat_open_input (void* ps, char* u, void* f, void* o))' classified: 'ffi'.
L1 compile: 'findInfo: c opts: o ^ self ffiCall: #(int avformat_find_stream_info (void* c, void* o))' classified: 'ffi'.
L1 compile: 'close: ps ^ self ffiCall: #(void avformat_close_input (void* ps))' classified: 'ffi'.
FFILibrary subclass: #MKAvUtilLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L2 := Smalltalk globals at: #MKAvUtilLib.
L2 compile: 'unixLibraryName ^ ''libavutil.so.56''' classified: 'lib'.
L2 compile: 'logLevel: l ^ self ffiCall: #(void av_log_set_level (int l))' classified: 'ffi'.
Object subclass: #MKProbe instanceVariableNames: 'path ctx ps' classVariableNames: 'DurOff NbOff' package: 'MontageKit-Native'.
P := Smalltalk globals at: #MKProbe.
P compile: 'open: aPath
  | lib r |
  MKAvUtilLib uniqueInstance logLevel: -8.
  path := aPath. lib := MKAvFormatLib uniqueInstance.
  ps := ExternalAddress allocate: 8. ps pointerAtOffset: 0 put: ExternalAddress null.
  r := lib open: ps url: path fmt: ExternalAddress null opts: ExternalAddress null. r < 0 ifTrue: [ ^ self error: ''open failed '', r printString ].
  ctx := ps pointerAtOffset: 0.
  lib findInfo: ctx opts: ExternalAddress null.' classified: 'api'.
P compile: 'rawAt: off ^ ctx signedLongLongAt: off + 1' classified: 'api'.
P compile: 'close ps ifNotNil: [ MKAvFormatLib uniqueInstance close: ps. ps free. ps := nil ]' classified: 'api'.
P compile: 'calibrate: refPath seconds: s
  | target |
  self open: refPath. target := s * 1000000.
  DurOff := (0 to: 1200 by: 8) detect: [:o | (self rawAt: o) = target] ifNone: [ self close. ^ self error: ''duration offset not found'' ].
  self close' classified: 'calib'.
P compile: 'durationSeconds ^ (self rawAt: DurOff) / 1000000.0' classified: 'api'.
P class compile: 'calibrated ^ DurOff notNil' classified: 'api'.
P class compile: 'durOff ^ DurOff' classified: 'api'.
P class compile: 'seconds: aPath | p d | p := self new. p open: aPath. d := p durationSeconds. p close. ^ d' classified: 'api'.
Transcript show: 'LOADED'; cr.
