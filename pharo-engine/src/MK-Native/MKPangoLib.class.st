"
FFI binding to libpango.
"
Class {
	#name : 'MKPangoLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKPangoLib >> fontDesc: s [ ^ self ffiCall: #(void* pango_font_description_from_string (char* s))
]

{ #category : 'initialization' }
MKPangoLib >> setAlign: l a: a [ ^ self ffiCall: #(void pango_layout_set_alignment (void* l, int a))
]

{ #category : 'initialization' }
MKPangoLib >> setFont: l desc: d [ ^ self ffiCall: #(void pango_layout_set_font_description (void* l, void* d))
]

{ #category : 'initialization' }
MKPangoLib >> setSpacing: l s: s [ ^ self ffiCall: #(void pango_layout_set_spacing (void* l, int s))
]

{ #category : 'initialization' }
MKPangoLib >> setText: l text: t len: n [ ^ self ffiCall: #(void pango_layout_set_text (void* l, void* t, int n))
]

{ #category : 'initialization' }
MKPangoLib >> setWidth: l w: w [ ^ self ffiCall: #(void pango_layout_set_width (void* l, int w))
]

{ #category : 'operations' }
MKPangoLib >> sizeOf: l w: b1 h: b2 [ ^ self ffiCall: #(void pango_layout_get_pixel_size (void* l, void* b1, void* b2))
]

{ #category : 'accessing' }
MKPangoLib >> unixLibraryName [ ^ 'libpango-1.0.so.0'
]
