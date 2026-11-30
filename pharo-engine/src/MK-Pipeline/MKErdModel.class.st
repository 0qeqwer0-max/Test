"
An ER model as an object: entities, attributes (id, single, derived, multi, composite), relationships (cardinalities, identifying, attributes). Built by hand, from SQL DDL (fromSql:), from the user's ERDEntity objects (fromErdEntities:) or from a spec file (fromDictionary:). Answers the arrays MKErdVisual wants (entities, relationships), counts its shapes (nodeCount) and writes one-line captions from itself (captionForEntity:, captionForRelationship:), so videos need no hand-typed text.
"
Class {
	#name : 'MKErdModel',
	#superclass : 'Object',
	#instVars : [
		'entities',
		'relationships',
		'warnings'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKErdModel class >> new [
	^ super new initModel
]

{ #category : 'instance creation' }
MKErdModel class >> fromSql: aString [
	"T-SQL / SQL DDL text -> model (see MKSqlSchemaImporter for what is understood)"
	^ MKSqlSchemaImporter parse: aString
]

{ #category : 'instance creation' }
MKErdModel class >> fromErdEntities: aCollection [
	"model from the user's ERDEntity objects (duck typed: name, isWeak, attributes (dictionaries with #name #type #subs), relationships (dictionaries with #target #relation #cardinality #relAttributes #isIdentifying)); the ERDEntity classes are NOT part of this repo"
	| model |
	model := self new.
	aCollection do: [:e | | attrs |
		attrs := e attributes collect: [:a | | t |
			t := a at: #type.
			t = #composite
				ifTrue: [ { a at: #name. #composite. (a at: #subs) asArray } ]
				ifFalse: [ { a at: #name. (t = #multivalued ifTrue: [ #multi ] ifFalse: [ t ]) } ] ].
		model entity: e name attributes: attrs asArray weak: e isWeak ].
	aCollection do: [:e | e relationships do: [:r | | cards |
		cards := ((r at: #cardinality ifAbsent: [ '' ]) findTokens: ':') asArray.
		model relationship: (r at: #relation) between: { e name. (r at: #target) name } cardinalities: cards identifying: (r at: #isIdentifying ifAbsent: [ false ]) attributes: (r at: #relAttributes ifAbsent: [ #() ]) asArray ] ].
	^ model
]

{ #category : 'initialization' }
MKErdModel >> initModel [
	entities := OrderedCollection new. relationships := OrderedCollection new. warnings := OrderedCollection new
]

{ #category : 'accessing' }
MKErdModel >> warnings [
	"things the importer could not map (never silent)"
	^ warnings
]

{ #category : 'accessing' }
MKErdModel >> entities [
	"array of {name. attributes. kind} as MKErdVisual entities: wants"
	^ entities asArray
]

{ #category : 'accessing' }
MKErdModel >> relationships [
	"array of {name. entityNames. cardinalities. identifying. attributes} as MKErdVisual relationships: wants"
	^ relationships asArray
]

{ #category : 'building' }
MKErdModel >> entity: aName attributes: attrs [
	^ self entity: aName attributes: attrs weak: false
]

{ #category : 'building' }
MKErdModel >> entity: aName attributes: attrs weak: aBoolean [
	entities add: { aName. attrs asArray. (aBoolean ifTrue: [ #weak ] ifFalse: [ #strong ]) }
]

{ #category : 'building' }
MKErdModel >> relationship: aName between: names cardinalities: cards [
	^ self relationship: aName between: names cardinalities: cards identifying: false attributes: #()
]

{ #category : 'building' }
MKErdModel >> relationship: aName between: names cardinalities: cards identifying: aBoolean attributes: attrs [
	relationships add: { aName. names asArray. cards asArray. aBoolean. attrs asArray }
]

{ #category : 'querying' }
MKErdModel >> entityNames [
	^ entities collect: [:e | e first ]
]

{ #category : 'querying' }
MKErdModel >> entityNamed: aName [
	^ entities detect: [:e | e first = aName ] ifNone: [ nil ]
]

{ #category : 'querying' }
MKErdModel >> relationshipNamed: aName [
	^ relationships detect: [:r | r first = aName ] ifNone: [ nil ]
]

{ #category : 'querying' }
MKErdModel >> attributeSpecs: anEntityArray [
	"normalised attributes of one entity: array of {name. kind. children}"
	^ (anEntityArray at: 2) collect: [:a | self normalise: a ]
]

{ #category : 'querying' }
MKErdModel >> normalise: a [
	a isString ifTrue: [ ^ { a. #single. #() } ].
	^ { a first. (a size > 1 ifTrue: [ a at: 2 ] ifFalse: [ #single ]). (a size > 2 ifTrue: [ (a at: 3) asArray ] ifFalse: [ #() ]) }
]

{ #category : 'querying' }
MKErdModel >> nodeCount [
	"how many shapes MKErdVisual will draw (entities, attributes, sub-attributes, relationships)"
	^ entities inject: relationships size into: [:sum :e | sum + 1 + ((self attributeSpecs: e) inject: 0 into: [:s :a | s + 1 + a last size ]) ] 
]

{ #category : 'captions' }
MKErdModel >> summary [
	^ entities size printString, ' entities, ', relationships size printString, ' relationships, ', self nodeCount printString, ' shapes'
]

{ #category : 'captions' }
MKErdModel >> captionForEntity: aName [
	"one line from the model: attributes, key, derived, weak"
	| e specs keys derived multi s |
	e := self entityNamed: aName. e isNil ifTrue: [ ^ aName ].
	specs := self attributeSpecs: e.
	keys := specs select: [:a | (a at: 2) = #id ].
	derived := specs select: [:a | (a at: 2) = #derived ].
	multi := specs select: [:a | (a at: 2) = #multi ].
	s := WriteStream on: String new.
	s nextPutAll: aName; nextPutAll: ': '; nextPutAll: specs size printString; nextPutAll: ' attributes'.
	keys isEmpty ifFalse: [ s nextPutAll: ', key '; nextPutAll: (self commaList: (keys collect: [:a | a first ])) ].
	derived isEmpty ifFalse: [ s nextPutAll: ', derived '; nextPutAll: (self commaList: (derived collect: [:a | a first ])) ].
	multi isEmpty ifFalse: [ s nextPutAll: ', multi-valued '; nextPutAll: (self commaList: (multi collect: [:a | a first ])) ].
	(e size > 2 and: [ (e at: 3) = #weak ]) ifTrue: [ s nextPutAll: ', weak entity' ].
	^ s contents
]

{ #category : 'captions' }
MKErdModel >> captionForRelationship: aName [
	| r s |
	r := self relationshipNamed: aName. r isNil ifTrue: [ ^ aName ].
	s := WriteStream on: String new.
	s nextPutAll: aName; nextPutAll: ' links '.
	(r at: 2) doWithIndex: [:en :i |
		i > 1 ifTrue: [ s nextPutAll: ', ' ].
		s nextPutAll: en.
		((r at: 3) size >= i and: [ ((r at: 3) at: i) notNil and: [ ((r at: 3) at: i) notEmpty ] ]) ifTrue: [ s nextPutAll: ' ('; nextPutAll: ((r at: 3) at: i); nextPut: $) ] ].
	(r size > 3 and: [ (r at: 4) == true ]) ifTrue: [ s nextPutAll: ', identifying' ].
	^ s contents
]

{ #category : 'json' }
MKErdModel >> asDictionary [
	"JSON-able description (used inside the video spec file)"
	| es rs |
	es := entities collect: [:e | OrderedDictionary new at: 'name' put: e first; at: 'weak' put: (e size > 2 and: [ (e at: 3) = #weak ]); at: 'attributes' put: ((self attributeSpecs: e) collect: [:a | OrderedDictionary new at: 'name' put: (a at: 1); at: 'kind' put: ((a at: 2) printString copyWithout: $#); at: 'children' put: (a at: 3) asArray; yourself ]) asArray; yourself ].
	rs := relationships collect: [:r | OrderedDictionary new at: 'name' put: r first; at: 'entities' put: (r at: 2); at: 'cardinalities' put: (r at: 3); at: 'identifying' put: (r size > 3 and: [ (r at: 4) == true ]); at: 'attributes' put: (r size > 4 ifTrue: [ r at: 5 ] ifFalse: [ #() ]); yourself ].
	^ MKJsonSafe of: (OrderedDictionary new at: 'entities' put: es asArray; at: 'relationships' put: rs asArray; yourself)
]

{ #category : 'json' }
MKErdModel class >> fromDictionary: d [
	| model |
	model := self new.
	(d at: 'entities') do: [:e |
		model entity: (e at: 'name') attributes: ((e at: 'attributes') collect: [:a | | kind |
			kind := (a at: 'kind') asSymbol.
			kind = #composite ifTrue: [ { a at: 'name'. #composite. (a at: 'children') asArray } ] ifFalse: [ { a at: 'name'. kind } ] ]) weak: (e at: 'weak' ifAbsent: [ false ]) ].
	(d at: 'relationships' ifAbsent: [ #() ]) do: [:r |
		model relationship: (r at: 'name') between: (r at: 'entities') cardinalities: (r at: 'cardinalities' ifAbsent: [ #() ]) identifying: (r at: 'identifying' ifAbsent: [ false ]) attributes: (r at: 'attributes' ifAbsent: [ #() ]) ].
	^ model
]

{ #category : 'reporting' }
MKErdModel >> commaList: aCollection [
	"names joined by ', ' (a plain join: #asCommaString is not guaranteed to exist)"
	^ String streamContents: [:s | aCollection do: [:each | s nextPutAll: each ] separatedBy: [ s nextPutAll: ', ' ] ]
]
