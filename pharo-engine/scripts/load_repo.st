"Loads the MK baseline from the Tonel sources in this repo. Env MK_REPO = repo root (default: current dir)."
[ | repo |
repo := (OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]).
Metacello new
	baseline: 'MK';
	repository: 'tonel://', repo, '/src';
	onConflictUseLoaded;
	load.
Stdio stdout nextPutAll: 'MK-LOADED'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
