"
Abstract narrated scene. Subclasses paint their body in paintBody:nc:t:.
"
Class {
	#name : 'MKScene',
	#superclass : 'Object',
	#instVars : [
		'index',
		'fields',
		'num',
		'narr',
		'start',
		'dur',
		'caps',
		'tokens',
		'times'
	],
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'operations' }
MKScene >> ar: k x: x y: y c: c nc: nc [
	nc ar: (self key: k) rightX: x y: y alpha: 1 on: c
]

{ #category : 'operations' }
MKScene >> buildCaps [
	| chunk cs |
	caps := OrderedCollection new. chunk := OrderedCollection new. cs := OrderedCollection new.
	tokens doWithIndex: [:tk :i |
		chunk add: i.
		((chunk size >= 6) or: [ chunk size >= 3 and: [ MKText endsPhrase: tk ] ]) ifTrue: [ cs add: chunk. chunk := OrderedCollection new ] ].
	chunk isEmpty ifFalse: [
		(chunk size < 2 and: [ cs notEmpty ]) ifTrue: [ cs last addAll: chunk ] ifFalse: [ cs add: chunk ] ].
	cs doWithIndex: [:ch :n | | a b txt |
		a := n = 1 ifTrue: [ 0 ] ifFalse: [ ((times at: ch first) - start) max: 0 ].
		b := n < cs size ifTrue: [ (times at: (cs at: n + 1) first) - start ] ifFalse: [ dur ].
		txt := ' ' join: (ch collect: [:i | tokens at: i ]).
		caps add: { (a / dur) min: 1. (b / dur) min: 1. txt } ]
]

{ #category : 'accessing' }
MKScene >> dur [
	^ dur
]

{ #category : 'operations' }
MKScene >> index: i fields: f num: n narr: t [
	index := i. fields := f. num := n. narr := t. caps := OrderedCollection new
]

{ #category : 'accessing' }
MKScene >> key: s [
	^ 's', index printString, s
]

{ #category : 'accessing' }
MKScene >> narr [
	^ narr
]

{ #category : 'drawing' }
MKScene >> paintOn: c nc: nc t: t [
	| tt |
	tt := t * dur.
	MKBackdrop paint: c nc: nc ts: tt + start.
	self paintBody: c nc: nc tt: tt.
	caps doWithIndex: [:cp :n |
		(t >= cp first and: [ t < (cp at: 2) ]) ifTrue: [ MKBackdrop caption: (self key: 'k', n printString) c: c nc: nc ] ]
]

{ #category : 'operations' }
MKScene >> put: d key: k text: t size: sz weight: w color: hex width: wd [
	| rgb |
	rgb := (1 to: 5 by: 2) collect: [:i | (Integer readFrom: (hex copyFrom: i to: i + 1) base: 16) / 255.0 ].
	d at: (self key: k) put: { MKText clean: t. 'Noto Kufi Arabic ', (w = 'Bold' ifTrue: [ 'Semi-Bold' ] ifFalse: [ w ]), ' ', sz printString, 'px'. rgb asArray. wd }
]

{ #category : 'accessing' }
MKScene >> registerCaptionsOn: d [
	caps doWithIndex: [:cp :n | self put: d key: 'k', n printString text: (cp at: 3) size: 42 weight: 'Medium' color: 'F4F1EA' width: 1500 ]
]

{ #category : 'initialization' }
MKScene >> setDur: d [
	dur := d
]

{ #category : 'initialization' }
MKScene >> setStart: s [
	start := s
]

{ #category : 'operations' }
MKScene >> shown: k tt: tt [
	^ tt >= (0.5 + (0.9 * k))
]

{ #category : 'accessing' }
MKScene >> start [
	^ start
]

{ #category : 'accessing' }
MKScene >> times: t [
	times := t
]

{ #category : 'accessing' }
MKScene >> tokens [
	^ tokens
]

{ #category : 'accessing' }
MKScene >> tokens: t [
	tokens := t
]
