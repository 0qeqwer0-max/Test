"Pharo 10 runner for MK-Extras-Tests: load the engine and the extras baseline, then run the tests.
PackageOrganizer does not exist before Pharo 12, so the package is found through RPackageOrganizer,
as in scripts/run_tests10.st. Env MK_REPO = engine root."
[ | r pk repo |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
(((repo , '/scripts/compat10.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ]).
(((repo , '/scripts/load_repo.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ]).
(((repo , '/extras/load_extras.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ]).
pk := RPackageOrganizer default packageNamed: 'MK-Extras-Tests'.
r := TestSuite new.
pk definedClasses do: [:c | c isTestCase ifTrue: [ r addTests: c suite tests ] ].
r := r run.
Stdio stdout nextPutAll: 'TESTS ', r runCount printString, ' failures ', r failures size printString, ' errors ', r errors size printString; lf.
(r failures, r errors) do: [:t | Stdio stdout nextPutAll: 'FAIL ', t printString; lf ].
Stdio stdout flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
