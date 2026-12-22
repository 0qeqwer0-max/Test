"
Tests for the topic tree: the tidy layout (leaves in order, parents centred over their children, one depth per level, the whole tree centred on its anchor), the staged reveal (by depth or by explicit groups) and the tree scene kind reading a nested node list from a spec.
"
Class {
	#name : 'MKTopicTreeTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MKTopicTreeTest >> sample [
	"one root, three children, two grandchildren under the first child"
	^ { { 'r'. 'Root'. {
		{ 'a'. 'Alpha'. { { 'a1'. 'Alpha one' }. { 'a2'. 'Alpha two' } } }.
		{ 'b'. 'Beta' }.
		{ 'c'. 'Gamma' } } } }
]

{ #category : 'helpers' }
MKTopicTreeTest >> tree [
	^ (MKTopicTreeVisual on: MKTimeline new) nodes: self sample; at: 960 @ 200; size: 24; dx: 40; dy: 120; start: 0.5; gap: 0.4; yourself
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testLeavesAreOrderedLeftToRight [
	| v p |
	v := self tree. v build. p := v points.
	self assert: (p at: 'a1') x < (p at: 'a2') x.
	self assert: (p at: 'a2') x < (p at: 'b') x.
	self assert: (p at: 'b') x < (p at: 'c') x
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testParentIsCentredOverItsChildren [
	| v p |
	v := self tree. v build. p := v points.
	self assert: (((p at: 'a') x - (((p at: 'a1') x + (p at: 'a2') x) / 2)) abs < 0.001).
	self assert: (((p at: 'r') x - (((p at: 'a') x + (p at: 'c') x) / 2)) abs < 0.001)
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testOneDepthPerLevel [
	| v p |
	v := self tree. v build. p := v points.
	self assert: ((p at: 'r') y - 200) abs < 0.001.
	self assert: (((p at: 'a') y - (p at: 'r') y) - 120) abs < 0.001.
	self assert: (((p at: 'a1') y - (p at: 'a') y) - 120) abs < 0.001
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testTreeIsCentredOnItsAnchor [
	"the boxes, not their centres: the widest label at either edge still fits the frame"
	| v p left right |
	v := self tree. v build. p := v points.
	left := (p keys collect: [:k | (p at: k) x - ((v sizeOf: k) x / 2) ]) min.
	right := (p keys collect: [:k | (p at: k) x + ((v sizeOf: k) x / 2) ]) max.
	self assert: ((((left + right) / 2) - 960) abs < 0.001)
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testLongLabelGetsAWiderBox [
	| v wide narrow |
	v := (MKTopicTreeVisual on: MKTimeline new) nodes: { { 'r'. 'Root'. { { 'x'. 'short' }. { 'y'. 'a much longer label here' } } } }; at: 960 @ 200; size: 24; yourself.
	v build.
	wide := v sizeOf: 'y'. narrow := v sizeOf: 'x'.
	self assert: wide x > narrow x
]

{ #category : 'tests reveal' }
MKTopicTreeTest >> testRevealRunsByDepth [
	| v |
	v := self tree.
	self assert: ((v timeOf: 'r') - 0.5) abs < 0.001.
	self assert: ((v timeOf: 'a') - 0.9) abs < 0.001.
	self assert: ((v timeOf: 'a1') - 1.3) abs < 0.001
]

{ #category : 'tests reveal' }
MKTopicTreeTest >> testGroupsSetExplicitTimes [
	| v |
	v := self tree.
	v groups: { OrderedDictionary new at: 'ids' put: #('r'); at: 'at' put: 1.0; yourself. OrderedDictionary new at: 'ids' put: #('a' 'b' 'c'); at: 'at' put: 2.5; yourself }.
	self assert: ((v timeOf: 'r') - 1.0) abs < 0.001.
	self assert: ((v timeOf: 'b') - 2.5) abs < 0.001
]

{ #category : 'tests scene' }
MKTopicTreeTest >> testSceneBuildsFromSpec [
	| spec scene tpl |
	scene := OrderedDictionary new
		at: 'kind' put: 'tree';
		at: 'nodes' put: self sample;
		at: 'size' put: 24;
		at: 'groups' put: { OrderedDictionary new at: 'ids' put: #('r'); at: 'at' put: 0.5; yourself.
			OrderedDictionary new at: 'ids' put: #('a' 'b' 'c'); at: 'at' put: 2.0; yourself };
		at: 'captions' put: { OrderedDictionary new at: 'text' put: 'شجرة الموضوعات'; at: 'from' put: 0.2; at: 'to' put: 3.0; yourself };
		yourself.
	spec := MKVideoSpec forScenes: { scene }.
	tpl := spec templateFor: scene.
	self assert: tpl plannedSeconds >= 3.2.
	self assert: tpl build notNil
]

{ #category : 'tests validator' }
MKTopicTreeTest >> testValidatorAcceptsATree [
	| dir spec scene v |
	scene := OrderedDictionary new at: 'kind' put: 'tree'; at: 'nodes' put: self sample; yourself.
	dir := (FileLocator temp / ('mktree-', (100000 atRandom) printString)) ensureCreateDirectory.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self assert: v isValid
]

{ #category : 'tests validator' }
MKTopicTreeTest >> testValidatorRejectsDuplicateIds [
	| dir spec scene v |
	scene := OrderedDictionary new at: 'kind' put: 'tree';
		at: 'nodes' put: { { 'r'. 'Root'. { { 'r'. 'Again' } } } }; yourself.
	dir := (FileLocator temp / ('mktree-', (100000 atRandom) printString)) ensureCreateDirectory.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'duplicate')
]

{ #category : 'tests validator' }
MKTopicTreeTest >> testValidatorRejectsAGroupIdThatIsNotInTheTree [
	| dir spec scene v |
	scene := OrderedDictionary new at: 'kind' put: 'tree'; at: 'nodes' put: self sample;
		at: 'groups' put: { OrderedDictionary new at: 'ids' put: #('zz'); at: 'at' put: 1; yourself }; yourself.
	dir := (FileLocator temp / ('mktree-', (100000 atRandom) printString)) ensureCreateDirectory.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'zz')
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testDirectionRightPutsLevelsAcross [
	"a tall poster instead of a wide strip: depth runs to the right, siblings run down"
	| v p |
	v := self tree. v direction: 'right'. v at: 300 @ 900. v build. p := v points.
	self assert: (p at: 'r') x < (p at: 'a') x.
	self assert: (p at: 'a') x < (p at: 'a1') x.
	self assert: (p at: 'a1') y < (p at: 'a2') y.
	self assert: (((p at: 'a1') x) - ((p at: 'a2') x)) abs < 0.001
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testExtentCoversEveryBox [
	| v e |
	v := self tree. v build. e := v extent.
	v points keysAndValuesDo: [:k :p | | sz |
		sz := v sizeOf: k.
		self assert: (e origin x <= (p x - (sz x / 2))).
		self assert: (e origin y <= (p y - (sz y / 2))).
		self assert: ((p x + (sz x / 2)) <= (e corner x)).
		self assert: ((p y + (sz y / 2)) <= (e corner y)) ]
]

{ #category : 'tests still' }
MKTopicTreeTest >> testRenderStillWritesPngAtSpecSize [
	| spec png bytes w h |
	spec := MKVideoSpec new.
	spec width: 320.
	spec height: 240.
	spec scenes: { Dictionary new
		at: 'kind' put: 'tree';
		at: 'nodes' put: { { 'r'. 'Root' } };
		yourself }.
	self assert: spec stillPath equals: 'erd_video.png'.
	png := '/tmp/mk_still_test.png'.
	png asFileReference ensureDelete.
	spec renderStill: png.
	bytes := png asFileReference binaryReadStreamDo: [ :s | s upToEnd ].
	self assert: (bytes copyFrom: 1 to: 8) equals: #[137 80 78 71 13 10 26 10].
	w := (bytes copyFrom: 17 to: 20) inject: 0 into: [ :a :b | a * 256 + b ].
	h := (bytes copyFrom: 21 to: 24) inject: 0 into: [ :a :b | a * 256 + b ].
	self assert: w equals: 320.
	self assert: h equals: 240.
	png asFileReference ensureDelete
]

{ #category : 'tests layout' }
MKTopicTreeTest >> testDuplicateNodeIdIsRejected [
	| v |
	v := (MKTopicTreeVisual on: MKTimeline new) nodes: { { 'r'. 'Root'. { { 'a'. 'Alpha'. { { 'x'. 'One' } } }. { 'b'. 'Beta'. { { 'x'. 'Two' } } } } } }.
	self should: [ v build ] raise: Error
]
