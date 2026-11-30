"Pre-render check of a spec file. Env: MK_SPEC (path). Prints every error and warning with the scene index, then the time it took.
Run:  MK_SPEC=examples/tsql/tsql_review_spec.json scripts/fresh.sh scripts/load_repo.st scripts/validate_spec.st"
[ | v ms path |
path := (OSEnvironment current at: 'MK_SPEC' ifAbsent: [ self error: 'set MK_SPEC' ]) asFileReference fullName.
ms := Time millisecondsToRun: [ v := MKSpecValidator validateFile: path ].
Stdio stdout nextPutAll: v report; nextPut: Character lf; nextPutAll: 'VALIDATION-TIME ', ms printString, ' ms'; nextPut: Character lf; nextPutAll: (v isValid ifTrue: [ 'SPEC-OK' ] ifFalse: [ 'SPEC-INVALID' ]); nextPut: Character lf; flush ] on: Error do: [:e |
	Stdio stdout nextPutAll: 'ERR ', e messageText asString; nextPut: Character lf; flush ].
Smalltalk snapshot: false andQuit: true.
