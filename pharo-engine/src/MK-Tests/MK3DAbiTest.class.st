"
The mkr2 record has one definition since round 29: native/mkr2_layout.json, turned into the C header
native/mkr2_layout.h and the Pharo class MKRasterLayout by scripts/gen_abi.py. These tests hold the
three things that can still go wrong:

  - the definition drifts from the ABI the image and the library agreed on, without anyone saying so:
    the fourteen numbers and the field offsets are pinned here, and so is the signature of the
    definition, so a field that moves fails this suite until someone bumps the version on purpose;
  - the generated Pharo class stops being what the json says: scripts/build_native.sh runs
    `gen_abi.py --check` before it compiles, which fails on that;
  - the library was built from a different header than the image writes: mkr2_abi is compared field
    by field, and MK3DNativeRasterizer refuses the library at load when they differ.

The wire format itself is unchanged by all of this: the fourteen numbers below are the round 27 ones,
and the parity tests plus the round 28 frame digests are what say the bytes are the same bytes.
"
Class {
	#name : 'MK3DAbiTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'pins' }
MK3DAbiTest >> testTheFourteenNumbersAreTheRound27Ones [
	"magic, version, sizeof frame, sizeof part, then the ten offsets: the ABI since round 27. A change
	here is a wire change: it needs the version bumped and this list edited on purpose, not a test that
	was made to pass."
	| abi |
	abi := MKRasterLayout abi2.
	self assert: abi size = 14.
	self assert: (abi at: 1) = 16r4D4B5232 description: 'the magic of the round 25 entry points'.
	self assert: (abi at: 2) = 6 description: 'the version: 3 added the AO pointer, 4 the band, 5 the stride, 6 mkr2_frame_into'.
	self assert: (abi at: 3) = 280 description: 'sizeof Mkr2Frame'.
	self assert: (abi at: 4) = 232 description: 'sizeof Mkr2Part'.
	self assert: (abi at: 5) = 240 description: 'offset of frame.parts'.
	self assert: (abi at: 6) = 248 description: 'offset of frame.out'.
	self assert: (abi at: 7) = 256 description: 'offset of frame.stats'.
	self assert: (abi at: 8) = 56 description: 'offset of part.rotCos'.
	self assert: (abi at: 9) = 160 description: 'offset of part.color'.
	self assert: (abi at: 10) = 184 description: 'offset of part.alpha'.
	self assert: (abi at: 11) = 224 description: 'offset of part.ao'.
	self assert: (abi at: 12) = 268 description: 'offset of frame.ao'.
	self assert: (abi at: 13) = 272 description: 'offset of frame.band'.
	self assert: (abi at: 14) = 276 description: 'offset of frame.stride'
]

{ #category : 'pins' }
MK3DAbiTest >> testTheFieldOffsetsTheImageWritesAtAreUnchanged [
	"the accessors MK3DNativeRasterizer's byte writers use, pinned to the values the hand written
	writers carried before round 29: if one of these moves, the image writes a record the library does
	not read, and the numbers above have to move with it."
	self assert: MKRasterLayout frameSize = 280.
	self assert: MKRasterLayout partSize = 232.
	self assert: MKRasterLayout frameEye = 0.
	self assert: MKRasterLayout frameFocal = 96.
	self assert: MKRasterLayout frameNearZ = 120.
	self assert: MKRasterLayout frameLight = 128.
	self assert: MKRasterLayout frameFill = 152.
	self assert: MKRasterLayout frameShininess = 216.
	self assert: MKRasterLayout frameWidth = 220.
	self assert: MKRasterLayout frameFlags = 232.
	self assert: MKRasterLayout frameNparts = 236.
	self assert: MKRasterLayout frameParts = 240.
	self assert: MKRasterLayout frameOut = 248.
	self assert: MKRasterLayout frameStats = 256.
	self assert: MKRasterLayout frameStudio = 264.
	self assert: MKRasterLayout frameAo = 268.
	self assert: MKRasterLayout frameBand = 272.
	self assert: MKRasterLayout frameStride = 276.
	self assert: MKRasterLayout partVerts = 0.
	self assert: MKRasterLayout partNormals = 8.
	self assert: MKRasterLayout partNverts = 40.
	self assert: MKRasterLayout partSmooth = 48.
	self assert: MKRasterLayout partRotCos = 56.
	self assert: MKRasterLayout partRotSin = 80.
	self assert: MKRasterLayout partPos = 104.
	self assert: MKRasterLayout partColor = 160.
	self assert: MKRasterLayout partAlpha = 184.
	self assert: MKRasterLayout partGrainAmp = 192.
	self assert: MKRasterLayout partRoughness = 216.
	self assert: MKRasterLayout partAo = 224
]

{ #category : 'pins' }
MK3DAbiTest >> testTheDefinitionSignatureIsPinned [
	"the signature is a hash of native/mkr2_layout.json. Editing the json changes it, so the suite
	fails until someone looks at the new layout, bumps the version and updates this literal: that is
	the ABI discipline, in one line that cannot be satisfied by accident."
	self assert: MKRasterLayout signature = '1ba5b3f290a722dc007b5aff259aae81b0f4d0d35feaff1569e5836390525a51'
]

{ #category : 'layout' }
MK3DAbiTest >> testEveryFieldFitsInsideItsStruct [
	| fields |
	fields := MKRasterLayout fields.
	self assert: fields size = 49 description: '28 frame fields and 21 part fields'.
	fields do: [ :f | | offset size limit |
		offset := f at: 2. size := f at: 3.
		limit := ((f at: 1) beginsWith: 'frame') ifTrue: [ MKRasterLayout frameSize ] ifFalse: [ MKRasterLayout partSize ].
		self assert: offset + size <= limit
			description: 'field ', (f at: 1) printString, ' runs past the end of its struct' ].
	self assert: (fields select: [ :f | (f at: 1) beginsWith: 'frame' ]) size = 28.
	self assert: (fields select: [ :f | (f at: 1) beginsWith: 'part' ]) size = 21
]

{ #category : 'layout' }
MK3DAbiTest >> testTheLibraryAnswersTheLayoutTheImageWrites [
	"the third check: the loaded library was built from this header, so its own sizeof and offsetof
	numbers are the definition's. This is what turns a moved field into a load error instead of a
	frame of noise, and it is the only one of the three that reads the compiled code."
	| lib actual |
	MK3DNativeRasterizer new available ifFalse: [ ^ self skip ].
	lib := MKRasterLib uniqueInstance.
	actual := lib abi2.
	self assert: actual size = MKRasterLayout abi2 size.
	self assert: actual equals: MKRasterLayout abi2.
	self assert: lib class abiNames2 size = actual size
]

{ #category : 'layout' }
MK3DAbiTest >> testTheAbiNamesSayWhatEachNumberIs [
	"an ABI mismatch is only useful if it names the field that moved"
	self assert: MKRasterLayout abiNames2 first = 'magic'.
	self assert: MKRasterLayout abiNames2 second = 'version'.
	self assert: (MKRasterLayout abiNames2 at: 5) = 'frame.parts'.
	self assert: (MKRasterLayout abiNames2 at: 11) = 'part.ao'.
	self assert: MKRasterLayout abiNames2 last = 'frame.stride'
]

{ #category : 'layout' }
MK3DAbiTest >> testTheFlagBitsAreTheOnesTheLibraryReads [
	"the frame's flags word: the image sets these two bits in prepareTarget:, the library tests them in
	renderFrame2. One definition, both sides."
	self assert: MKRasterLayout outBgra = 1.
	self assert: MKRasterLayout directFlag = 2.
	self assert: MKRasterLayout maxDim = 8192
]

{ #category : 'tests' }
MK3DAbiTest >> testTheRound24RecordIsGeneratedFromTheSameDefinition [
	"round 30: the legacy eight numbers and the three round 24 structs were the last hand written
	copies of a layout. They are generated now, and the wire format is unchanged: the same magic,
	the same version and the same eight numbers round 24 shipped."
	| abi |
	abi := MKRasterLayout abi1.
	self assert: abi size = 8.
	self assert: abi equals: { 16r4D4B5231. 1. 144. 56. 16. 112. 16. 32 }.
	self assert: MKRasterLib expectedAbi equals: abi.
	self assert: MKRasterLib magic equals: 16r4D4B5231.
	self assert: MKRasterLib version equals: 1.
	self assert: MKRasterLayout cameraSize equals: 144.
	self assert: MKRasterLayout meshSize equals: 56.
	self assert: MKRasterLayout statsSize equals: 16
]

{ #category : 'tests' }
MK3DAbiTest >> testTheLegacyAndTheCurrentRecordShareOneDefinition [
	"one json, one generator: both records come out of native/mkr2_layout.json, so neither can be
	edited by hand without the build refusing it"
	| names |
	names := MKRasterLayout abiNames1.
	self assert: names size = 8.
	self assert: names first equals: 'magic'.
	self assert: names last equals: 'offset mesh.idx'.
	self assert: MKRasterLayout meshIdx equals: 32.
	self assert: MKRasterLayout cameraFocal equals: 112
]
