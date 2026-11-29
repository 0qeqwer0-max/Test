"
FFI binding to libavutil.
"
Class {
	#name : 'MKAvUtilLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKAvUtilLib >> logLevel: l [ ^ self ffiCall: #(void av_log_set_level (int l))
]

{ #category : 'accessing' }
MKAvUtilLib >> unixLibraryName [ ^ 'libavutil.so.56'
]
