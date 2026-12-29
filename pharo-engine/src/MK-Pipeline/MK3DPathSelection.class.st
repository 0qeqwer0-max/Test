"
Which rasteriser path a scene is drawn with, and why.

A selection holds the paths in the order they are tried, plus whether it is strict. choose: asks each
one for its refusal and takes the first that answers nil. A refusal is the next path's turn, not an
error - that is the fallback - unless the selection is strict, and then the first refusal is raised
with its reason.

The selection carries the report a scene needs: which path answered (pathName), whether it was a
fallback (fallback), which part caused the refusal that started it (part), the reason string (reason),
and every refusal in order (refusals). The paths are built by the caller in the order it wants them
tried, so an explicit override is simply a list with the override first.
"
Class {
	#name : 'MK3DPathSelection',
	#superclass : 'Object',
	#instVars : [ 'paths', 'strict', 'path', 'fallback', 'refusals' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DPathSelection class >> among: aCollection strict: aBoolean [
	^ self new setPaths: aCollection strict: aBoolean
]

{ #category : 'initialization' }
MK3DPathSelection >> setPaths: aCollection strict: aBoolean [
	paths := aCollection asArray.
	strict := aBoolean == true.
	refusals := OrderedCollection new.
	fallback := false
]

{ #category : 'choosing' }
MK3DPathSelection >> choose: parts [
	"the first path that accepts the scene; in strict mode the first path's refusal is raised instead of
	tried against the next one"
	| first r |
	paths isEmpty ifTrue: [ Error signal: 'no rasteriser path to choose from' ].
	first := paths first.
	r := first refusalFor: parts.
	r ifNil: [ path := first. ^ self ].
	refusals add: (Array with: first pathName with: (r at: 1) with: (r at: 2)).
	strict ifTrue: [
		Error signal: 'rasteriser path ', first pathName asString, ' refused the scene: ', (r at: 2) ].
	paths allButFirst do: [ :p | | s |
		s := p refusalFor: parts.
		s ifNil: [ path := p. fallback := true. ^ self ].
		refusals add: (Array with: p pathName with: (s at: 1) with: (s at: 2)) ].
	Error signal: 'no rasteriser path can draw the scene: ',
		((refusals collect: [ :e | e at: 1 ]) inject: '' into: [ :a :n | a isEmpty ifTrue: [ n asString ] ifFalse: [ a, ', ', n asString ] ])
]

{ #category : 'accessing' }
MK3DPathSelection >> rasterizer [ ^ path ]

{ #category : 'accessing' }
MK3DPathSelection >> pathName [ ^ path ifNil: [ nil ] ifNotNil: [ path pathName ] ]

{ #category : 'accessing' }
MK3DPathSelection >> paths [ ^ paths ]

{ #category : 'accessing' }
MK3DPathSelection >> strict [ ^ strict == true ]

{ #category : 'accessing' }
MK3DPathSelection >> fallback [ ^ fallback == true ]

{ #category : 'accessing' }
MK3DPathSelection >> refusals [ ^ refusals ]

{ #category : 'accessing' }
MK3DPathSelection >> part [
	"the part named in the refusal that started the fallback, or nil when the refusal was not about a part"
	^ refusals isEmpty ifTrue: [ nil ] ifFalse: [ refusals first at: 2 ]
]

{ #category : 'accessing' }
MK3DPathSelection >> reason [
	"the reason the first path refused, which is why the fallback happened"
	^ refusals isEmpty ifTrue: [ nil ] ifFalse: [ refusals first at: 3 ]
]

{ #category : 'reporting' }
MK3DPathSelection >> report [
	"one line for a render log: the path that drew, and on a fallback the path that refused, the part
	and the reason"
	^ self fallback
		ifTrue: [
			(refusals first at: 1) asString, ' refused',
			(self part ifNil: [ '' ] ifNotNil: [ :p | ' part ', p ]), ': ', self reason,
			' - drew with ', self pathName asString ]
		ifFalse: [ self pathName asString ]
]
