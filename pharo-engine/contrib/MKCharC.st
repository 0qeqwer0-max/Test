"MKCharC.st -- thin Pharo uFFI binding for libmkchar (ABI version 1).
 FFI declarations only: all character maths lives in the C library.
 STATUS: written against the C header, NOT executed in Pharo by the author (no Pharo VM in the build environment). Needs a first run in the Pharo image.
 File in with:  CodeImporter evaluateFileNamed: 'MKCharC.st'.   Then:  MKCharLibrary modulePath: '/full/path/libmkchar.so'.
 Arrays are Float32Array (little-endian float32). Structs are plain ByteArrays; offsets below match include/mkchar.h (all fields 4 bytes, no padding).
   MKJointDesc 68 bytes: name[32] parent tx ty rot sx sy op ax ay     MKCue 68 bytes: type joint channel t0 dur p[12]
   MKShapeDesc 228 bytes: joint kind cx cy w h r g[6] fill[4] stroke[4] stroke_w stroke_first z npts pts[32]"!

FFILibrary subclass: #MKCharLibrary
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'MKChar-FFI'!

MKCharLibrary class instanceVariableNames: 'modulePath'!

!MKCharLibrary class methodsFor: 'configuration'!
modulePath
	^ modulePath ifNil: [ 'libmkchar.so' ]!
modulePath: aString
	modulePath := aString! !

!MKCharLibrary methodsFor: 'accessing'!
unixLibraryName
	^ self class modulePath!
macLibraryName
	^ self class modulePath!
win32LibraryName
	^ self class modulePath! !

Object subclass: #MKCharC
	instanceVariableNames: 'handle jointCount'
	classVariableNames: ''
	package: 'MKChar-FFI'!

!MKCharC class methodsFor: 'instance creation'!
new
	^ self basicNew initializeHandle!
fromLottieFile: aPathString
	| c |
	c := self new.
	c loadLottieFile: aPathString.
	^ c!
abiVersion
	^ self ffiCall: #(int mk_abi_version ()) library: MKCharLibrary! !

!MKCharC methodsFor: 'ffi - lifecycle'!
primNew
	^ self ffiCall: #(void* mk_char_new ()) library: MKCharLibrary!
primFree: aHandle
	^ self ffiCall: #(void mk_char_free (void* aHandle)) library: MKCharLibrary!
primLoadLottieFile: aPath
	^ self ffiCall: #(int mk_char_load_lottie_file (void* handle, String aPath)) library: MKCharLibrary!
primLastError
	^ self ffiCall: #(String mk_last_error ()) library: MKCharLibrary!
primJointCount
	^ self ffiCall: #(int mk_char_joint_count (void* handle)) library: MKCharLibrary!
primShapeCount
	^ self ffiCall: #(int mk_char_shape_count (void* handle)) library: MKCharLibrary!
primPoseSize
	^ self ffiCall: #(int mk_char_pose_size (void* handle)) library: MKCharLibrary!
primJointFind: aName
	^ self ffiCall: #(int mk_char_joint_find (void* handle, String aName)) library: MKCharLibrary!
primGetRole: aRole
	^ self ffiCall: #(int mk_char_get_role (void* handle, int aRole)) library: MKCharLibrary!
primSetRole: aRole joint: aJoint
	^ self ffiCall: #(int mk_char_set_role (void* handle, int aRole, int aJoint)) library: MKCharLibrary!
primAddJoint: aByteArray
	^ self ffiCall: #(int mk_char_add_joint (void* handle, void* aByteArray)) library: MKCharLibrary!
primAddShape: aByteArray
	^ self ffiCall: #(int mk_char_add_shape (void* handle, void* aByteArray)) library: MKCharLibrary!
primFinalize
	^ self ffiCall: #(int mk_char_finalize (void* handle)) library: MKCharLibrary!
primGetShape: anIndex into: aByteArray
	^ self ffiCall: #(int mk_char_get_shape (void* handle, int anIndex, void* aByteArray)) library: MKCharLibrary!
primPoseRest: aFloat32Array
	^ self ffiCall: #(int mk_char_pose_rest (void* handle, void* aFloat32Array)) library: MKCharLibrary!
primPoseKeys: aFrame into: aFloat32Array
	^ self ffiCall: #(int mk_char_pose_keys (void* handle, float aFrame, void* aFloat32Array)) library: MKCharLibrary!
primFk: aPose root: aRoot mats: aMats alpha: anAlpha
	^ self ffiCall: #(int mk_char_fk (void* handle, void* aPose, void* aRoot, void* aMats, void* anAlpha)) library: MKCharLibrary! !

!MKCharC methodsFor: 'ffi - timeline'!
primTimelineNew
	^ self ffiCall: #(void* mk_timeline_new ()) library: MKCharLibrary!
primTimelineFree: aTl
	^ self ffiCall: #(void mk_timeline_free (void* aTl)) library: MKCharLibrary!
primTimeline: aTl add: aCue
	^ self ffiCall: #(int mk_timeline_add (void* aTl, void* aCue)) library: MKCharLibrary!
primCueInit: aCue type: aType t0: t0 dur: dur
	^ self ffiCall: #(void mk_cue_init (void* aCue, int aType, float t0, float dur)) library: MKCharLibrary!
primTimeline: aTl eval: t root: aRoot mats: aMats alpha: anAlpha
	^ self ffiCall: #(int mk_timeline_eval (void* aTl, void* handle, float t, void* aRoot, void* aMats, void* anAlpha)) library: MKCharLibrary!
primTimeline: aTl evalPose: t into: aPose
	^ self ffiCall: #(int mk_timeline_eval_pose (void* aTl, void* handle, float t, void* aPose)) library: MKCharLibrary!
primTimeline: aTl evalRange: t0 dt: dt n: n root: aRoot mats: aMats alpha: anAlpha
	^ self ffiCall: #(int mk_timeline_eval_range (void* aTl, void* handle, float t0, float dt, int n, void* aRoot, void* aMats, void* anAlpha)) library: MKCharLibrary!
primTimelineDuration: aTl
	^ self ffiCall: #(float mk_timeline_duration (void* aTl)) library: MKCharLibrary! !

!MKCharC methodsFor: 'ffi - easing'!
ease: kind at: t
	^ self ffiCall: #(float mk_ease (int kind, float t)) library: MKCharLibrary!
spring: t from: x0 velocity: v0 to: target freq: f zeta: z
	^ self ffiCall: #(float mk_spring (float t, float x0, float v0, float target, float f, float z)) library: MKCharLibrary! !

!MKCharC methodsFor: 'initialization'!
initializeHandle
	handle := self primNew.
	handle isNull ifTrue: [ self error: 'mk_char_new failed' ].
	jointCount := 0!
loadLottieFile: aPath
	| n |
	n := self primLoadLottieFile: aPath.
	n < 0 ifTrue: [ self error: 'mkchar: ', self primLastError ].
	jointCount := n.
	^ n!
free
	handle ifNotNil: [ self primFree: handle. handle := nil ]! !

!MKCharC methodsFor: 'accessing'!
handle
	^ handle!
jointCount
	^ self primJointCount!
shapeCount
	^ self primShapeCount!
poseSize
	^ self primPoseSize!
role: aRoleIndex
	^ self primGetRole: aRoleIndex!
restPose
	| p | p := Float32Array new: self poseSize. self primPoseRest: p. ^ p!
poseAtFrame: aFloat
	| p | p := Float32Array new: self poseSize. self primPoseKeys: aFloat into: p. ^ p!
"6 floats per joint: a b c d e f  (x' = a x + c y + e,  y' = b x + d y + f)  -- cairo / Athens order"
matricesFor: aPose
	| m | m := Float32Array new: self jointCount * 6. self primFk: aPose root: nil mats: m alpha: nil. ^ m!
matricesFor: aPose root: aSixFloat32Array alpha: anAlphaFloat32Array
	| m | m := Float32Array new: self jointCount * 6.
	self primFk: aPose root: aSixFloat32Array mats: m alpha: anAlphaFloat32Array. ^ m!
"Shapes come back bottom-first (draw order). Answers a Dictionary; fill/stroke are 4-element Arrays (r g b a, 0..1)."
shapeAt: anIndex0Based
	| b |
	b := ByteArray new: 228.
	(self primGetShape: anIndex0Based into: b) < 0 ifTrue: [ self error: 'mkchar: ', self primLastError ].
	^ Dictionary new
		at: #joint put: (b longAt: 1 bigEndian: false);
		at: #kind put: (b longAt: 5 bigEndian: false);
		at: #geometry put: ((0 to: 4) collect: [ :i | b floatAt: 9 + (i * 4) bigEndian: false ]);
		at: #groupAffine put: ((0 to: 5) collect: [ :i | b floatAt: 29 + (i * 4) bigEndian: false ]);
		at: #fill put: ((0 to: 3) collect: [ :i | b floatAt: 53 + (i * 4) bigEndian: false ]);
		at: #stroke put: ((0 to: 3) collect: [ :i | b floatAt: 69 + (i * 4) bigEndian: false ]);
		at: #strokeWidth put: (b floatAt: 85 bigEndian: false);
		at: #strokeFirst put: ((b longAt: 89 bigEndian: false) = 1);
		yourself! !

"Kind: 0 rect (cx cy w h r), 1 ellipse (cx cy w h), 2 polygon (not decoded here). Roles and cue types are the integer enums in mkchar.h."
Object subclass: #MKCharTimelineC
	instanceVariableNames: 'owner tl'
	classVariableNames: ''
	package: 'MKChar-FFI'!

!MKCharTimelineC class methodsFor: 'instance creation'!
for: anMKCharC
	^ self basicNew setOwner: anMKCharC! !

!MKCharTimelineC methodsFor: 'initialization'!
setOwner: anMKCharC
	owner := anMKCharC. tl := owner primTimelineNew!
free
	tl ifNotNil: [ owner primTimelineFree: tl. tl := nil ]! !

!MKCharTimelineC methodsFor: 'cues'!
"Generic: type 1 walk 2 idle 3 blink 4 autoblink 5 point 6 joint-spring. params = Dictionary of index -> value (p0..p11)."
addCue: aType at: t0 duration: dur params: aDict joint: aJoint channel: aChannel
	| cue |
	cue := ByteArray new: 68.
	owner primCueInit: cue type: aType t0: t0 dur: dur.
	aJoint ifNotNil: [ cue longAt: 5 put: aJoint bigEndian: false ].
	aChannel ifNotNil: [ cue longAt: 9 put: aChannel bigEndian: false ].
	aDict keysAndValuesDo: [ :i :v | cue floatAt: 21 + (i * 4) put: v ].
	^ owner primTimeline: tl add: cue!
addWalkAt: t0 x0: x0 runSeconds: run speed: v
	^ self addCue: 1 at: t0 duration: run params: (Dictionary new at: 0 put: x0; at: 1 put: v; yourself) joint: nil channel: nil!
addIdleAt: t0
	^ self addCue: 2 at: t0 duration: -1 params: Dictionary new joint: nil channel: nil!
addAutoBlinkAt: t0 seed: s
	^ self addCue: 4 at: t0 duration: -1 params: (Dictionary new at: 0 put: s asFloat; yourself) joint: nil channel: nil!
addPointAt: t0
	^ self addCue: 5 at: t0 duration: 0 params: Dictionary new joint: nil channel: nil!
addSpringAt: t0 joint: j channel: c target: v freq: f zeta: z
	^ self addCue: 6 at: t0 duration: -1 params: (Dictionary new at: 0 put: v; at: 1 put: f; at: 2 put: z; yourself) joint: j channel: c! !

!MKCharTimelineC methodsFor: 'evaluation'!
poseAt: t
	| p | p := Float32Array new: owner poseSize. owner primTimeline: tl evalPose: t into: p. ^ p!
matricesAt: t
	| m | m := Float32Array new: owner jointCount * 6. owner primTimeline: tl eval: t root: nil mats: m alpha: nil. ^ m!
"Many frames at once: answers Float32Array n * jointCount * 6 (one FFI call)."
matricesFrom: t0 step: dt count: n
	| m | m := Float32Array new: n * owner jointCount * 6.
	owner primTimeline: tl evalRange: t0 dt: dt n: n root: nil mats: m alpha: nil. ^ m!
duration
	^ owner primTimelineDuration: tl! !
