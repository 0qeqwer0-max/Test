"Renders the headphone through the engine at the clip's camera, at the quality the engine allows, and
 writes raw BGRA frames. Run it in the same image as headphone_model.st:
  PHARO_DIR=/path/to/pharo scripts/fresh.sh scripts/load_repo.st \
      examples/headphone/headphone_model.st examples/headphone/headphone_render.st
 Env:
   HP_RAW    output raw BGRA path (required)
   HP_PATH   native | pure | auto (default auto: native at samples 1, pure above that, because the
             native path refuses samples other than 1)
   HP_AA     supersamples per axis (default 1; 2 draws at twice the size and filters down)
   HP_W      frame width (default 1920)   HP_H  frame height (default 1080)
   HP_YAW    camera yaw in radians (default -0.75, the clip's)
   HP_DIST   camera distance (default 534.25, the clip's)
   HP_BAND   pixel | vertex (default pixel, the clip's)
   HP_AO     1 | 0 (default 1)
   HP_FIRST  first frame, 1-based (default 1)  HP_COUNT  frames this run (default 1)
   HP_TOTAL  frames in the sequence (default HP_COUNT)  HP_YAW1  last yaw (default HP_YAW)
   HP_LABEL  1 to print the settings in the corner (default 0)"
| m nc w h aa path band ao frames first count yaw0 yaw1 dist rend rast ba stream ms wall refused k yaw i |
w := (OSEnvironment current at: 'HP_W' ifAbsent: [ '1920' ]) asInteger.
h := (OSEnvironment current at: 'HP_H' ifAbsent: [ '1080' ]) asInteger.
aa := (OSEnvironment current at: 'HP_AA' ifAbsent: [ '1' ]) asInteger.
path := (OSEnvironment current at: 'HP_PATH' ifAbsent: [ 'auto' ]) asSymbol.
band := (OSEnvironment current at: 'HP_BAND' ifAbsent: [ 'pixel' ]) asSymbol.
ao := (OSEnvironment current at: 'HP_AO' ifAbsent: [ '1' ]) = '1'.
yaw0 := (OSEnvironment current at: 'HP_YAW' ifAbsent: [ '-0.75' ]) asNumber.
yaw1 := (OSEnvironment current at: 'HP_YAW1' ifAbsent: [ yaw0 printString ]) asNumber.
dist := (OSEnvironment current at: 'HP_DIST' ifAbsent: [ '534.25' ]) asNumber.
frames := (OSEnvironment current at: 'HP_TOTAL' ifAbsent: [ '1' ]) asInteger.
first := (OSEnvironment current at: 'HP_FIRST' ifAbsent: [ '1' ]) asInteger.
count := (OSEnvironment current at: 'HP_COUNT' ifAbsent: [ '1' ]) asInteger.
m := MKHP build.
Stdio stdout nextPutAll: 'PARTS ', m parts size printString,
	' VERTS ', (m parts inject: 0 into: [ :a :p | a + p mesh vertices size ]) printString,
	' TRIS ', (m parts inject: 0 into: [ :a :p | a + p mesh triangleCount ]) printString; lf; flush.
path = #auto ifTrue: [ path := aa = 1 ifTrue: [ #native ] ifFalse: [ #pure ] ].
rend := MK3DRenderer camera: (MKHP cameraAt: yaw0 distance: dist) width: w height: h.
rend shading: #studio. rend band: band. rend ao: ao.
path = #native
	ifTrue: [ rast := MK3DNativeRasterizer renderer: rend width: w height: h samples: aa ]
	ifFalse: [ rast := MK3DRasterizer renderer: rend width: w height: h samples: aa ].
refused := nil.
path = #native ifTrue: [ rast canRender: m parts ifNotNil: [ :why | refused := why ] ].
refused ifNotNil: [ Stdio stdout nextPutAll: 'REFUSED ', refused; lf. Smalltalk snapshot: false andQuit: true ].
nc := MKNCanvas width: w height: h.
ba := ByteArray new: w * h * 4.
stream := (File named: (OSEnvironment current at: 'HP_RAW')) writeStream binary.
ms := 0. wall := Time millisecondClockValue.
[ first to: ((first + count - 1) min: frames) do: [ :k |
	i := k - first + 1.
	yaw := frames = 1 ifTrue: [ yaw0 ] ifFalse: [ yaw0 + ((yaw1 - yaw0) * ((k - 1) / (frames - 1))) ].
	rend camera: (MKHP cameraAt: yaw distance: dist).
	MKHP paintBackground: nc width: w height: h.
	ms := ms + (Time millisecondsToRun: [ nc draw: [ :c | rast render: m parts explode: 0 on: c ] ]).
	(OSEnvironment current at: 'HP_LABEL' ifAbsent: [ '0' ]) = '1' ifTrue: [
		MKHP label: 'aa ', aa printString, ' ', path asString, ' ', band asString
			at: 34 on: nc ].
	LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: ba size.
	stream nextPutAll: ba ] ] ensure: [ stream close ].
Stdio stdout nextPutAll: 'FRAMES ', first printString, '..', ((first + count - 1) min: frames) printString,
	' ', w printString, 'x', h printString, ' path ', path asString, ' aa ', aa printString,
	' band ', band asString, ' ao ', ao printString, ' dist ', dist printString,
	' yaw ', yaw0 printString, '..', yaw1 printString,
	' ms_per_frame_avg ', (ms / count) rounded printString,
	' wall_s ', ((Time millisecondClockValue - wall) / 1000) rounded printString; lf; flush.
Smalltalk snapshot: false andQuit: true.
