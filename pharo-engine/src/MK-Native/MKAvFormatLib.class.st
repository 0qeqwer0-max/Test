"
FFI binding to libavformat.
"
Class {
	#name : 'MKAvFormatLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKAvFormatLib >> close: ps [ ^ self ffiCall: #(void avformat_close_input (void* ps))
]

{ #category : 'operations' }
MKAvFormatLib >> findInfo: c opts: o [ ^ self ffiCall: #(int avformat_find_stream_info (void* c, void* o))
]

{ #category : 'operations' }
MKAvFormatLib >> open: ps url: u fmt: f opts: o [ ^ self ffiCall: #(int avformat_open_input (void* ps, char* u, void* f, void* o))
]

{ #category : 'accessing' }
MKAvFormatLib >> unixLibraryName [ ^ 'libavformat.so.58'
]
