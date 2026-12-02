"Pharo 10 runner: shim, load repo, run MK-Tests (PackageOrganizer default is nil on Pharo 10; use RPackageOrganizer)."
[ | r pk |
(((OSEnvironment current at: 'MK_REPO') , '/scripts/compat10.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ].
(((OSEnvironment current at: 'MK_REPO') , '/scripts/load_repo.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ].
r := TestSuite new.
pk := RPackageOrganizer default packageNamed: 'MK-Tests'.
pk definedClasses do: [:c | c isTestCase ifTrue: [ r addTests: c suite tests ] ].
r := r run.
Stdio stdout nextPutAll: 'TESTS ', r runCount printString, ' failures ', r failures size printString, ' errors ', r errors size printString; lf.
(r failures, r errors) do: [:t | Stdio stdout nextPutAll: 'FAIL ', t printString; lf ].
Stdio stdout flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
