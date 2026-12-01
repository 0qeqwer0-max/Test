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

{ #category : 'tests validator' }
MKPipelineTest >> validateScenes: scenes [
	| dir spec |
	dir := self tempDir.
	spec := MKVideoSpec forScenes: scenes.
	spec writeTo: (dir / 's.json') fullName.
	^ MKSpecValidator validateFile: (dir / 's.json') fullName
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorAcceptsAGoodSpec [
	| v |
	v := self validateScenes: self genericSpec scenes.
	self assert: v isValid.
	self assert: v totalSeconds > 0.
	self assert: v estimatedRenderSeconds > 0.
	self assert: (v report includesSubstring: 'errors')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorUnknownKindIsAnError [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'hologram'; yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'unknown kind').
	self assert: (v report includesSubstring: 'codeTour')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorMissingRequiredKey [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'diff'; at: 'old' put: #('a'); yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: '"new"')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorBadColourIsAnError [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'title'; at: 'texts' put: { OrderedDictionary new at: 'text' put: 'x'; at: 'color' put: 'mauve'; yourself }; yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'color')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorSelectorTokenMustMatch [
	| v step |
	step := OrderedDictionary new at: 'squiggle' put: (OrderedDictionary new at: 'line' put: 1; at: 'token' put: 'zzz'; at: 'message' put: 'm'; yourself); yourself.
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'steps' put: { step }; yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'zzz')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorMissingSourceFile [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'codeTour'; at: 'file' put: 'no_such_file_9x.sql'; yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'file not found')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorTableHighlightOutOfRange [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'table'; at: 'rows' put: #( #('h1' 'h2') #('a' 'b') ); at: 'highlight' put: #( #(3 1) ); yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'highlight')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorSecondsTooShortIsAWarning [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'seconds' put: 1; at: 'steps' put: { OrderedDictionary new at: 'lines' put: #(1); at: 'hold' put: 5; yourself. OrderedDictionary new at: 'lines' put: #(1); at: 'hold' put: 5; yourself. OrderedDictionary new at: 'lines' put: #(1); at: 'hold' put: 5; yourself }; yourself }.
	self assert: v isValid.
	self assert: (v warnings anySatisfy: [:w | (w at: 3) = 'seconds' ])
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorErdKindNeedsAModel [
	| v |
	v := self validateScenes: { OrderedDictionary new at: 'kind' put: 'erdHighlight'; at: 'nodes' put: #('students'); yourself }.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'model')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorBadJsonAndMissingSpecFile [
	| dir v |
	dir := self tempDir.
	(dir / 'bad.json') writeStreamDo: [:w | w nextPutAll: '{ not json' ].
	v := MKSpecValidator validateFile: (dir / 'bad.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'not parseable JSON/STON').
	v := MKSpecValidator validateFile: (dir / 'gone.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'not found')
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorMalformedFieldsDoNotAbortWholeFile [
	| v |
	v := self validateScenes: {
		Dictionary new at: 'kind' put: 'diff'; at: 'old' put: #('x'); at: 'new' put: nil; yourself.
		Dictionary new at: 'kind' put: 'flow'; at: 'flows' put: 42; yourself.
		Dictionary new at: 'kind' put: 'terminal'; at: 'file' put: false; yourself.
		Dictionary new at: 'kind' put: 'title'; at: 'texts' put: { Dictionary new at: 'text' put: 'x'; at: 'color' put: #(2 0 0); yourself }; yourself }.
	self deny: v isValid.
	#(1 2 3 4) do: [:i | self assert: (v errors anySatisfy: [:e | e second = i ]) ]
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorRejectsInvalidDimensionsAndTiming [
	| d v |
	d := self genericSpec asDictionary.
	d at: 'width' put: 'wide'; at: 'fps' put: -1.
	v := MKSpecValidator new validate: d; yourself.
	self deny: v isValid.
	v := self validateScenes: { Dictionary new at: 'kind' put: 'terminal'; at: 'code' put: #('ok'); at: 'seconds' put: 2; at: 'start' put: 3; at: 'speed' put: -1; yourself }.
	self deny: v isValid.
	self assert: v errors size >= 2
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorRtlAndPointsHaveFieldPaths [
	| v |
	v := self validateScenes: { Dictionary new at: 'kind' put: 'title'; at: 'texts' put: { Dictionary new at: 'text' put: ('مرحبا ', (String with: (Character value: 16r202E)), 'X'); at: 'at' put: #(9999 300); yourself }; yourself }.
	self assert: v isValid.
	self assert: (v warnings anySatisfy: [:w | (w last includesSubstring: 'RTL/LTR') ]).
	self assert: (v warnings anySatisfy: [:w | (w at: 3) = 'texts[1].at' ])
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorBadCutAndOutOfRangeLineAreErrors [
	| v |
	v := self validateScenes: {
		Dictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'from' put: 'missing'; yourself.
		Dictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'steps' put: { Dictionary new at: 'squiggle' put: (Dictionary new at: 'line' put: 99; at: 'token' put: 'x'; at: 'message' put: 'm'; yourself); yourself }; yourself }.
	self deny: v isValid.
	#(1 2) do: [:i | self assert: (v errors anySatisfy: [:e | e second = i ]) ]
]

{ #category : 'tests generic' }
MKPipelineTest >> testGenericLabelsStayFixedWithCodeTourCamera [
	| spec tl |
	spec := MKVideoSpec forScenes: { Dictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'heading' put: 'Heading'; at: 'steps' put: { Dictionary new at: 'lines' put: #(1); at: 'hold' put: 1; yourself }; yourself }.
	tl := spec timelines first.
	self assert: (tl paint receiver instVarNamed: 'hud') size equals: 1
]

{ #category : 'tests generic' }
MKPipelineTest >> testTitleAndOutroKeepCommonCaptions [
	| spec tls |
	spec := MKVideoSpec forScenes: {
		Dictionary new at: 'kind' put: 'title'; at: 'text' put: 'Title'; at: 'caption' put: 'Caption'; yourself.
		Dictionary new at: 'kind' put: 'outro'; at: 'text' put: 'End'; at: 'caption' put: 'Caption'; yourself }.
	tls := spec timelines.
	self assert: (tls first paint receiver instVarNamed: 'hud') size equals: 3.
	self assert: (tls second paint receiver instVarNamed: 'hud') size equals: 2
]

{ #category : 'tests render cache' }
MKPipelineTest >> testFrameMemoTracksChangingAndHeldKeys [
 | tl mob keys memo scene |
 tl := MKTimeline new. mob := MKMob new. tl add: mob.
 keys := MKKeys on: mob. keys keys: { { 0. #(0) }. { 1. #(1) }. { 4. #(1) } } kind: #opacity. tl play: keys at: 0.
 scene := tl sceneSeconds: 5. memo := MKSpecFrameMemo new scene: scene.
 self deny: (memo unchangedAt: 0.2).
 self deny: (memo unchangedAt: 0.3).
 self deny: (memo unchangedAt: 2).
 self assert: (memo unchangedAt: 3).
 self assert: (memo unchangedAt: 5)
]

{ #category : 'tests render cache' }
MKPipelineTest >> testFrameMemoDoesNotReuseUpdaterFrames [
 | tl mob memo |
 tl := MKTimeline new. mob := MKMob new. tl add: mob.
 (mob instVarNamed: 'ups') add: [:m :t | ].
 memo := MKSpecFrameMemo new scene: (tl sceneSeconds: 3).
 self deny: (memo unchangedAt: 1).
 self deny: (memo unchangedAt: 2)
]

{ #category : 'tests generic' }
MKPipelineTest >> testHeadingStaysFixedAcrossCameraMoves [
	"visual regression: the heading pixel bbox is identical at five times across a codeTour whose camera pans between steps"
	| spec sc job bboxOf b0 |
	spec := MKVideoSpec forScenes: { Dictionary new at: 'kind' put: 'codeTour'; at: 'heading' put: 'Fixed heading'; at: 'code' put: ((1 to: 24) collect: [:n | 'line ', n printString, ' value = ', n printString]); at: 'steps' put: { Dictionary new at: 'lines' put: #(3); at: 'hold' put: 1; yourself. Dictionary new at: 'lines' put: #(18); at: 'hold' put: 1; yourself. Dictionary new at: 'lines' put: #(8); at: 'hold' put: 1; yourself }; yourself }.
	sc := (spec templateFor: spec scenes first) build.
	job := MKSpecRenderJob new.
	bboxOf := [:u | | nc ba top left right bottom |
		nc := MKNCanvas width: 480 height: 270.
		job draw: sc on: nc fraction: u width: 480 height: 270.
		ba := ByteArray new: 480*270*4. LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: ba size.
		top := 68. bottom := -1. left := 481. right := -1.
		0 to: 67 do: [:y | 0 to: 479 do: [:x | | o b g r |
			o := (y*480+x)*4. b := ba at: o+1. g := ba at: o+2. r := ba at: o+3.
			(r > 200 and: [ (g between: 150 and: 230) and: [ b < 120 ] ]) ifTrue: [ top := top min: y. bottom := bottom max: y. left := left min: x. right := right max: x ] ] ].
		{ top. left. bottom. right } ].
	b0 := bboxOf value: 0.55.
	self assert: b0 first < 68.
	#(0.15 0.35 0.75 0.95) do: [:u | self assert: (bboxOf value: u) equals: b0 ]
]

{ #category : 'tests validator' }
MKPipelineTest >> testValidatorEstimateUsesSceneKinds [
	| v |
	v := self validateScenes: { Dictionary new at: 'kind' put: 'terminal'; at: 'code' put: #('ok'); at: 'seconds' put: 10; yourself }.
	self assert: v estimatedRenderSeconds equals: (5 + (200 * 44.4 / 1000)) rounded.
	v := self validateScenes: { Dictionary new at: 'kind' put: 'codeTour'; at: 'code' put: #('int x;'); at: 'seconds' put: 10; at: 'steps' put: #(); yourself }.
	self assert: v estimatedRenderSeconds > (5 + (200 * 44.4 / 1000)) rounded
]
