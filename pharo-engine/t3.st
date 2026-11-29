[ | nc ba scenes sc |
Smalltalk compiler evaluate: '/downloads/pharo/v5/scenes.st' asFileReference contents.
scenes := Smalltalk globals at: #MKScenes ifAbsent: [ nil ].
Stdio stdout nextPutAll: 'scenes ', scenes size printString; lf; flush.
sc := scenes first value.
Stdio stdout nextPutAll: 'sec ', sc seconds printString; lf; flush.
nc := (Smalltalk globals at: #MKNCanvas) width: 1920 height: 1080.
nc draw: [:c | sc paint value: c value: nc value: 0.5 ].
ba := ByteArray new: 1920*1080*4.
LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: ba size.
'/downloads/pharo/scene.bgra' asFileReference binaryWriteStreamDo: [:s | s nextPutAll: ba].
Stdio stdout nextPutAll: 'SCENE-OK'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString, ' ', e class name; lf; flush ].
