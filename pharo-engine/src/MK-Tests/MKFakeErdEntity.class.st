"
Stands in for the user's ERDEntity in tests: MKErdModel fromErdEntities: only needs name, isWeak, attributes and relationships (the real classes are not part of this repo).
"
Class {
	#name : 'MKFakeErdEntity',
	#superclass : 'Object',
	#instVars : [
		'name',
		'weak',
		'attributes',
		'relationships'
	],
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'accessing' }
MKFakeErdEntity >> name [
	^ name
]

{ #category : 'accessing' }
MKFakeErdEntity >> name: aString [
	name := aString
]

{ #category : 'accessing' }
MKFakeErdEntity >> isWeak [
	^ weak = true
]

{ #category : 'accessing' }
MKFakeErdEntity >> weak: aBoolean [
	weak := aBoolean
]

{ #category : 'accessing' }
MKFakeErdEntity >> attributes [
	^ attributes
]

{ #category : 'accessing' }
MKFakeErdEntity >> attributes: aCollection [
	attributes := aCollection
]

{ #category : 'accessing' }
MKFakeErdEntity >> relationships [
	^ relationships
]

{ #category : 'accessing' }
MKFakeErdEntity >> relationships: aCollection [
	relationships := aCollection
]

{ #category : 'initialization' }
MKFakeErdEntity >> initialize [
	super initialize. attributes := #(). relationships := #(). weak := false
]
