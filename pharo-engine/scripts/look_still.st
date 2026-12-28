"Renders one still from a spec, for the round 26 look notes. Run it after the loader:
   MK_SPEC=examples/look/ao_pair_spec.json MK_STILL=/downloads/ao_pair.png \
     scripts/fresh.sh scripts/load_repo.st scripts/look_still.st
The still is the spec's first scene at the spec's own width and height, fully revealed (t = seconds)."
[ | env spec out |
env := OSEnvironment current.
spec := MKVideoSpec readFrom: (env at: 'MK_SPEC').
out := env at: 'MK_STILL'.
Stdio stdout nextPutAll: 'LOOK-STILL ', (spec renderStill: out) printString, ' ', spec width printString, 'x', spec height printString; lf; flush ]
	on: Error
	do: [ :e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
