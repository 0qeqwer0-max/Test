"Loads the MK baseline from this repo, then saves the image so later runs skip the load.
Env MK_REPO = repo root (default: current dir). Build with scripts/build_snapshot.sh."
[ | repo |
repo := (OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]).
Metacello new
	baseline: 'MK';
	repository: 'tonel://', repo, '/src';
	onConflictUseLoaded;
	load.
Stdio stdout nextPutAll: 'MK-LOADED'; lf; flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: true andQuit: true.
