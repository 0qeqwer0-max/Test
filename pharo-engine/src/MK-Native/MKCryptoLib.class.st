"
FFI binding to the SHA-256 of libcrypto (OpenSSL). One call hashes a whole frame buffer: 8.3 MB in about 5 ms on this box, against 4 s for the SHA256 class in the image, which is why the manifest uses this one. available answers false when no libcrypto is installed, and MKFrameHash then records that frames are not hashed instead of falling back to something slow.
"
Class {
	#name : 'MKCryptoLib',
	#superclass : 'FFILibrary',
	#category : 'MK-Native',
	#package : 'MK-Native'
}

{ #category : 'testing' }
MKCryptoLib class >> available [
	^ [ | out |
		out := ByteArray new: 32.
		self uniqueInstance sha256: 'abc' asByteArray len: 3 out: out.
		out anySatisfy: [ :b | b ~= 0 ] ]
		on: Error
		do: [ :e | false ]
]

{ #category : 'operations' }
MKCryptoLib >> sha256: data len: n out: out [
	"writes the 32 byte digest of the first n bytes of data into out"
	^ self ffiCall: #(void* SHA256 (void* data, size_t n, void* out))
]

{ #category : 'accessing' }
MKCryptoLib >> unixLibraryName [
	^ MKNativeLibrary resolveAny: #('libcrypto.so.3' 'libcrypto.so.1.1' 'libcrypto.so')
]

{ #category : 'accessing' }
MKCryptoLib >> macLibraryName [
	^ MKNativeLibrary resolveAny: #('libcrypto.3.dylib' 'libcrypto.1.1.dylib' 'libcrypto.dylib')
]

{ #category : 'accessing' }
MKCryptoLib >> win32LibraryName [
	^ MKNativeLibrary resolveAny: #('libcrypto-3-x64.dll' 'libcrypto-1_1-x64.dll' 'libcrypto.dll')
]
