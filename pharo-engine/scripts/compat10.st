"Pharo 10 shim: Float64Array does not exist before Pharo 11/12.
It is a bits array of 64-bit doubles there, and the engine depends on that: MK3DNativeRasterizer>>addrOfDoubles:
hands the array's address to native/mkraster.cpp, which writes doubles through it (mkrnative.cpp:377).
An Array of boxed Floats answers a pointer to its first element slot instead, so the C code overwrote
object pointers and the VM aborted. This defines the class with the storage Pharo 12 has: a variable
double word subclass, eight raw bytes per element."
(Smalltalk globals includesKey: #Float64Array) ifFalse: [
	ArrayedCollection
		variableDoubleWordSubclass: #Float64Array
		instanceVariableNames: ''
		classVariableNames: ''
		package: 'MK-Compat10'.
	Float64Array class compile: 'new: n
	"a zero-filled array of n doubles, like Pharo 12''s Float64Array"
	^ (self basicNew: n) atAllPut: 0.0' classified: 'instance creation'.
	Float64Array class compile: 'bitsOf: aFloat
	"the binary64 pattern of aFloat as an unsigned 64-bit integer. A Pharo 10 Float is two 32-bit
	words, so the pattern is its high word shifted over its low word."
	^ ((aFloat basicAt: 1) bitShift: 32) + (aFloat basicAt: 2)' classified: 'private'.
	Float64Array compile: 'at: index
	"the element at index, as a Float"
	^ Float fromIEEE64Bit: (self basicAt: index)' classified: 'accessing'.
	Float64Array compile: 'at: index put: aNumber
	"store aNumber as a double. basicAt:put: takes the unsigned pattern, so a negative double keeps
	its sign bit."
	| f bits |
	f := aNumber asFloat.
	bits := self class bitsOf: f.
	self basicAt: index put: bits.
	^ aNumber' classified: 'accessing'.
	Float64Array compile: 'atAllPut: aNumber
	"store aNumber in every element"
	| bits |
	bits := self class bitsOf: aNumber asFloat.
	1 to: self size do: [ :i | self basicAt: i put: bits ].
	^ self' classified: 'accessing' ].
