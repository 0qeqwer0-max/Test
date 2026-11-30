"One call from SQL to video. Reads DDL, builds the model, writes an editable spec file, then renders the spec.
Env:
  MK_SQL        DDL file (default examples/tsql/corrected.sql)
  MK_SPEC       spec file (default out/erd_video_spec.json); when it exists it is READ and the SQL is not used
  MK_OUT        output video (default out/erd_video.mp4)
  MK_SPEC_ONLY  1 = write the spec and print the scene list, do not render
Run from the repo root:  scripts/fresh.sh scripts/load_repo.st scripts/erd_video.st"
[ | repo env only specPath out spec sqlPath |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
env := OSEnvironment current.
only := (env at: 'MK_SPEC_ONLY' ifAbsent: [ '0' ]) = '1'.
out := env at: 'MK_OUT' ifAbsent: [ repo, '/out/erd_video.mp4' ].
specPath := env at: 'MK_SPEC' ifAbsent: [ repo, '/out/erd_video_spec.json' ].
specPath asFileReference exists
	ifTrue: [ spec := MKVideoSpec readFrom: specPath ]
	ifFalse: [ | model dir |
		sqlPath := env at: 'MK_SQL' ifAbsent: [ repo, '/examples/tsql/corrected.sql' ].
		model := MKErdModel fromSql: sqlPath asFileReference contents.
		spec := MKVideoSpec forErd: model.
		dir := specPath asFileReference parent.
		dir ensureCreateDirectory.
		spec basePositionsPath: (dir / 'erd_positions.json') fullName.
		spec pinnedPositionsPath: (dir / 'erd_positions_pinned.json') fullName.
		spec outputPath: out.
		spec writeTo: specPath.
		Stdio stdout nextPutAll: 'WROTE ', specPath; nextPut: Character lf; flush.
		model warnings do: [:w | Stdio stdout nextPutAll: 'WARN ', w; nextPut: Character lf ] ].
Stdio stdout nextPutAll: spec describe; nextPut: Character lf; flush.
only
	ifTrue: [ Stdio stdout nextPutAll: 'SPEC-ONLY'; nextPut: Character lf; flush ]
	ifFalse: [ spec outputPath: out. spec render. Stdio stdout nextPutAll: 'DONE ', out; nextPut: Character lf; flush ] ] on: Error do: [:e |
		Stdio stdout nextPutAll: 'ERR ', e messageText printString; nextPut: Character lf; nextPutAll: ((e signalerContext shortStack) first: ((e signalerContext shortStack) size min: 1200)); nextPut: Character lf; flush ].
Smalltalk snapshot: false andQuit: true.
