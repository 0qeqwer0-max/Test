"Checks a render manifest written by MKSpecRenderJob (out.mp4.build.json).
Re-hashes the spec, every engine source and the output video, and recomputes the frame chain.
Env:  MK_MANIFEST (required, path of the .build.json)
Run from the repo root:
  MK_MANIFEST=out/scene.mp4.build.json scripts/fresh.sh scripts/load_repo.st scripts/manifest_check.st
Prints MANIFEST OK ... or MANIFEST FAIL n problem(s) with one line per problem, and exits 1 on failure."
[ | env path d problems line ok |
env := OSEnvironment current.
path := env at: 'MK_MANIFEST' ifAbsent: [ nil ].
path isNil
	ifTrue: [ ok := false. line := 'MANIFEST FAIL no MK_MANIFEST given' ]
	ifFalse: [
		d := MKManifest check: path.
		problems := d at: 'problems'.
		ok := d at: 'ok'.
		ok
			ifTrue: [ line := 'MANIFEST OK ', path, ' frames=', (d at: 'frames') printString, ' sources=', (d at: 'sources') printString, ' output=', (d at: 'output') asString ]
			ifFalse: [
				line := 'MANIFEST FAIL ', problems size printString, ' problem(s) in ', path.
				problems do: [ :p | line := line, (String with: Character lf), '  ', p ] ] ].
Stdio stdout nextPutAll: line; nextPut: Character lf; flush.
ok
	ifTrue: [ Smalltalk exitSuccess ]
	ifFalse: [ Smalltalk exitFailure ] ]
	on: Error
	do: [ :e |
		Stdio stdout nextPutAll: 'MANIFEST ERROR ', e messageText printString; nextPut: Character lf; flush.
		Smalltalk exitFailure ].
