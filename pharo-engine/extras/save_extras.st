"Loads the extras baseline on top of the engine baseline, then saves the image, so later runs skip
both loads. Build with extras/build_extras_snapshot.sh. Env MK_REPO = engine root."
[ | repo |
repo := (OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]).
((repo, '/extras/load_extras.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ].
Smalltalk snapshot: true andQuit: true ] on: Error do: [:e | Stdio stdout nextPutAll: 'EXTRAS-ERR ', e messageText printString; lf; flush ].
