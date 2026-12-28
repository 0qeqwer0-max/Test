"
FFI binding to libmkraster (native/mkraster.cpp), the C++ rasteriser. The first thing every caller does is checkAbi: mkr_abi answers magic, version, the size of each struct and the offset of the fields that must line up, and this class refuses a library whose numbers differ from what its own byte writers assume. That turns a struct layout mistake into a load error instead of a frame full of garbage. available answers false when the library is not built or not found.
"
Class {
	#name : 'MKRasterLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'abi' }
MKRasterLib class >> magic [
	^ 16r4D4B5231
]

{ #category : 'abi' }
MKRasterLib class >> version [
	^ 1
]

{ #category : 'abi' }
MKRasterLib class >> expectedAbi [
	"what this image writes into its ByteArrays: magic, version, sizeof camera, sizeof mesh,
	sizeof stats, offset of camera focal, offset of camera eye, offset of mesh idx.
	Any change to a C struct that moves one of these must change this list and the writer with it."
	^ { self magic. self version. 144. 56. 16. 112. 16. 32 }
]

{ #category : 'abi' }
MKRasterLib class >> abiNames [
	^ #('magic' 'version' 'sizeof camera' 'sizeof mesh' 'sizeof stats' 'offset camera.focal' 'offset camera.eye' 'offset mesh.idx')
]

{ #category : 'testing' }
MKRasterLib class >> available [
	^ [ self uniqueInstance abiReport at: 'ok' ]
		on: Error
		do: [ :e | false ]
]

{ #category : 'abi' }
MKRasterLib >> abi [
	"the library's own numbers, in the order of expectedAbi"
	| out |
	out := ByteArray new: 32.
	self abiInto: out n: 8.
	^ (1 to: 8) collect: [ :i | out longAt: (i - 1) * 4 + 1 bigEndian: false ]
]

{ #category : 'abi' }
MKRasterLib >> abiInto: out n: n [
	^ self ffiCall: #(uint32 mkr_abi (void* out, int32 n))
]

{ #category : 'abi' }
MKRasterLib >> abiReport [
	"answers a Dictionary with 'ok', 'problems' (a list of strings), 'expected' and 'actual'"
	| actual expected problems |
	expected := self class expectedAbi.
	actual := [ self abi ] on: Error do: [ :e | nil ].
	actual isNil ifTrue: [ ^ self reportOk: false problems: (Array with: 'library did not load: ', self class name) expected: expected actual: nil ].
	problems := OrderedCollection new.
	expected withIndexDo: [ :e :i | | a |
		a := actual at: i.
		e = a ifFalse: [
			problems add: (self class abiNames at: i ifAbsent: [ i printString ]), ': expected ', e printString, ' got ', a printString ] ].
	^ self reportOk: problems isEmpty problems: problems asArray expected: expected actual: actual
]

{ #category : 'abi' }
MKRasterLib >> reportOk: aBoolean problems: aCollection expected: e actual: a [
	| d |
	d := Dictionary new.
	d at: 'ok' put: aBoolean.
	d at: 'problems' put: aCollection.
	d at: 'expected' put: e.
	d at: 'actual' put: a.
	^ d
]

{ #category : 'abi' }
MKRasterLib >> checkAbi [
	"answers self when the loaded library matches this image, raises otherwise"
	| r |
	r := self abiReport.
	(r at: 'ok') ifFalse: [
		Error signal: 'libmkraster ABI mismatch: ', ((r at: 'problems') inject: '' into: [ :a :b | a, b, '; ' ]) ].
	^ self
]

{ #category : 'operations' }
MKRasterLib >> renderCam: cam meshes: meshes n: nMesh out: out stats: stats [
	^ self ffiCall: #(int32 mkr_render (void* cam, void* meshes, int32 nMesh, void* out, void* stats))
]

{ #category : 'operations' }
MKRasterLib >> alloc: bytes [
	^ self ffiCall: #(void* mkr_alloc (size_t bytes))
]

{ #category : 'operations' }
MKRasterLib >> free: p [
	^ self ffiCall: #(void mkr_free (void* p))
]

{ #category : 'accessing' }
MKRasterLib >> unixLibraryName [
	^ MKNativeLibrary resolve: 'libmkraster.so'
]

{ #category : 'accessing' }
MKRasterLib >> macLibraryName [
	^ MKNativeLibrary resolve: 'libmkraster.dylib'
]

{ #category : 'accessing' }
MKRasterLib >> win32LibraryName [
	^ MKNativeLibrary resolve: 'mkraster.dll'
]

{ #category : 'abi' }
MKRasterLib class >> magic2 [
	"the round 25 entry points have their own structs, so they have their own magic"
	^ 16r4D4B5232
]

{ #category : 'abi' }
MKRasterLib class >> version2 [
	"round 26 moved the part record (AO pointer at 224, 232 bytes) and took the frame's pad word
	for the AO flag; round 27 added the band switch at 272 and the row stride at 276: a library built
	before either answers an older number and is refused at load"
	^ 5
]

{ #category : 'abi' }
MKRasterLib class >> expectedAbi2 [
	"what MK3DNativeRasterizer writes: magic, version, sizeof frame, sizeof part, offset of the
	frame's parts/out/stats pointers, offset of the part's rotation, colour, alpha and AO pointer, and
	offset of the frame's AO flag. mkr2_abi answers these twelve numbers so a moved field is a load
	error, not a frame of noise. Round 26 grew the part record by the AO pointer (216 roughness ->
	224 AO, 224 -> 232 bytes) and took the frame's pad word for the AO flag; round 27 added the band
	switch, the thirteenth number, at 272, so the frame record is 280 bytes; round 27 also added the
	row stride at 276, the fourteenth."
	^ { self magic2. self version2. 280. 232. 240. 248. 256. 56. 160. 184. 224. 268. 272. 276 }
]

{ #category : 'abi' }
MKRasterLib class >> abiNames2 [
	^ #('magic' 'version' 'sizeof frame' 'sizeof part' 'offset frame.parts' 'offset frame.out' 'offset frame.stats' 'offset part.rotCos' 'offset part.color' 'offset part.alpha' 'offset part.ao' 'offset frame.ao' 'offset frame.band' 'offset frame.stride')
]

{ #category : 'abi' }
MKRasterLib >> abi2Into: out n: n [
	^ self ffiCall: #(uint32 mkr2_abi (void* out, int32 n))
]

{ #category : 'abi' }
MKRasterLib >> abi2 [
	| out |
	out := ByteArray new: 56.
	self abi2Into: out n: 14.
	^ (1 to: 14) collect: [ :i | out longAt: (i - 1) * 4 + 1 bigEndian: false ]
]

{ #category : 'abi' }
MKRasterLib >> mkr2CheckAbi [
	"answers self when the round 25 structs match this image, raises with the field that moved otherwise"
	| actual expected problems |
	expected := self class expectedAbi2.
	actual := [ self abi2 ] on: Error do: [ :e | nil ].
	actual isNil ifTrue: [ Error signal: 'libmkraster did not answer mkr2_abi' ].
	problems := OrderedCollection new.
	expected withIndexDo: [ :e :i | | a |
		a := actual at: i.
		e = a ifFalse: [
			problems add: (self class abiNames2 at: i ifAbsent: [ i printString ]), ': expected ', e printString, ' got ', a printString ] ].
	problems isEmpty ifFalse: [
		Error signal: 'libmkraster round 25 ABI mismatch: ', (problems inject: '' into: [ :a :b | a, b, '; ' ]) ].
	^ self
]

{ #category : 'operations' }
MKRasterLib >> open: w h: h [
	^ self ffiCall: #(void* mkr2_open (int32 w, int32 h))
]

{ #category : 'operations' }
MKRasterLib >> close: p [
	^ self ffiCall: #(void mkr2_close (void* p))
]

{ #category : 'operations' }
MKRasterLib >> frame: p f: f [
	^ self ffiCall: #(int32 mkr2_frame (void* p, void* f))
]

{ #category : 'operations' }
MKRasterLib >> project: f points: xyz n: n out: out ok: ok [
	^ self ffiCall: #(int32 mkr2_project (void* f, void* xyz, int32 n, void* out, void* ok))
]
