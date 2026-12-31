"
SUnit tests for the layout layer (MKLayoutResult, MKGraphvizLayout plain parsing and conversion, MKLayoutEngine fallback, MKPositionsFile) and for MKErdVisual and the headless parts of MKLayoutEditor.
"
Class {
	#name : 'MKLayoutEngineTest',
	#superclass : 'TestCase',
	#category : 'MK-Extras-Tests',
	#package : 'MK-Extras-Tests'
}

{ #category : 'tests' }
MKLayoutEngineTest >> plainText [
	^ 'graph 1 4 3', (String with: Character lf), 'node a 1 2 1 0.5 a solid box black lightgrey', (String with: Character lf), 'node "b c" 3 1 1 0.5 "b c" solid box black lightgrey', (String with: Character lf), 'edge a "b c" 2 1.5 2 2.5 1 solid black', (String with: Character lf), 'stop'.
]

{ #category : 'tests' }
MKLayoutEngineTest >> smallModel [
	^ { { { 'Student'. { { 'sid'. #id }. 'name' } }. { 'Course Unit'. { { 'cid'. #id }. { 'Total'. #derived } } }. { 'Dep'. { 'd' } . #weak } }. { { 'takes'. { 'Student'. 'Course Unit' }. { 'N'. 'M' } }. { 'has dep'. { 'Student'. 'Dep' }. { '1'. 'N' }. true } } }
]

{ #category : 'tests' }
MKLayoutEngineTest >> testParsePlainConvertsInchesAndFlipsY [
	| r |
	r := MKGraphvizLayout parsePlain: self plainText.
	self assert: r size equals: 2.
	self assert: (r at: 'a') equals: 72 @ ((3 - 2) * 72).
	self assert: (r at: 'b c') equals: 216 @ ((3 - 1) * 72).
	self assert: (r sizeOf: 'a') equals: 72 @ 36.
	self assert: (r routeFrom: 'a' to: 'b c') size equals: 2.
	self assert: (r routeFrom: 'a' to: 'b c') first equals: 108 @ 72
]

{ #category : 'tests' }
MKLayoutEngineTest >> testParsePlainKeepsQuotedNamesWithSpaces [
	self assert: (MKGraphvizLayout tokensOf: 'node "b c" 3 1') asArray equals: #('node' 'b c' '3' '1')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testParsePlainRejectsNonPlainText [
	self should: [ MKGraphvizLayout parsePlain: 'hello' ] raise: Error
]

{ #category : 'tests' }
MKLayoutEngineTest >> testFitScalesCentresIntoRectangle [
	| r f |
	r := MKLayoutResult new.
	r at: 'a' put: 0 @ 0 size: 100 @ 50. r at: 'b' put: 2000 @ 1000 size: 100 @ 50.
	f := r fittedTo: (0 @ 0 corner: 1000 @ 500).
	f ids do: [:id | | p s |
		p := f at: id. s := f sizeOf: id.
		self assert: p x - (s x / 2) >= -0.01. self assert: p x + (s x / 2) <= 1000.01.
		self assert: p y - (s y / 2) >= -0.01. self assert: p y + (s y / 2) <= 500.01 ].
	self assert: f scale < 1
]

{ #category : 'tests' }
MKLayoutEngineTest >> testSpreadApartRemovesOverlaps [
	| r |
	r := MKLayoutResult new.
	1 to: 6 do: [:i | r at: 'n', i printString put: (i * 5) @ (i * 3) size: 100 @ 50 ].
	r spreadApartBy: 10.
	r ids do: [:a | r ids do: [:b | a < b ifTrue: [ | pa pb |
		pa := r at: a. pb := r at: b.
		self assert: ((pa x - pb x) abs >= 100) | ((pa y - pb y) abs >= 50) ] ] ]
]

{ #category : 'tests' }
MKLayoutEngineTest >> testNativeLayoutIsCompleteAndDeterministic [
	| a b ids es |
	ids := #('a' 'b' 'c' 'd'). es := #(#('a' 'b') #('b' 'c') #('c' 'd')).
	a := MKLayoutEngine native layoutIds: ids edges: es sizes: Dictionary new.
	b := MKLayoutEngine native layoutIds: ids edges: es sizes: Dictionary new.
	self assert: a size equals: 4.
	ids do: [:i | self assert: (a at: i) equals: (b at: i) ].
	self deny: a usedFallback
]

{ #category : 'tests' }
MKLayoutEngineTest >> testMissingGraphvizProgramFallsBackToNative [
	| r |
	r := (MKLayoutEngine strategy: #mkNoSuchProgram) layoutIds: #('a' 'b') edges: #(#('a' 'b')) sizes: Dictionary new.
	self assert: r usedFallback.
	self assert: r size equals: 2.
	self assert: (r warning includesSubstring: 'native')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testGraphvizFdpRunsWhenInstalled [
	| r |
	(MKGraphvizLayout isAvailable: #fdp) ifFalse: [ ^ self skip: 'Graphviz not installed' ].
	r := MKLayoutEngine fdp layoutIds: #('a' 'b' 'c') edges: #(#('a' 'b') #('b' 'c')) sizes: Dictionary new.
	self deny: r usedFallback.
	self assert: r size equals: 3.
	self assert: r name equals: 'fdp' 
]

{ #category : 'tests' }
MKLayoutEngineTest >> testDotSourceQuotesIdsAndWritesLengths [
	| g s |
	g := (MKGraphvizLayout engine: #sfdp) ids: #('A b' 'c'); edges: { { 'A b'. 'c'. 144 } }; sizes: (Dictionary new at: 'A b' put: 144 @ 72; yourself); yourself.
	s := g dotSource.
	self assert: (s includesSubstring: '"A b" [width=2.0 height=1.0]').
	self assert: (s includesSubstring: '"A b" -- "c" [len=2.0]')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testDotWithPositionsNegatesYAndNeedsEveryNode [
	| g r s |
	g := (MKGraphvizLayout engine: #neato) ids: #('a' 'b'); edges: #(#('a' 'b')); sizes: Dictionary new; yourself.
	r := MKLayoutResult new. r at: 'a' put: 10 @ 20 size: 72 @ 36.
	self should: [ g dotWithPositions: r ] raise: Error.
	r at: 'b' put: 30.55 @ -5 size: 72 @ 36.
	s := g dotWithPositions: r.
	self assert: (s includesSubstring: 'pos="10.0,-20.0!"').
	self assert: (s includesSubstring: 'pos="30.6,5.0!"')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testPositionsFileRoundTripsAndKeepsPins [
	| r f g |
	r := MKLayoutResult new. r at: 'a' put: 100.5 @ 200 size: 80 @ 40. r at: 'b c' put: 5 @ 6 size: 80 @ 40.
	f := MKPositionsFile fromResult: r canvas: (0 @ 0 corner: 1920 @ 1080).
	f move: 'a' to: 101 @ 201.
	g := MKPositionsFile fromJson: f json.
	self assert: (g positionOf: 'a') equals: 101 @ 201.
	self assert: (g positionOf: 'b c') equals: 5 @ 6.
	self assert: (g isPinned: 'a'). self deny: (g isPinned: 'b c').
	self assert: g canvas equals: (0 @ 0 corner: 1920 @ 1080).
	self assert: (f json includesSubstring: '"yAxis" : "down"')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testPositionsFileRejectsBadFiles [
	| r f json |
	r := MKLayoutResult new. r at: 'a' put: 1 @ 2 size: 10 @ 10.
	f := MKPositionsFile fromResult: r canvas: (0 @ 0 corner: 100 @ 100).
	json := f json.
	self should: [ MKPositionsFile fromJson: (json copyReplaceAll: '"down"' with: '"up"') ] raise: Error.
	self should: [ MKPositionsFile fromJson: (json copyReplaceAll: '"version" : 1' with: '"version" : 2') ] raise: Error.
	self should: [ MKPositionsFile fromJson: '[1,2]' ] raise: Error.
	self should: [ MKPositionsFile fromJson: (json copyReplaceAll: '"x" : 1.0' with: '"x" : "q"') ] raise: Error
]

{ #category : 'tests' }
MKLayoutEngineTest >> testPositionsFileMergeFillsMissingNodesNeverPartial [
	| auto f m |
	auto := MKLayoutResult new. auto at: 'a' put: 1 @ 1 size: 10 @ 10. auto at: 'b' put: 2 @ 2 size: 10 @ 10.
	f := MKPositionsFile fromResult: (MKLayoutResult new at: 'a' put: 50 @ 60 size: 10 @ 10; yourself) canvas: (0 @ 0 corner: 100 @ 100).
	self assert: (f missingFrom: #('a' 'b')) asArray equals: #('b').
	m := f mergedWith: auto ids: #('a' 'b').
	self assert: (m at: 'a') equals: 50 @ 60.
	self assert: (m at: 'b') equals: 2 @ 2.
	self assert: (m warning includesSubstring: '1 node')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testErdIdsAreSafeAndLabelsKeepSpaces [
	| v |
	v := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0.
	v build.
	v nodes do: [:n | self assert: (n id allSatisfy: [:c | c isAlphaNumeric or: [ c = $_ ] ]) ].
	self assert: (v nodes anySatisfy: [:n | n label = 'Course Unit' ]).
	self assert: (v nodes collect: [:n | n id ]) asSet size equals: v nodes size
]

{ #category : 'tests' }
MKLayoutEngineTest >> testErdKindsAndStyles [
	| v |
	v := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0.
	v build.
	self assert: (v nodes detect: [:n | n label = 'Dep' ]) isWeak.
	self assert: (v nodes detect: [:n | n label = 'has dep' ]) style equals: #identifying.
	self assert: (v nodes detect: [:n | n label = 'takes' ]) style equals: #plain.
	self assert: (v nodes detect: [:n | n label = 'sid' ]) style equals: #id.
	self assert: (v nodes detect: [:n | n label = 'Total' ]) style equals: #derived.
	self assert: v edgeList size equals: (v nodes count: [:n | n owner notNil ]) + 4
]

{ #category : 'tests' }
MKLayoutEngineTest >> testErdUnknownEntityNamesTheRelationship [
	| v |
	v := (MKErdVisual on: MKTimeline new) entities: { { 'A'. #() } }; relationships: { { 'r'. { 'A'. 'Zed' } } }; layout: #native.
	self should: [ v build ] raise: Error.
	[ v build ] on: Error do: [:e | self assert: (e messageText includesSubstring: 'Zed') ]
]

{ #category : 'tests' }
MKLayoutEngineTest >> testErdPositionsFileWinsAndIsSavedAndReused [
	| v f path v2 |
	path := (FileLocator temp / 'mk_erd_test_pos.json') fullName.
	v := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0; savePositionsTo: path.
	v build.
	f := MKPositionsFile readFrom: path.
	self assert: f result size equals: v nodes size.
	f move: 'E_Student' to: 123 @ 456.
	v2 := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0; positions: f.
	v2 build.
	self assert: (v2 layoutResult at: 'E_Student') equals: 123 @ 456.
	self assert: v2 layoutResult warning isEmpty.
	path asFileReference ensureDelete
]

{ #category : 'tests' }
MKLayoutEngineTest >> testErdPartialPositionsFileFallsBackForMissingNodes [
	| v f |
	f := MKPositionsFile fromResult: (MKLayoutResult new at: 'E_Student' put: 300 @ 300 size: 100 @ 50; yourself) canvas: (0 @ 0 corner: 1920 @ 1080).
	v := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0; positions: f.
	v build.
	self assert: (v layoutResult at: 'E_Student') equals: 300 @ 300.
	self assert: v layoutResult size equals: v nodes size.
	self assert: (v layoutResult warning includesSubstring: 'lacks')
]

{ #category : 'tests' }
MKLayoutEngineTest >> testEditorDragSaveResetHeadless [
	| v ed c s ev f path |
	(Smalltalk includesKey: #RSCanvas) ifFalse: [ ^ self skip: 'Roassal not loaded' ].
	path := (FileLocator temp / 'mk_editor_test_pos.json') fullName.
	v := (MKErdVisual on: MKTimeline new) entities: self smallModel first; relationships: self smallModel last; layout: #native; gap: 0.
	v build.
	ed := MKLayoutEditor forErd: v path: path.
	c := ed buildCanvas.
	s := ed shapes at: 'E_Student'.
	self assert: s position equals: (v layoutResult at: 'E_Student').
	ev := (Smalltalk at: #RSMouseDragging) new. ev canvas: c; shape: s; step: 30 @ 20; position: s position.
	s announce: ev.
	self assert: ed movedIds equals: #('E_Student').
	f := ed saveNow.
	self assert: (MKPositionsFile readFrom: path) result size equals: v nodes size.
	self assert: ((MKPositionsFile readFrom: path) isPinned: 'E_Student').
	ed resetNow.
	self assert: s position equals: (v layoutResult at: 'E_Student').
	path asFileReference ensureDelete
]
