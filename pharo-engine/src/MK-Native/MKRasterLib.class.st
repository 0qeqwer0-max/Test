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
