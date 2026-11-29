| L S E |
L := Smalltalk globals at: #MKAvLib.
L compile: 'rmsPath: p hop: h out: o max: m ^ self ffiCall: #(int mkav_rms (char* p, int h, void* o, int m))' classified: 'ffi'.
L compile: 'vidOpen: p ^ self ffiCall: #(void* mkav_vid_open (char* p))' classified: 'ffi'.
L compile: 'vidNext: v step: s w: w h: h out: o t: t ^ self ffiCall: #(int mkav_vid_next (void* v, double s, int w, int h, void* o, void* t))' classified: 'ffi'.
L compile: 'vidClose: v ^ self ffiCall: #(void mkav_vid_close (void* v))' classified: 'ffi'.
Object subclass: #MKSilence instanceVariableNames: 'le hop' classVariableNames: '' package: 'MontageKit-Native'.
S := Smalltalk globals at: #MKSilence.
S class compile: 'of: aPath | s | s := self new. s load: aPath. ^ s' classified: 'instance creation'.
S compile: 'load: aPath
	| buf n e sm |
	hop := 0.01. buf := ExternalAddress allocate: 4 * 400000.
	n := MKAvLib uniqueInstance rmsPath: aPath hop: 10 out: buf max: 400000.
	n < 0 ifTrue: [ buf free. ^ self error: ''decode failed '', n printString ].
	e := (1 to: n) collect: [:i | buf floatAt: (i - 1) * 4 + 1 ]. buf free.
	sm := (1 to: n) collect: [:i | | lo hi | lo := (i - 3) max: 1. hi := (i + 3) min: n. ((lo to: hi) inject: 0 into: [:a :j | a + (e at: j)]) / 7 ].
	le := sm collect: [:v | (v + 1.0e-5) ln ]' classified: 'api'.
S compile: 'prominenceAt: i
	| v lm rm j |
	v := le at: i. lm := v. j := i - 1. [ j >= 1 and: [ (le at: j) >= v ] ] whileTrue: [ lm := lm max: (le at: j). j := j - 1 ].
	rm := v. j := i + 1. [ j <= le size and: [ (le at: j) >= v ] ] whileTrue: [ rm := rm max: (le at: j). j := j + 1 ].
	^ (lm min: rm) - v' classified: 'private'.
S compile: 'valleys
	| cand kept |
	cand := OrderedCollection new.
	2 to: le size - 1 do: [:i | ((le at: i) < (le at: i - 1) and: [ (le at: i) <= (le at: i + 1) ]) ifTrue: [ | p | p := self prominenceAt: i. p >= 0.5 ifTrue: [ cand add: i -> p ] ] ].
	cand := cand asSortedCollection: [:a :b | (le at: a key) <= (le at: b key) ].
	kept := OrderedCollection new.
	cand do: [:c | (kept allSatisfy: [:k | (k key - c key) abs >= 15 ]) ifTrue: [ kept add: c ] ].
	^ (kept asSortedCollection: [:a :b | a key <= b key ]) asArray collect: [:c | { (c key - 1) * hop. c value } ]' classified: 'api'.
S compile: 'valleyTimes ^ self valleys collect: [:v | v first ]' classified: 'api'.
Object subclass: #MKEdge instanceVariableNames: 'margin step' classVariableNames: '' package: 'MontageKit-Native'.
E := Smalltalk globals at: #MKEdge.
E class compile: 'new ^ super new setUp' classified: 'instance creation'.
E compile: 'setUp margin := 22. step := 3.0' classified: 'init'.
E compile: 'step: s step := s' classified: 'tuning'.
E compile: 'brightEdgePixels: buf
	| n |
	n := 0.
	0 to: 539 do: [:y | | edgeRow |
		edgeRow := y < margin or: [ y >= (540 - margin) ].
		0 to: 959 do: [:x |
			(edgeRow or: [ x < margin or: [ x >= (960 - margin) ] ]) ifTrue: [
				((x < 80 and: [ y < 80 ]) or: [ (x > 880 and: [ y > 460 ]) or: [ (x < 80 and: [ y > 460 ]) or: [ x > 880 and: [ y < 80 ] ] ] ]) ifFalse: [ | o |
					o := (y * 960 + x) * 3.
					((buf byteAt: o + 1) + (buf byteAt: o + 2) + (buf byteAt: o + 3)) > 600 ifTrue: [ n := n + 1 ] ] ] ] ].
	^ n' classified: 'private'.
E compile: 'check: aPath
	| lib v buf tb bad t k |
	lib := MKAvLib uniqueInstance. v := lib vidOpen: aPath. v isNull ifTrue: [ ^ self error: ''open failed'' ].
	buf := ExternalAddress allocate: 960 * 540 * 3. tb := ExternalAddress allocate: 8. bad := OrderedCollection new. k := 0.
	[ (lib vidNext: v step: step w: 960 h: 540 out: buf t: tb) = 1 ] whileTrue: [ | n | n := self brightEdgePixels: buf. n > 40 ifTrue: [ bad add: (k * step) -> n ]. k := k + 1 ].
	lib vidClose: v. buf free. tb free. ^ bad' classified: 'api'.
