"Loads the repo and runs the MK-Tests package."
[ | r |
(((OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]), '/scripts/load_repo.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ].
r := TestSuite new.
(PackageOrganizer default packageNamed: 'MK-Tests') classes do: [:c | c isTestCase ifTrue: [ r addTests: c suite tests ] ].
r := r run.
Stdio stdout nextPutAll: 'TESTS ', r runCount printString, ' failures ', r failures size printString, ' errors ', r errors size printString; lf.
(r failures, r errors) do: [:t | Stdio stdout nextPutAll: 'FAIL ', t printString; lf ].
Stdio stdout flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
