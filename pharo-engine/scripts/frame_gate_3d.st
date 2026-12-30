"The 3D half of the frame gate: the 26 reference frames - the eight rig_gauntlet scenes and the five
camera_param scenes, each at 1920x1080 and 960x540 - drawn to raw canvas bytes in MK_OUTDIR.
A digest per frame is the gate; see scripts/frame_gate.sh.

Every MK class is reached by symbol here, never by name: this script must still compile in an image
built without one of the packages under test, and a class name in this file would make the gate
uncompilable exactly when it is needed (the same trap the map found in the shipped code).

Env: MK_OUTDIR (required), MK_SPECS (optional, comma separated, default the two gate specs)."
[ | env outdir specs cls mkv ncc |
env := OSEnvironment current.
outdir := env at: 'MK_OUTDIR' ifAbsent: [ '/tmp/mk-frame-gate/3d' ].
specs := (env at: 'MK_SPECS' ifAbsent: [ 'examples/round34/rig_gauntlet_spec.json,examples/camera/camera_param_spec.json' ]) substrings: ','.
cls := [:n | Smalltalk at: n asSymbol ifAbsent: [ nil ] ].
mkv := cls value: 'MKVideoSpec'.
ncc := cls value: 'MKNCanvas'.
Stdio stdout nextPutAll: 'GATE-3D ', (((PackageOrganizer default packages select: [:pk | pk name beginsWith: 'MK']) collect: [:pk | pk name]) asSortedCollection asArray) printString; lf; flush.
(mkv isNil or: [ ncc isNil ])
	ifTrue: [ Stdio stdout nextPutAll: 'GATE-3D-SKIP no MKVideoSpec or MKNCanvas'; lf; flush ]
	ifFalse: [
		(outdir asFileReference) ensureCreateDirectory.
		specs do: [:sp | | s base |
			base := sp asFileReference basenameWithoutExtension.
			s := mkv perform: #readFrom: with: sp.
			(s perform: #scenes) doWithIndex: [:d :i |
				{ 1920. 1080. 960. 540 } pairsDo: [:w :h | | tpl sc nc ba f drawn |
					[ tpl := s perform: #templateFor: with: d.
					  sc := tpl perform: #build.
					  nc := ncc perform: #width:height: with: w with: h.
					  nc perform: #draw: with: [:c | (c perform: #pathTransform) perform: #restoreAfter: with: [
							(c perform: #pathTransform) perform: #scaleX:Y: with: w / 1920.0 with: h / 1080.0.
							(sc perform: #paint) value: c value: nc value: 0.75 ] ].
					  ba := ByteArray new: w * h * 4.
					  LibC uniqueInstance memCopy: (nc perform: #surface) getDataPtr to: ba size: w * h * 4.
					  drawn := (tpl respondsTo: #rasterizer)
						ifTrue: [ (tpl perform: #rasterizer) ifNil: [ -1 ] ifNotNil: [:r | r drawn] ]
						ifFalse: [ -3 ].
					  f := outdir asFileReference / (base, '-', i printString, '-', w printString, 'x', h printString, '.bgra').
					  f binaryWriteStreamDo: [:raw | raw nextPutAll: ba ].
					  Stdio stdout nextPutAll: 'FRAME ', base, ' ', i printString, ' ', w printString, 'x', h printString, ' drawn=', drawn printString; lf; flush ]
						on: Error do: [:e | Stdio stdout nextPutAll: 'FRAME-ERR ', base, ' ', i printString, ' ', w printString, 'x', h printString, ' :: ', e messageText asString; lf; flush ] ] ] ].
		Stdio stdout nextPutAll: 'GATE-3D-DONE ', outdir; lf; flush ] ]
	on: Error do: [:e | Stdio stdout nextPutAll: 'GATE-3D-ERR :: ', e messageText asString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
