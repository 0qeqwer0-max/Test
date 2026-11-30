"Pixel comparison at preview dimensions. Every preview frame, not just selected stills."
[ | spec nca ncb a b checked reused memo frames |
 spec := MKVideoSpec readFrom: (OSEnvironment current at: 'MK_SPEC').
 checked := 0. reused := 0.
 spec scenes do: [:d | | sc |
  sc := (spec templateFor: d) build. memo := MKSpecFrameMemo new scene: sc.
  nca := MKNCanvas width: 640 height: 360. ncb := MKNCanvas width: 640 height: 360.
  a := ByteArray new: 640*360*4. b := ByteArray new: 640*360*4.
  frames := (sc seconds * 6) rounded.
  1 to: frames do: [:f |
   MKSpecRenderJob new draw: sc on: nca fraction: f / frames width: 640 height: 360.
   LibC uniqueInstance memCopy: nca surface getDataPtr to: a size: a size.
   (memo unchangedAt: f / frames * sc seconds) ifTrue: [ reused := reused + 1 ] ifFalse: [
    MKSpecRenderJob new draw: sc on: ncb fraction: f / frames width: 640 height: 360.
    LibC uniqueInstance memCopy: ncb surface getDataPtr to: b size: b size ].
   a = b ifFalse: [ self error: 'PIXEL-DIFFERENCE at frame ', checked printString ].
   checked := checked + 1 ] ].
 Stdio stdout nextPutAll: 'PIXEL-MEMO-OK ', checked printString, ' frames, ', reused printString, ' reused, exact BGRA bytes'; lf; flush
] on: Error do: [:e | Stdio stdout nextPutAll: 'VERIFY-ERROR ', e messageText; lf; flush ].
Smalltalk snapshot: false andQuit: true.
