"Persistent render worker: loads the repo once (as a fresh.sh argument), then serves scene/still jobs from MK_QUEUE until a stop file appears."
[ MKSpecRenderJob serveQueue: (OSEnvironment current at: 'MK_QUEUE' ifAbsent: [ self error: 'set MK_QUEUE' ]) ] on: Error do: [:e | Stdio stdout nextPutAll: 'SERVER-ERROR ', e messageText; lf; flush ].
Smalltalk snapshot: false andQuit: true.
