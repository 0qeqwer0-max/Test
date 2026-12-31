"Runs MK-Extras-Tests in the image it is given: the tests that came with the moved layer."
[ | r |
r := TestSuite new.
(PackageOrganizer default packageNamed: 'MK-Extras-Tests') classes do: [:c | c isTestCase ifTrue: [ r addTests: c suite tests ] ].
r := r run.
Stdio stdout nextPutAll: 'TESTS ', r runCount printString, ' failures ', r failures size printString, ' errors ', r errors size printString; lf.
(r failures, r errors) do: [:t | Stdio stdout nextPutAll: 'FAIL ', t printString; lf ].
Stdio stdout flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
