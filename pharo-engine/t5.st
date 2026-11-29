[ | lot nc ba |
Smalltalk compiler evaluate: '/downloads/pharo/mk_native_defs.st' asFileReference contents.
Smalltalk compiler evaluate: '/downloads/pharo/mk_load.st' asFileReference contents.
(Smalltalk globals at: #MKLoad) value: '/downloads/pharo/mk_lottie.cls'.
lot := (Smalltalk globals at: #MKLottie) fromFile: '/downloads/pharo/mascot/mascot.json'.
nc := (Smalltalk globals at: #MKNCanvas) width: 1920 height: 1080.
#(0 40 100 150 200) do: [:fr |
nc draw: [:c | nc bg: (Color r: 0.9 g: 0.9 b: 0.92) on: c. lot drawOn: c frame: fr base: #(1 0 0 1 0 0) ].
ba := ByteArray new: 1920*1080*4.
LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: ba size.
('/downloads/pharo/mascot/f', fr printString, '.bgra') asFileReference binaryWriteStreamDo: [:s | s nextPutAll: ba]].
Stdio stdout nextPutAll: 'LOTTIE-OK'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString, ' ', e class name, ' ', e signalerContext printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
