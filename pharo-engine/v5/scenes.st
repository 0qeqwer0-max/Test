| L1 L2 L3 P d scenes |
FFILibrary subclass: #MKCairoLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L1 := Smalltalk globals at: #MKCairoLib.
FFILibrary subclass: #MKPangoLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L2 := Smalltalk globals at: #MKPangoLib.
FFILibrary subclass: #MKPangoCairoLib instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
L3 := Smalltalk globals at: #MKPangoCairoLib.
L1 compile: 'unixLibraryName ^ ''libcairo.so.2''' classified: 'lib'.
L2 compile: 'unixLibraryName ^ ''libpango-1.0.so.0''' classified: 'lib'.
L3 compile: 'unixLibraryName ^ ''libpangocairo-1.0.so.0''' classified: 'lib'.
L1 compile: 'surfaceFmt: f w: w h: h ^ self ffiCall: #(void* cairo_image_surface_create (int f, int w, int h))' classified: 'ffi'.
L1 compile: 'ctx: s ^ self ffiCall: #(void* cairo_create (void* s))' classified: 'ffi'.
L1 compile: 'rgbaCtx: c r: r g: g b: b a: a ^ self ffiCall: #(void cairo_set_source_rgba (void* c, double r, double g, double b, double a))' classified: 'ffi'.
L1 compile: 'moveCtx: c x: x y: y ^ self ffiCall: #(void cairo_move_to (void* c, double x, double y))' classified: 'ffi'.
L1 compile: 'flush: s ^ self ffiCall: #(void cairo_surface_flush (void* s))' classified: 'ffi'.
L1 compile: 'dataOf: s ^ self ffiCall: #(void* cairo_image_surface_get_data (void* s))' classified: 'ffi'.
L1 compile: 'strideOf: s ^ self ffiCall: #(int cairo_image_surface_get_stride (void* s))' classified: 'ffi'.
L1 compile: 'destroyCtx: c ^ self ffiCall: #(void cairo_destroy (void* c))' classified: 'ffi'.
L1 compile: 'destroySurf: c ^ self ffiCall: #(void cairo_surface_destroy (void* c))' classified: 'ffi'.
L3 compile: 'newLayout: c ^ self ffiCall: #(void* pango_cairo_create_layout (void* c))' classified: 'ffi'.
L3 compile: 'show: l ctx: c ^ self ffiCall: #(void pango_cairo_show_layout (void* c, void* l))' classified: 'ffi'.
L2 compile: 'fontDesc: s ^ self ffiCall: #(void* pango_font_description_from_string (char* s))' classified: 'ffi'.
L2 compile: 'setFont: l desc: d ^ self ffiCall: #(void pango_layout_set_font_description (void* l, void* d))' classified: 'ffi'.
L2 compile: 'setText: l text: t len: n ^ self ffiCall: #(void pango_layout_set_text (void* l, void* t, int n))' classified: 'ffi'.
L2 compile: 'setWidth: l w: w ^ self ffiCall: #(void pango_layout_set_width (void* l, int w))' classified: 'ffi'.
L2 compile: 'setAlign: l a: a ^ self ffiCall: #(void pango_layout_set_alignment (void* l, int a))' classified: 'ffi'.
L2 compile: 'setSpacing: l s: s ^ self ffiCall: #(void pango_layout_set_spacing (void* l, int s))' classified: 'ffi'.
L2 compile: 'sizeOf: l w: b1 h: b2 ^ self ffiCall: #(void pango_layout_get_pixel_size (void* l, void* b1, void* b2))' classified: 'ffi'.
Object subclass: #MKPango instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
P := Smalltalk globals at: #MKPango.
P class compile: 'layoutOn: cr str: str font: fontStr width: mw | lay desc |
	lay := MKPangoCairoLib uniqueInstance newLayout: cr.
	desc := MKPangoLib uniqueInstance fontDesc: fontStr.
	MKPangoLib uniqueInstance setFont: lay desc: desc.
	MKPangoLib uniqueInstance setText: lay text: (str utf8Encoded, #(0) asByteArray) len: -1.
	MKPangoLib uniqueInstance setWidth: lay w: mw * 1024.
	MKPangoLib uniqueInstance setAlign: lay a: 0.
	MKPangoLib uniqueInstance setSpacing: lay s: 0.
	^ lay' classified: 'build'.
P class compile: 'form: str font: fontStr rgb: rgb width: mw | cs surf cr lay b1 b2 w h s2 c2 l2 data stride bytes bm |
	cs := MKCairoLib uniqueInstance.
	surf := cs surfaceFmt: 0 w: 8 h: 8. cr := cs ctx: surf.
	lay := self layoutOn: cr str: str font: fontStr width: mw.
	b1 := ByteArray new: 4. b2 := ByteArray new: 4.
	MKPangoLib uniqueInstance sizeOf: lay w: b1 h: b2.
	w := (b1 signedLongAt: 1) + 20. h := (b2 signedLongAt: 1) + 10.
	cs destroyCtx: cr. cs destroySurf: surf.
	s2 := cs surfaceFmt: 0 w: w h: h. c2 := cs ctx: s2.
	l2 := self layoutOn: c2 str: str font: fontStr width: w - 20. cs moveCtx: c2 x: 10.0 y: 5.0.
	cs rgbaCtx: c2 r: (rgb at: 1) g: (rgb at: 2) b: (rgb at: 3) a: 1.0.
	"move to origin offset 4,4 is skipped; padding added to size"
	MKPangoCairoLib uniqueInstance show: l2 ctx: c2.
	cs flush: s2.
	data := cs dataOf: s2. stride := cs strideOf: s2.
	bytes := ByteArray new: stride * h.
	LibC memCopy: data to: bytes size: stride * h.
	1 to: bytes size by: 4 do: [:i | | t | t := bytes at: i. bytes at: i put: (bytes at: i + 3). bytes at: i + 3 put: t. t := bytes at: i + 1. bytes at: i + 1 put: (bytes at: i + 2). bytes at: i + 2 put: t ].
	bm := Bitmap new: (stride * h) // 4.
	bm copyFromByteArray: bytes.
	cs destroyCtx: c2. cs destroySurf: s2.
	^ Form extent: (stride // 4)@h depth: 32 bits: bm' classified: 'render'.

Smalltalk compiler evaluate: ('/downloads/pharo/mk_native_defs.st' asFileReference contents).
Smalltalk compiler evaluate: ('/downloads/pharo/mk_native_plus.st' asFileReference contents).
Smalltalk compiler evaluate: ('/downloads/pharo/mk_native_ar.st' asFileReference contents).
Smalltalk compiler evaluate: ('/downloads/pharo/mk_native_ar2.st' asFileReference contents).
Smalltalk compiler evaluate: ('/downloads/pharo/mk_load.st' asFileReference contents).
(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_script.cls'.
(Smalltalk globals at: #MKBuilder) build: '/downloads/pharo/v5/script.txt' words: '/downloads/pharo/v5/words.txt' total: 324.487.
