"
FFI binding to libcairo.
"
Class {
	#name : 'MKCairoLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'accessing' }
MKCairoLib >> ctx: s [ ^ self ffiCall: #(void* cairo_create (void* s))
]

{ #category : 'accessing' }
MKCairoLib >> dataOf: s [ ^ self ffiCall: #(void* cairo_image_surface_get_data (void* s))
]

{ #category : 'accessing' }
MKCairoLib >> destroyCtx: c [ ^ self ffiCall: #(void cairo_destroy (void* c))
]

{ #category : 'accessing' }
MKCairoLib >> destroySurf: c [ ^ self ffiCall: #(void cairo_surface_destroy (void* c))
]

{ #category : 'accessing' }
MKCairoLib >> flush: s [ ^ self ffiCall: #(void cairo_surface_flush (void* s))
]

{ #category : 'operations' }
MKCairoLib >> moveCtx: c x: x y: y [ ^ self ffiCall: #(void cairo_move_to (void* c, double x, double y))
]

{ #category : 'operations' }
MKCairoLib >> rgbaCtx: c r: r g: g b: b a: a [ ^ self ffiCall: #(void cairo_set_source_rgba (void* c, double r, double g, double b, double a))
]

{ #category : 'accessing' }
MKCairoLib >> strideOf: s [ ^ self ffiCall: #(int cairo_image_surface_get_stride (void* s))
]

{ #category : 'operations' }
MKCairoLib >> surfaceFmt: f w: w h: h [ ^ self ffiCall: #(void* cairo_image_surface_create (int f, int w, int h))
]

{ #category : 'accessing' }
MKCairoLib >> unixLibraryName [ ^ 'libcairo.so.2'
]
