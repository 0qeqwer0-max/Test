"
Reads SQL DDL (T-SQL as in examples/tsql/corrected.sql) and answers an MKErdModel: tables become entities, primary key columns id attributes, computed columns derived attributes, foreign keys relationships, link tables relationships with M:N cardinalities. A small text scanner, not a full SQL parser: see parse: for exactly what is understood. Relationship names for plain foreign keys are the column name without _id (rename them in the spec file).
"
Class {
	#name : 'MKSqlSchemaImporter',
	#superclass : 'Object',
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'parsing' }
MKSqlSchemaImporter class >> parse: aString [
	^ self new parse: aString
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> parse: aString [
	"CREATE TABLE statements -> MKErdModel. Understood: column list with types, PRIMARY KEY (inline or table level), FOREIGN KEY / REFERENCES (inline, table level, CONSTRAINT x ...), computed columns (AS ...) which become derived attributes. Rules: a foreign key column is not an attribute, it becomes a relationship (child N, parent 1). A table whose primary key columns are all foreign keys (2 or more) is a link table: it becomes ONE relationship between the tables it references (key foreign keys M, N; other foreign keys 1) and its other columns become relationship attributes. Everything else (ALTER TABLE, INSERT, CHECK, UNIQUE, indexes, GO, USE, CREATE DATABASE) is skipped; unparsed or unmapped things are listed in model warnings."
	| text tables model |
	text := self stripComments: aString.
	tables := self tablesIn: text.
	model := MKErdModel new.
	self mapTables: tables into: model.
	^ model
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> stripComments: aString [
	"removes block and line comments with a small scanner (no regex: Rx rejects the escapes and the lazy ?)"
	| out i n inBlock c |
	out := WriteStream on: String new. i := 1. n := aString size. inBlock := false.
	[ i <= n ] whileTrue: [
		c := aString at: i.
		(c = $/ and: [ i < n and: [ (aString at: i + 1) = $* ] ])
			ifTrue: [ inBlock := true. i := i + 2 ]
			ifFalse: [
				(inBlock and: [ c = $* and: [ i < n and: [ (aString at: i + 1) = $/ ] ] ])
					ifTrue: [ inBlock := false. i := i + 2 ]
					ifFalse: [
						(inBlock not and: [ c = $- and: [ i < n and: [ (aString at: i + 1) = $- ] ] ])
							ifTrue: [ [ i <= n and: [ (aString at: i) ~= Character lf and: [ (aString at: i) ~= Character cr ] ] ] whileTrue: [ i := i + 1 ] ]
							ifFalse: [ inBlock ifFalse: [ out nextPut: c ]. i := i + 1 ] ] ] ].
	^ out contents
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> cleanName: aString [
	"drops [ ] quotes and a schema prefix (dbo.students -> students)"
	| n |
	n := (aString trimBoth reject: [:c | c = $[ or: [ c = $] or: [ c = $" or: [ c = $` ] ] ] ]).
	(n includes: $.) ifTrue: [ n := (n findTokens: '.') last ].
	^ n
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> tablesIn: text [
	| lower pos out |
	lower := text asLowercase. pos := 1. out := OrderedCollection new.
	[ | start open depth i q close name |
		start := lower indexOfSubCollection: 'create table' startingAt: pos.
		start = 0 ] whileFalse: [ | start open depth i q close name |
		start := lower indexOfSubCollection: 'create table' startingAt: pos.
		open := text indexOfSubCollection: '(' startingAt: start + 12.
		open = 0 ifTrue: [ ^ out ].
		name := self cleanName: (text copyFrom: start + 12 to: open - 1).
		depth := 1. i := open + 1. q := nil.
		[ i <= text size and: [ depth > 0 ] ] whileTrue: [ | c |
			c := text at: i.
			q isNil
				ifTrue: [ c = $' ifTrue: [ q := $' ] ifFalse: [ c = $( ifTrue: [ depth := depth + 1 ]. c = $) ifTrue: [ depth := depth - 1 ] ] ]
				ifFalse: [ c = q ifTrue: [ q := nil ] ].
			i := i + 1 ].
		close := i - 1.
		out add: (self parseTable: name body: (text copyFrom: open + 1 to: close - 1)).
		pos := i ].
	^ out
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> splitTopLevel: body [
	"split on commas that are not inside parentheses or quotes"
	| out cur depth q |
	out := OrderedCollection new. cur := WriteStream on: String new. depth := 0. q := nil.
	body do: [:c |
		q isNil
			ifTrue: [
				c = $' ifTrue: [ q := $' ].
				c = $( ifTrue: [ depth := depth + 1 ].
				c = $) ifTrue: [ depth := depth - 1 ].
				(c = $, and: [ depth = 0 ]) ifTrue: [ out add: cur contents trimBoth. cur := WriteStream on: String new ] ifFalse: [ cur nextPut: c ] ]
			ifFalse: [ c = q ifTrue: [ q := nil ]. cur nextPut: c ] ].
	cur contents trimBoth isEmpty ifFalse: [ out add: cur contents trimBoth ].
	^ out
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> columnsInParens: item [
	"names inside the first (...) of item"
	| a b |
	a := item indexOf: $(. b := item indexOf: $).
	(a = 0 or: [ b = 0 ]) ifTrue: [ ^ #() ].
	^ ((item copyFrom: a + 1 to: b - 1) findTokens: ',') collect: [:c | self cleanName: c ]
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> referencedTable: item [
	| lower p rest |
	lower := item asLowercase. p := lower indexOfSubCollection: 'references'.
	p = 0 ifTrue: [ ^ nil ].
	rest := item copyFrom: p + 10 to: item size.
	^ self cleanName: ((rest copyUpTo: $() copyReplaceAll: (String with: Character space) with: '')
]

{ #category : 'parsing' }
MKSqlSchemaImporter >> parseTable: name body: body [
	| t |
	t := Dictionary new. t at: #name put: name; at: #columns put: OrderedCollection new; at: #pk put: OrderedCollection new; at: #fks put: OrderedCollection new.
	(self splitTopLevel: body) do: [:item | | lower words |
		lower := item asLowercase.
		words := item findTokens: (' ', (String with: Character tab with: Character cr with: Character lf)).
		(lower beginsWith: 'primary key') | ((lower beginsWith: 'constraint') and: [ lower includesSubstring: 'primary key' ])
			ifTrue: [ (t at: #pk) addAll: (self columnsInParens: (item copyFrom: (lower indexOfSubCollection: 'primary key') to: item size)) ]
			ifFalse: [
				((lower beginsWith: 'foreign key') | ((lower beginsWith: 'constraint') and: [ lower includesSubstring: 'foreign key' ]))
					ifTrue: [ (t at: #fks) add: (Dictionary new at: #cols put: (self columnsInParens: (item copyFrom: (lower indexOfSubCollection: 'foreign key') to: item size)); at: #table put: (self referencedTable: item); yourself) ]
					ifFalse: [
						((lower beginsWith: 'unique') | (lower beginsWith: 'check') | (lower beginsWith: 'index') | (lower beginsWith: 'constraint'))
							ifTrue: [ ]
							ifFalse: [ | col |
								col := Dictionary new. col at: #name put: (self cleanName: words first); at: #computed put: (words size > 1 and: [ words second asLowercase = 'as' ]).
								(lower includesSubstring: 'primary key') ifTrue: [ (t at: #pk) add: (col at: #name) ].
								(lower includesSubstring: 'references') ifTrue: [ (t at: #fks) add: (Dictionary new at: #cols put: { col at: #name }; at: #table put: (self referencedTable: item); yourself) ].
								(t at: #columns) add: col ] ] ] ].
	^ t
]

{ #category : 'mapping' }
MKSqlSchemaImporter >> isLink: t [
	| fkCols |
	fkCols := (t at: #fks) inject: Set new into: [:s :f | s addAll: (f at: #cols). s ].
	^ (t at: #fks) size >= 2 and: [ (t at: #pk) notEmpty and: [ (t at: #pk) allSatisfy: [:c | fkCols includes: c ] ] ]
]

{ #category : 'mapping' }
MKSqlSchemaImporter >> fkColumnsOf: t [
	^ (t at: #fks) inject: Set new into: [:s :f | s addAll: (f at: #cols). s ]
]

{ #category : 'mapping' }
MKSqlSchemaImporter >> attributesOf: t [
	"columns that are not foreign keys: id for primary key, derived for computed, else single"
	| fk |
	fk := self fkColumnsOf: t.
	^ ((t at: #columns) reject: [:c | fk includes: (c at: #name) ]) collect: [:c |
		{ c at: #name. ((t at: #pk) includes: (c at: #name)) ifTrue: [ #id ] ifFalse: [ (c at: #computed) ifTrue: [ #derived ] ifFalse: [ #single ] ] } ]
]

{ #category : 'mapping' }
MKSqlSchemaImporter >> mapTables: tables into: model [
	| known |
	known := (tables collect: [:t | t at: #name ]) asSet.
	tables do: [:t | (self isLink: t) ifFalse: [ model entity: (t at: #name) attributes: (self attributesOf: t) asArray ] ].
	tables do: [:t |
		(self isLink: t)
			ifTrue: [ | names cards flip |
				names := OrderedCollection new. cards := OrderedCollection new. flip := false.
				(t at: #fks) do: [:f | | inKey |
					(known includes: (f at: #table))
						ifTrue: [
							inKey := (f at: #cols) allSatisfy: [:c | (t at: #pk) includes: c ].
							names add: (f at: #table).
							inKey ifTrue: [ cards add: (flip ifTrue: [ 'N' ] ifFalse: [ 'M' ]). flip := true ] ifFalse: [ cards add: '1' ] ]
						ifFalse: [ model warnings add: 'table ', (t at: #name), ' references unknown table ', (f at: #table) printString ] ].
				names size >= 2
					ifTrue: [ model relationship: (t at: #name) between: names cardinalities: cards identifying: false attributes: (((self attributesOf: t) reject: [:a | (t at: #pk) includes: a first ]) collect: [:a | a first ]) asArray ]
					ifFalse: [ model warnings add: 'link table ', (t at: #name), ' skipped: fewer than 2 known references' ] ]
			ifFalse: [
				(t at: #fks) do: [:f |
					(known includes: (f at: #table))
						ifTrue: [ | col |
							col := (f at: #cols) first.
							model relationship: ((col endsWith: '_id') ifTrue: [ col allButLast: 3 ] ifFalse: [ col ]) between: { t at: #name. f at: #table } cardinalities: #('N' '1') identifying: false attributes: #() ]
						ifFalse: [ model warnings add: 'table ', (t at: #name), ' references unknown table ', (f at: #table) printString ] ] ] ].
	tables isEmpty ifTrue: [ model warnings add: 'no CREATE TABLE found' ]
]
