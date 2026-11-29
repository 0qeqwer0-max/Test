"
FFI binding to libpangocairo.
"
Class {
	#name : 'MKPangoCairoLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKPangoCairoLib >> newLayout: c [ ^ self ffiCall: #(void* pango_cairo_create_layout (void* c))
]

{ #category : 'operations' }
MKPangoCairoLib >> show: l ctx: c [ ^ self ffiCall: #(void pango_cairo_show_layout (void* c, void* l))
]

{ #category : 'accessing' }
MKPangoCairoLib >> unixLibraryName [ ^ 'libpangocairo-1.0.so.0'
]
