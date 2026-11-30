"
Tests for MK-Pipeline: the SQL importer (entities, link tables, foreign keys, attribute kinds, warnings), the model JSON round trip, captions, auto timing, the model from the user's ERDEntity shape, the video spec JSON round trip and building every scene without rendering.
"
Class {
	#name : 'MKPipelineTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'fixtures' }
MKPipelineTest >> ddl [
	"the create-table part of examples/tsql/corrected.sql"
	^ 'create database tatabase;
	GO
	use tatabase;
	create table students(
	student_id int primary key,
	first_name varchar(60),
	last_name varchar(60),
	FullName AS (first_name + last_name),
	date_of_birth date
	);
	create table department(
	dep_id int primary key
	);
	create table instructors(
	instructor_id int primary key,
	first_name varchar(60),
	last_name varchar(60),
	FullName AS (first_name + last_name),
	dep_id int foreign key references department(dep_id)
	);
	create table course(
	c_id int primary key,
	Title NVARCHAR(150) NOT NULL,
	CreditHours INT NOT NULL
	);
	create table result(
	result_id int primary key,
	grad nvarchar(20)
	);
	create table enrollment(
	c_id int foreign key references course(c_id),
	student_id int foreign key references students(student_id),
	result_id int foreign key references result(result_id),
	primary key (c_id, student_id)
	);
	' 
]

{ #category : 'tests' }
MKPipelineTest >> testSqlImportEntities [
	| model |
	model := MKErdModel fromSql: self ddl.
	self assert: model entityNames asArray equals: #('students' 'department' 'instructors' 'course' 'result').
	self assert: model relationships size equals: 2
]

{ #category : 'tests' }
MKPipelineTest >> testSqlImportLinkTableBecomesRelationship [
	| model r |
	model := MKErdModel fromSql: self ddl.
	r := model relationshipNamed: 'enrollment'.
	self assert: r notNil.
	self assert: (r at: 2) asArray equals: #('course' 'students' 'result').
	self assert: (r at: 3) asArray equals: #('M' 'N' '1').
	self assert: (model entityNamed: 'enrollment') isNil
]

{ #category : 'tests' }
MKPipelineTest >> testSqlImportForeignKeyBecomesRelationship [
	| model r |
	model := MKErdModel fromSql: self ddl.
	r := model relationshipNamed: 'dep'.
	self assert: r notNil.
	self assert: (r at: 2) asArray equals: #('instructors' 'department').
	self assert: (r at: 3) asArray equals: #('N' '1')
]

{ #category : 'tests' }
MKPipelineTest >> testSqlImportAttributeKinds [
	| model e |
	model := MKErdModel fromSql: self ddl.
	e := model entityNamed: 'students'.
	self assert: (model attributeSpecs: e) size equals: 5.
	self assert: ((model attributeSpecs: e) detect: [:a | a first = 'student_id' ]) second equals: #id.
	self assert: ((model attributeSpecs: e) detect: [:a | a first = 'FullName' ]) second equals: #derived.
	self assert: ((model attributeSpecs: e) detect: [:a | a first = 'first_name' ]) second equals: #single
]

{ #category : 'tests' }
MKPipelineTest >> testSqlImportSkipsCommentsAndUnknownTables [
	| model |
	model := MKErdModel fromSql: '-- a comment
	create table a(id int primary key, b_id int foreign key references b(id));
	/* block
	comment */'.
	self assert: model entityNames asArray equals: #('a').
	self assert: model relationships isEmpty.
	self assert: (model warnings anySatisfy: [:w | w includesSubstring: 'unknown table' ])
]

{ #category : 'tests' }
MKPipelineTest >> testModelJsonRoundTrip [
	| model d back |
	model := MKErdModel fromSql: self ddl.
	d := model asDictionary.
	back := MKErdModel fromDictionary: (STON fromString: (STON toJsonString: d)).
	self assert: back asDictionary printString equals: d printString
]

{ #category : 'tests' }
MKPipelineTest >> testCaptions [
	| model c |
	model := MKErdModel fromSql: self ddl.
	c := model captionForEntity: 'students'.
	self assert: (c includesSubstring: 'students: 5 attributes').
	self assert: (c includesSubstring: 'key student_id').
	self assert: (c includesSubstring: 'derived FullName').
	self assert: ((model captionForRelationship: 'enrollment') includesSubstring: 'enrollment')
]

{ #category : 'tests' }
MKPipelineTest >> testSummary [
	| model |
	model := MKErdModel fromSql: self ddl.
	self assert: (model summary includesSubstring: '5 entities, 2 relationships')
]

{ #category : 'tests' }
MKPipelineTest >> testAutoTiming [
	self assert: (MKAutoTiming readSeconds: 'short') >= 2.5.
	self assert: (MKAutoTiming readSeconds: (String new: 200 withAll: $x)) > 15.
	self assert: (MKAutoTiming gapForNodes: 2) <= 0.3.
	self assert: (MKAutoTiming gapForNodes: 200) >= 0.08.
	self assert: (MKAutoTiming gapForNodes: 30) < (MKAutoTiming gapForNodes: 20)
]

{ #category : 'tests' }
MKPipelineTest >> testFromErdEntities [
	| b a model r |
	b := MKFakeErdEntity new name: 'Course'; yourself.
	a := MKFakeErdEntity new
		name: 'Student';
		attributes: { OrderedDictionary new at: #name put: 'sid'; at: #type put: #id; at: #subs put: #(); yourself. OrderedDictionary new at: #name put: 'name'; at: #type put: #single; at: #subs put: #(); yourself };
		relationships: { OrderedDictionary new at: #target put: b; at: #relation put: 'takes'; at: #cardinality put: 'N:M'; at: #isIdentifying put: false; at: #relAttributes put: #(); yourself };
		yourself.
	model := MKErdModel fromErdEntities: { a. b }.
	self assert: model entityNames asArray equals: #('Student' 'Course').
	r := model relationshipNamed: 'takes'.
	self assert: (r at: 2) asArray equals: #('Student' 'Course').
	self assert: (r at: 3) asArray equals: #('N' 'M')
]

{ #category : 'tests' }
MKPipelineTest >> tempDir [
	^ (FileLocator temp / ('mkpipe-', (100000 atRandom) printString)) ensureCreateDirectory
]

{ #category : 'tests' }
MKPipelineTest >> specOn: dir [
	| spec |
	spec := MKVideoSpec forErd: (MKErdModel fromSql: self ddl).
	spec layout: #native.
	spec basePositionsPath: (dir / 'pos.json') fullName.
	spec pinnedPositionsPath: (dir / 'pos_pinned.json') fullName.
	spec outputPath: (dir / 'out.mp4') fullName.
	^ spec
]

{ #category : 'tests' }
MKPipelineTest >> testSpecJsonRoundTrip [
	| dir spec back |
	dir := self tempDir.
	spec := self specOn: dir.
	spec writeTo: (dir / 'spec.json') fullName.
	back := MKVideoSpec readFrom: (dir / 'spec.json') fullName.
	self assert: back scenes size equals: spec scenes size.
	self assert: back model entityNames asArray equals: spec model entityNames asArray.
	self assert: back describe equals: spec describe.
self assert: back layout equals: spec layout.
self assert: back scenes size equals: 6.
self assert: ((back scenes at: 3) at: 'nodes') asArray equals: #('dep').
self assert: ((((back scenes at: 4) at: 'moves') first) at: 'by') asArray equals: #(140 -30).
	self assert: back basePositionsPath equals: spec basePositionsPath
]

{ #category : 'tests' }
MKPipelineTest >> testSpecRejectsForeignFile [
	self should: [ MKVideoSpec fromDictionary: (OrderedDictionary new at: 'format' put: 'something-else'; yourself) ] raise: Error
]

{ #category : 'tests' }
MKPipelineTest >> testScenesBuildWithoutRendering [
	| dir spec tls |
	dir := self tempDir.
	spec := self specOn: dir.
	tls := spec timelines.
	self assert: tls size equals: spec scenes size.
	tls do: [:t | self assert: t seconds > 0 ].
	self assert: (dir / 'pos.json') asFileReference exists.
	self assert: (dir / 'pos_pinned.json') asFileReference exists
]

{ #category : 'tests' }
MKPipelineTest >> testSceneKindLookupAndOverride [
	| dir spec d |
	dir := self tempDir.
	spec := self specOn: dir.
	d := OrderedDictionary new at: 'kind' put: 'title'; at: 'text' put: 'Hello'; at: 'seconds' put: 7; yourself.
	self assert: ((spec templateFor: d) plannedSeconds) equals: 7.
	self should: [ spec templateFor: (OrderedDictionary new at: 'kind' put: 'nonsense'; yourself) ] raise: Error
]

{ #category : 'tests' }
MKPipelineTest >> testPinnedLinesComeFromTheFile [
	| dir spec t lines |
	dir := self tempDir.
	spec := self specOn: dir.
	spec timelines.
	t := (spec templateFor: (OrderedDictionary new at: 'kind' put: 'erdPinned'; yourself)) build.
	self assert: t seconds > 0.
	lines := (spec templateFor: (OrderedDictionary new at: 'kind' put: 'erdPinned'; yourself)) lines.
	self assert: (lines anySatisfy: [:l | l includesSubstring: 'pinned": true' ]).
	self assert: (lines anySatisfy: [:l | l includesSubstring: 'more nodes' ])
]

{ #category : 'tests generic' }
MKPipelineTest >> sqlLines [
	^ #('create table a(' 'x int primary key' ');' '' 'create table b(' 'y int' ');' '' '-- end' 'select 1')
]

{ #category : 'tests generic' }
MKPipelineTest >> genericSpec [
	^ MKVideoSpec forScenes: {
		OrderedDictionary new at: 'kind' put: 'title'; at: 'text' put: 'T'; yourself.
		OrderedDictionary new at: 'kind' put: 'diff'; at: 'old' put: #('a'); at: 'new' put: #('b'); at: 'heading' put: 'Diff'; yourself.
		OrderedDictionary new at: 'kind' put: 'table'; at: 'rows' put: #(#('h' 'k') #(1 2)); yourself.
		OrderedDictionary new at: 'kind' put: 'flow'; at: 'flows' put: { OrderedDictionary new at: 'nodes' put: #(#('a' 'A' 'box') #('b' 'B' 'box')); at: 'edges' put: #(#('a' 'b' 'x')); yourself }; yourself.
		OrderedDictionary new at: 'kind' put: 'terminal'; at: 'code' put: #('$ ls' 'ok'); yourself.
		OrderedDictionary new at: 'kind' put: 'codeTour'; at: 'code' put: self sqlLines; at: 'steps' put: { OrderedDictionary new at: 'lines' put: (OrderedDictionary new at: 'block' put: 'b'; yourself); at: 'say' put: 'say'; at: 'hold' put: 1; yourself }; yourself.
		OrderedDictionary new at: 'kind' put: 'outro'; yourself }
]

{ #category : 'tests generic' }
MKPipelineTest >> testGenericScenesBuildWithoutModel [
	| spec tls |
	spec := self genericSpec.
	self assert: spec model isNil.
	tls := spec timelines.
	self assert: tls size equals: 7.
	tls do: [:t | self assert: t seconds > 0 ].
	self assert: (spec describe includesSubstring: '7 scenes')
]

{ #category : 'tests generic' }
MKPipelineTest >> testKindsAreRegistered [
	#(#codeTour #diff #flow #table #terminal #title #outro) do: [:k | self assert: (MKSceneTemplate forKind: k) notNil ]
]

{ #category : 'tests generic' }
MKPipelineTest >> testSelectionByBlockFindAndFrom [
	| t lines |
	t := (self genericSpec templateFor: (self genericSpec scenes at: 6)).
	lines := self sqlLines.
	self assert: (t selection: (OrderedDictionary new at: 'block' put: 'b'; yourself) in: lines) equals: #(5 6 7).
	self assert: (t selection: (OrderedDictionary new at: 'find' put: 'y int'; yourself) in: lines) equals: #(6).
	self assert: (t selection: (OrderedDictionary new at: 'from' put: 'select'; at: 'toEnd' put: true; yourself) in: lines) equals: #(10).
	self assert: (t selection: #(1 3) in: lines) equals: #(1 3).
	self should: [ t lineRef: 'nothing like this' in: lines ] raise: Error
]

{ #category : 'tests generic' }
MKPipelineTest >> testSourceCutDropsTrailingBlankLines [
	| spec d t |
	spec := MKVideoSpec forScenes: #().
	t := MKCodeTourTemplate spec: spec scene: (OrderedDictionary new at: 'code' put: self sqlLines; at: 'from' put: 'create table a'; at: 'until' put: 'create table b'; yourself).
	self assert: t sourceLines equals: #('create table a(' 'x int primary key' ');')
]

{ #category : 'tests generic' }
MKPipelineTest >> testArabicTextIsDetected [
	| t |
	t := MKTitleTemplate spec: (MKVideoSpec forScenes: #()) scene: Dictionary new.
	self assert: (t hasArabic: 'خطأ').
	self deny: (t hasArabic: 'error')
]

{ #category : 'tests generic' }
MKPipelineTest >> testUnknownColourIsAnError [
	| t |
	t := MKTitleTemplate spec: (MKVideoSpec forScenes: #()) scene: Dictionary new.
	self should: [ t colorNamed: 'mauve' ] raise: Error.
	self assert: (t colorNamed: #(1 0 0)) equals: (Color r: 1 g: 0 b: 0)
]

{ #category : 'tests generic' }
MKPipelineTest >> testModelFreeSpecRoundTripKeepsSizeAndPaths [
	| dir spec back |
	dir := self tempDir.
	spec := self genericSpec.
	spec width: 1280; height: 720; fps: 24.
	spec writeTo: (dir / 'g.json') fullName.
	back := MKVideoSpec readFrom: (dir / 'g.json') fullName.
	self assert: back model isNil.
	self assert: back width equals: 1280.
	self assert: back fps equals: 24.
	self assert: back scenes size equals: 7.
	self assert: (back resolvePath: 'x.sql') equals: (dir / 'x.sql') fullName.
	self assert: (back resolvePath: '/abs/x.sql') equals: '/abs/x.sql'
]
