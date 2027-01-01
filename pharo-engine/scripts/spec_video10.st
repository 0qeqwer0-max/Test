"Pharo 10: load the Float64Array shim (scripts/compat10.st), load the baseline, then run
scripts/spec_video.st. 3D scenes need the shim before the first frame; 2D scenes do not, but it does
no harm. Env: MK_REPO (repo root), plus the spec_video.st variables MK_SPEC, MK_OUT, MK_SPEC_ONLY."
| repo |
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
((repo , '/scripts/compat10.st') asFileReference) readStreamDo: [ :s | Smalltalk compiler evaluate: s upToEnd ].
((repo , '/scripts/load_repo.st') asFileReference) readStreamDo: [ :s | Smalltalk compiler evaluate: s upToEnd ].
((repo , '/scripts/spec_video.st') asFileReference) readStreamDo: [ :s | Smalltalk compiler evaluate: s upToEnd ].
