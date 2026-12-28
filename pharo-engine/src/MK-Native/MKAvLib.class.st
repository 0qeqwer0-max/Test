"
FFI binding to libmkav (project C library for encode, mux, decode, rms).
"
Class {
	#name : 'MKAvLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKAvLib >> encClose: e [ ^ self ffiCall: #(int mkav_enc_close (void* e))
]

{ #category : 'operations' }
MKAvLib >> encFrame: e data: d stride: s [ ^ self ffiCall: #(int mkav_enc_frame (void* e, void* d, int s))
]

{ #category : 'operations' }
MKAvLib >> encOpen: path w: w h: h fps: f crf: c preset: p [ ^ self ffiCall: #(void* mkav_enc_open (char* path, int w, int h, int f, int c, char* p))
]

{ #category : 'operations' }
MKAvLib >> muxVideo: v audio: a out: o bitrate: b [ ^ self ffiCall: #(int mkav_mux (char* v, char* a, char* o, int b))
]

{ #category : 'operations' }
MKAvLib >> rmsPath: p hop: h out: o max: m [ ^ self ffiCall: #(int mkav_rms (char* p, int h, void* o, int m))
]

{ #category : 'accessing' }
MKAvLib >> unixLibraryName [
	"MK_NATIVE_DIR, the image directory, <engine>/native, then the legacy /downloads/pharo"
	^ MKNativeLibrary resolve: 'libmkav.so'
]

{ #category : 'accessing' }
MKAvLib >> macLibraryName [
	^ MKNativeLibrary resolve: 'libmkav.dylib'
]

{ #category : 'accessing' }
MKAvLib >> win32LibraryName [
	^ MKNativeLibrary resolve: 'mkav.dll'
]

{ #category : 'accessing' }
MKAvLib >> vidClose: v [ ^ self ffiCall: #(void mkav_vid_close (void* v))
]

{ #category : 'operations' }
MKAvLib >> vidNext: v step: s w: w h: h out: o t: t [ ^ self ffiCall: #(int mkav_vid_next (void* v, double s, int w, int h, void* o, void* t))
]

{ #category : 'accessing' }
MKAvLib >> vidOpen: p [ ^ self ffiCall: #(void* mkav_vid_open (char* p))
]

{ #category : 'operations' }
MKAvLib >> vidSetNext: v t: t [ ^ self ffiCall: #(void mkav_vid_setnext (void* v, double t))
]
