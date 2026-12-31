"The 2D half of the frame gate: the four specs that use the 2D vocabulary - erd, tree, flow and tsql -
drawn to raw canvas bytes in MK_OUTDIR, one still per scene, at the fraction the shipped job draws.
A digest per still is the gate; see scripts/frame_gate.sh.

Every MK class is reached by symbol here, never by name, for the reason frame_gate_3d.st gives: this
script has to compile in an image built without the packages it is measuring.

Env: MK_OUTDIR (required), MK_SPECS (comma separated), MK_W and MK_H (default 960x540)."
[ | env outdir specs cls mkv ncc drawOne |
env := OSEnvironment current.
outdir := env at: 'MK_OUTDIR' ifAbsent: [ '/tmp/mk-frame-gate/spec' ].
specs := (env at: 'MK_SPECS' ifAbsent: [ 'examples/erd/erd_gate_spec.json,examples/tree/chapter3_tree_spec.json,examples/flow/nested_loop_spec.json,examples/tsql/tsql_review_spec.json' ]) substrings: ','.
cls := [:n | Smalltalk at: n asSymbol ifAbsent: [ nil ] ].
mkv := cls value: 'MKVideoSpec'.
ncc := cls value: 'MKNCanvas'.
drawOne := [:sp | | s base w h |
	base := sp asFileReference basenameWithoutExtension.
	w := (env at: 'MK_W' ifAbsent: [ '960' ]) asInteger.
	h := (env at: 'MK_H' ifAbsent: [ '540' ]) asInteger.
	[ s := mkv perform: #readFrom: with: sp.
	  (s perform: #scenes) doWithIndex: [:d :i | | tpl sc nc ba f |
		tpl := s perform: #templateFor: with: d.
		sc := tpl perform: #build.
		nc := ncc perform: #width:height: with: w with: h.
		nc perform: #draw: with: [:c | (c perform: #pathTransform) perform: #restoreAfter: with: [
			(c perform: #pathTransform) perform: #scaleX:Y: with: w / 1920.0 with: h / 1080.0.
			(sc perform: #paint) value: c value: nc value: 0.75 ] ].
		ba := ByteArray new: w * h * 4.
		LibC uniqueInstance memCopy: (nc perform: #surface) getDataPtr to: ba size: w * h * 4.
		f := outdir asFileReference / (base, '-', i printString, '.bgra').
		f binaryWriteStreamDo: [:raw | raw nextPutAll: ba ].
		Stdio stdout nextPutAll: 'SPEC-STILL ', base, ' ', i printString, ' ', w printString, 'x', h printString; lf; flush ] ]
		on: Error do: [:e | Stdio stdout nextPutAll: 'SPEC-ERR ', base, ' :: ', e class name, ' ', e messageText asString; lf; flush ].
	Stdio stdout nextPutAll: 'SPEC-DONE ', base; lf; flush ].
(mkv isNil or: [ ncc isNil ])
	ifTrue: [ Stdio stdout nextPutAll: 'SPEC-SKIP no MKVideoSpec or MKNCanvas'; lf; flush ]
	ifFalse: [
		(outdir asFileReference) ensureCreateDirectory.
		specs do: [:sp | drawOne value: sp ].
		Stdio stdout nextPutAll: 'SPEC-GATE-DONE ', outdir; lf; flush ] ]
on: Error do: [:e | Stdio stdout nextPutAll: 'SPEC-GATE-ERR :: ', e messageText asString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
