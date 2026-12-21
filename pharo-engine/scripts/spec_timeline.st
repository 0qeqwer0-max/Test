"Prints the caption timeline of a spec: every scene's start and end, and every codeTour step's caption with its absolute seconds. Useful for placing narration or subtitles.
Env: MK_SPEC (required)   MK_FROM (optional, first scene number, default 1)
Run from the repo root:  MK_SPEC=examples/cpp/reference_spec.json scripts/fresh.sh scripts/load_repo.st scripts/spec_timeline.st"
[ | env spec t0 out |
env := OSEnvironment current.
spec := (Smalltalk at: #MKVideoSpec) readFrom: (env at: 'MK_SPEC' ifAbsent: [ self error: 'set MK_SPEC to a spec file' ]) asFileReference fullName.
t0 := 0.
out := WriteStream on: String new.
spec scenes doWithIndex: [:d :i | | tpl sec |
	tpl := spec templateFor: d.
	sec := tpl plannedSeconds.
	out nextPutAll: 'SCENE ', i printString, ' ', (d at: 'kind' ifAbsent: [ 'title' ]), '  ',
		(t0 roundTo: 0.01) printString, ' - ', ((t0 + sec) roundTo: 0.01) printString, ' s'.
	(d at: 'heading' ifAbsent: [ nil ]) ifNotNil: [:h | out nextPutAll: '  | ', h ].
	(d at: 'text' ifAbsent: [ nil ]) ifNotNil: [:h | out nextPutAll: '  | ', h ].
	out lf.
	((tpl respondsTo: #captionLog) and: [ tpl captionLog notEmpty ]) ifTrue: [
		tpl captionLog do: [:e |
			out nextPutAll: '   CAP ', ((t0 + (e at: 1)) roundTo: 0.01) printString, ' - ',
				((t0 + (e at: 2)) roundTo: 0.01) printString, '  ', (e at: 3); lf ] ].
	(d at: 'captions' ifAbsent: [ #() ]) do: [:c |
		out nextPutAll: '   CAP ', ((t0 + (c at: 'from' ifAbsent: [ 0 ])) roundTo: 0.01) printString, ' - ',
			((t0 + (c at: 'to' ifAbsent: [ sec ])) roundTo: 0.01) printString, '  ', (c at: 'text'); lf ].
	(tpl respondsTo: #tour) ifTrue: [
		tpl tour ifNotNil: [:tr |
			tr log do: [:e |
				out nextPutAll: '   CAP ', ((t0 + (e at: 1)) roundTo: 0.01) printString, ' - ',
					((t0 + (e at: 2)) roundTo: 0.01) printString, '  ', (e at: 3); lf ] ] ].
	t0 := t0 + sec ].
out nextPutAll: 'TOTAL ', (t0 roundTo: 0.01) printString, ' s'; lf.
Stdio stdout nextPutAll: out contents utf8Encoded; flush ] on: Error do: [:e |
	Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; flush ].
Smalltalk snapshot: false andQuit: true.
