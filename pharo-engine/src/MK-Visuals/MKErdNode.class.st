"
One node of an ER diagram, for MKErdVisual: a stable id (letters, digits, underscore only, so it is safe in dot and in JSON), the display label (may contain spaces or Arabic), kind, style, owner and box size.
"
Class {
	#name : 'MKErdNode',
	#superclass : 'Object',
	#instVars : [
		'id',
		'label',
		'kind',
		'style',
		'owner',
		'size'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'instance creation' }
MKErdNode class >> id: i label: l kind: k [
	^ self new setId: i label: l kind: k
]

{ #category : 'initialization' }
MKErdNode >> setId: i label: l kind: k [
	id := i. label := l. kind := k. style := #single. owner := nil. size := 100 @ 50
]

{ #category : 'accessing' }
MKErdNode >> id [
	^ id
]

{ #category : 'accessing' }
MKErdNode >> id: aValue [
	id := aValue
]

{ #category : 'accessing' }
MKErdNode >> label [
	^ label
]

{ #category : 'accessing' }
MKErdNode >> label: aValue [
	label := aValue
]

{ #category : 'accessing' }
MKErdNode >> kind [
	"#entity #weakEntity #attribute #relationship"
	^ kind
]

{ #category : 'accessing' }
MKErdNode >> kind: aValue [
	kind := aValue
]

{ #category : 'accessing' }
MKErdNode >> style [
	"attribute: #id #single #derived #multi; relationship: #identifying or #plain"
	^ style
]

{ #category : 'accessing' }
MKErdNode >> style: aValue [
	style := aValue
]

{ #category : 'accessing' }
MKErdNode >> owner [
	"id of the node this one hangs on (attribute -> entity or parent attribute), or nil"
	^ owner
]

{ #category : 'accessing' }
MKErdNode >> owner: aValue [
	owner := aValue
]

{ #category : 'accessing' }
MKErdNode >> size [
	"width @ height in pixels used for layout and drawing"
	^ size
]

{ #category : 'accessing' }
MKErdNode >> size: aValue [
	size := aValue
]

{ #category : 'testing' }
MKErdNode >> isEntity [
	^ kind = #entity or: [ kind = #weakEntity ]
]

{ #category : 'testing' }
MKErdNode >> isWeak [
	^ kind = #weakEntity
]

{ #category : 'testing' }
MKErdNode >> isAttribute [
	^ kind = #attribute
]

{ #category : 'testing' }
MKErdNode >> isRelationship [
	^ kind = #relationship
]

{ #category : 'printing' }
MKErdNode >> printOn: aStream [
	aStream nextPutAll: 'MKErdNode(', id, ' ', kind, ')'
]
