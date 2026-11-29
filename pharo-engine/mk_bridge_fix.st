(Smalltalk globals at: #MKSwarmBridge) compile: 'runToolCalls: specs workers: n
	| tasks swarm |
	tasks := specs collect: [ :s | | tool params |
		tool := MKToolRegistry default toolNamed: (s at: ''tool'') ifAbsent: [ Error signal: ''tool missing: '', (s at: ''tool'') ].
		params := s at: ''params''.
		SKTask new id: (s at: ''id''); description: ''tool call''; action: [ tool run: params ] ].
	swarm := SKSwarm new workerCount: n.
	^ swarm runAll: tasks' classified: 'api'.

