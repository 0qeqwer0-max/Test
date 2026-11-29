"
Builds MKScene objects from script text and word timings.
"
Class {
	#name : 'MKBuilder',
	#superclass : 'Object',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'building' }
MKBuilder class >> build: sp words: wp total: total [
	| scenes ww all first times d out |
	Smalltalk globals at: #MKTotal put: total.
	scenes := MKScript parse: sp. ww := MKWords fromFile: wp.
	all := OrderedCollection new. first := OrderedCollection new.
	scenes do: [:s | | tk |
		tk := OrderedCollection new.
		(s narr substrings: ' ') do: [:x | | cl | cl := MKText clean: x. (MKText norm: cl) isEmpty ifFalse: [ tk add: cl ] ].
		first add: all size + 1.
		tk do: [:x | all add: (MKText norm: x) ].
		s tokens: tk ].
	times := MKAlign times: all words: ww total: total.
	scenes doWithIndex: [:s :i |
		s setStart: (i = 1 ifTrue: [ 0.0 ] ifFalse: [ ((times at: (first at: i)) max: (scenes at: i - 1) start + 1.0) min: total - ((scenes size - i + 1) * 1.0) ]) ].
	scenes doWithIndex: [:s :i | | f |
		s setDur: (i < scenes size ifTrue: [ (scenes at: i + 1) start ] ifFalse: [ total ]) - s start.
		f := first at: i.
		s times: (times copyFrom: f to: f + s tokens size - 1).
		s buildCaps ].
	d := Dictionary new.
	scenes do: [:s | s registerOn: d. s registerCaptionsOn: d ].
	Smalltalk globals at: #MKArSpecs put: d.
	out := OrderedCollection new.
	scenes do: [:s | out add: (s start -> ((Smalltalk globals at: #MKNScene) seconds: s dur paint: [:c :nc :t | s paintOn: c nc: nc t: t ])) ].
	Smalltalk globals at: #MKScenes put: out.
	Smalltalk globals at: #MKSceneObjs put: scenes.
	^ scenes
]
