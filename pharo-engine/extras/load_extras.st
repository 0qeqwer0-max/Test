"Loads the extras baseline (extras/src) on top of the engine baseline. Env MK_REPO = engine root."
[ | repo |
repo := (OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]).
Metacello new
	baseline: 'MKExtras';
	repository: 'tonel://', repo, '/extras/src';
	onConflictUseLoaded;
	load.
Stdio stdout nextPutAll: 'MK-EXTRAS-LOADED'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'EXTRAS-ERR ', e messageText printString; lf; flush ].
