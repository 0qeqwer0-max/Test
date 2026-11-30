[ MKSpecRenderJob new run ] on: Error do: [:e | Stdio stdout nextPutAll: 'WORKER-ERROR ', e messageText; lf; flush ].
Smalltalk snapshot: false andQuit: true.
