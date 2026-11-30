"
Entry point of the layout layer: MKLayoutEngine fdp layoutIds: ids edges: pairs sizes: dictionary. Strategies: #fdp #dot #neato #sfdp (Graphviz, through MKGraphvizLayout) and #native (MKNativeLayout). Graphviz missing or failing falls back to native and says so in the result.
"
Class {
	#name : 'MKLayoutEngine',
	#superclass : 'Object',
	#instVars : [
		'strategy'
	],
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'instance creation' }
MKLayoutEngine class >> strategy: aSymbol [
	^ self new strategy: aSymbol; yourself
]

{ #category : 'instance creation' }
MKLayoutEngine class >> fdp [
	^ self strategy: #fdp
]

{ #category : 'instance creation' }
MKLayoutEngine class >> dot [
	^ self strategy: #dot
]

{ #category : 'instance creation' }
MKLayoutEngine class >> neato [
	^ self strategy: #neato
]

{ #category : 'instance creation' }
MKLayoutEngine class >> sfdp [
	^ self strategy: #sfdp
]

{ #category : 'instance creation' }
MKLayoutEngine class >> native [
	^ self strategy: #native
]

{ #category : 'accessing' }
MKLayoutEngine >> strategy [
	^ strategy
]

{ #category : 'accessing' }
MKLayoutEngine >> strategy: aSymbol [
	strategy := aSymbol
]

{ #category : 'running' }
MKLayoutEngine >> layoutIds: ids edges: es sizes: sizes [
	"answers an MKLayoutResult. A Graphviz strategy that is unavailable or fails falls back to the native layout; the result then has usedFallback true and a warning text, so a caller can show it."
	| res |
	strategy = #native ifFalse: [
		res := (MKGraphvizLayout engine: strategy) ids: ids; edges: es; sizes: sizes; layout.
		res ifNotNil: [ ^ res spreadApartBy: 30 ] ].
	res := (MKNativeLayout ids: ids edges: es sizes: sizes) layout.
	strategy = #native ifFalse: [ res usedFallback: true; warning: 'Graphviz ', strategy asString, ' unavailable or failed; native layout used' ].
	^ res
]
