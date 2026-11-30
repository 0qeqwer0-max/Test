"Renders a video from a spec file (format mk-video-spec v1), any scene kinds, model or not.
Env:  MK_SPEC (required, path of the spec json)   MK_OUT (optional, output video)   MK_SPEC_ONLY=1 (build every scene and print the list, no render)
Run from the repo root:  MK_SPEC=examples/tsql/tsql_review_spec.json scripts/fresh.sh scripts/load_repo.st scripts/spec_video.st"
[ | env spec out |
env := OSEnvironment current.
spec := MKVideoSpec readFrom: (env at: 'MK_SPEC' ifAbsent: [ self error: 'set MK_SPEC to a spec file' ]) asFileReference fullName.
(env at: 'MK_OUT' ifAbsent: [ nil ]) ifNotNil: [:o | spec outputPath: o ].
Stdio stdout nextPutAll: spec describe; nextPut: Character lf; flush.
(env at: 'MK_SPEC_ONLY' ifAbsent: [ '0' ]) = '1'
	ifTrue: [ spec timelines. Stdio stdout nextPutAll: 'SPEC-ONLY built ', spec scenes size printString, ' scenes'; nextPut: Character lf; flush ]
	ifFalse: [ spec render. Stdio stdout nextPutAll: 'DONE ', (spec resolvePath: spec outputPath); nextPut: Character lf; flush ] ] on: Error do: [:e |
	Stdio stdout nextPutAll: 'ERR ', e messageText asString; nextPut: Character lf; nextPutAll: ((e signalerContext shortStack) first: ((e signalerContext shortStack) size min: 1200)); nextPut: Character lf; flush ].
Smalltalk snapshot: false andQuit: true.
