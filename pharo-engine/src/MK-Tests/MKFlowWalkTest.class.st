"
Tests for the execution-path walk over a flow diagram: the layout keeps the points of every edge, the walk lights each node and travels along the arrow it came by, per-step durations, the frame around a group of nodes, and the flow scene kind reading walk, say and badge from a spec.
"
Class {
	#name : 'MKFlowWalkTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'helpers' }
MKFlowWalkTest >> nodes [
	^ { { 'a'. 'A'. #box }. { 'b'. 'B'. #diamond }. { 'c'. 'C'. #box } }
]

{ #category : 'helpers' }
MKFlowWalkTest >> edges [
	^ { { 'a'. 'b' }. { 'b'. 'c' }. { 'c'. 'b'. 'back' } }
]

{ #category : 'helpers' }
MKFlowWalkTest >> flowOn: tl rankSep: rs frames: fs [
	^ MKDiagrams flowVisual: tl nodes: self nodes edges: self edges at: 500 @ 200 size: 30 start: 0 gap: 0.3 frames: fs rankSep: rs
]

{ #category : 'helpers' }
MKFlowWalkTest >> flowDictionary [
	^ OrderedDictionary new
		at: 'nodes' put: self nodes;
		at: 'edges' put: self edges;
		at: 'at' put: { 500. 200 };
		at: 'size' put: 30;
		at: 'start' put: 0;
		at: 'gap' put: 0.3;
		at: 'walkFrom' put: 1.5;
		at: 'walk' put: {
			OrderedDictionary new at: 'node' put: 'a'; at: 'say' put: 'بنبدأ من الأول'; at: 'badge' put: 'i = 1'; at: 'hold' put: 0.8; yourself.
			'b'. 'c' };
		yourself
]

{ #category : 'helpers' }
MKFlowWalkTest >> sceneDictionary [
	^ OrderedDictionary new
		at: 'kind' put: 'flow';
		at: 'flows' put: { self flowDictionary };
		yourself
]

{ #category : 'helpers' }
MKFlowWalkTest >> tempDir [
	^ (FileLocator temp / ('mkflowwalk-', (100000 atRandom) printString)) ensureCreateDirectory
]

{ #category : 'tests layout' }
MKFlowWalkTest >> testEdgePathsAreRecorded [
	| vis |
	vis := self flowOn: MKTimeline new rankSep: 90 frames: #().
	vis build.
	self assert: (vis edgePaths includesKey: 'a>b').
	self assert: (vis edgePaths includesKey: 'c>b').
	self assert: (vis edgePathFrom: 'a' to: 'b') size >= 2.
	self assert: (vis edgePathFrom: 'b' to: 'a') isNil
]

{ #category : 'tests layout' }
MKFlowWalkTest >> testRankSepShrinksTheDiagram [
	| a b lowA lowB |
	a := (self flowOn: MKTimeline new rankSep: 90 frames: #()) build.
	b := (self flowOn: MKTimeline new rankSep: 30 frames: #()) build.
	lowA := a values inject: 0 into: [:m :f | m max: f first y ].
	lowB := b values inject: 0 into: [:m :f | m max: f first y ].
	self assert: lowB < lowA
]

{ #category : 'tests layout' }
MKFlowWalkTest >> testFrameAddsABoxAndALabel [
	| tl1 tl2 |
	tl1 := MKTimeline new.
	(self flowOn: tl1 rankSep: 90 frames: #()) build.
	tl2 := MKTimeline new.
	(self flowOn: tl2 rankSep: 90 frames: { OrderedDictionary new at: 'label' put: 'inner loop'; at: 'nodes' put: #('b' 'c'); yourself }) build.
	"a frame is a box, the tab behind its label and the label itself"
	self assert: tl2 mobs size equals: (tl1 mobs size + 3)
]

{ #category : 'tests walk' }
MKFlowWalkTest >> testWalkDurationsSetTheEndTime [
	| vis info end |
	vis := self flowOn: MKTimeline new rankSep: 90 frames: #().
	info := vis build.
	end := MKDiagrams walk: MKTimeline new nodes: #('a' 'b' 'c') info: info from: 2.0 durations: #(0.5 0.7 0.3) paths: vis edgePaths.
	self assert: ((end - 3.5) abs < 0.001)
]

{ #category : 'tests walk' }
MKFlowWalkTest >> testWalkWithoutDurationsUsesTheGap [
	| vis info end |
	vis := self flowOn: MKTimeline new rankSep: 90 frames: #().
	info := vis build.
	end := MKDiagrams walk: MKTimeline new nodes: #('a' 'b') info: info from: 1.0 gap: 0.6.
	self assert: ((end - 2.2) abs < 0.001)
]

{ #category : 'tests walk' }
MKFlowWalkTest >> testWalkTravelsAlongTheArrow [
	"with the edge paths the walk adds a lit arrow and the dot that runs along it, so it draws far more than the rings alone"
	| rings walked tl1 tl2 vis1 vis2 info1 info2 |
	tl1 := MKTimeline new.
	vis1 := self flowOn: tl1 rankSep: 90 frames: #().
	info1 := vis1 build.
	MKDiagrams walk: tl1 nodes: #('a' 'b' 'c') info: info1 from: 1 gap: 0.6.
	tl2 := MKTimeline new.
	vis2 := self flowOn: tl2 rankSep: 90 frames: #().
	info2 := vis2 build.
	MKDiagrams walk: tl2 nodes: #('a' 'b' 'c') info: info2 from: 1 durations: #(0.6 0.6 0.6) paths: vis2 edgePaths.
	rings := tl1 mobs size.
	walked := tl2 mobs size.
	self assert: walked > (rings + 6)
]

{ #category : 'tests scene' }
MKFlowWalkTest >> testFlowSceneBuildsTheWalkAndLogsCaptions [
	| spec scene tpl |
	scene := self sceneDictionary.
	spec := MKVideoSpec forScenes: { scene }.
	tpl := spec templateFor: scene.
	tpl build.
	self assert: tpl captionLog size equals: 2.
	self assert: ((tpl captionLog first at: 1) - 1.5) abs < 0.001.
	self assert: ((tpl captionLog first at: 2) - 2.3) abs < 0.001.
	self assert: tpl plannedSeconds > (tpl captionLog last at: 2)
]

{ #category : 'tests scene' }
MKFlowWalkTest >> testFlowScenePlannedSecondsCoversTheWalk [
	| spec scene tpl auto |
	scene := self sceneDictionary.
	spec := MKVideoSpec forScenes: { scene }.
	tpl := spec templateFor: scene.
	auto := tpl plannedSeconds.
	self assert: auto > 3.0
]

{ #category : 'tests scene' }
MKFlowWalkTest >> testFlowSceneKeepsAGivenSeconds [
	| spec scene tpl |
	scene := self sceneDictionary.
	scene at: 'seconds' put: 12.
	spec := MKVideoSpec forScenes: { scene }.
	tpl := spec templateFor: scene.
	self assert: tpl plannedSeconds equals: 12
]

{ #category : 'tests scene' }
MKFlowWalkTest >> testCaptionsAndChipsWorkInAnyScene [
	"captions and chips are common scene keys: any kind draws them through decorate:"
	| spec scene tl |
	scene := OrderedDictionary new
		at: 'kind' put: 'title';
		at: 'text' put: 'Hi';
		at: 'captions' put: { OrderedDictionary new at: 'text' put: 'واحد اتنين'; at: 'from' put: 0.5; at: 'to' put: 2.0; yourself };
		at: 'chips' put: { OrderedDictionary new at: 'text' put: 'i = 1'; at: 'at' put: { 900. 600 }; yourself };
		yourself.
	spec := MKVideoSpec forScenes: { scene }.
	tl := MKTimeline new.
	(spec templateFor: scene) decorate: tl.
	"the chip is a box and its text in the scene; labels (the caption) are HUD mobjects"
	self assert: tl mobs size >= 2
]

{ #category : 'tests validator' }
MKFlowWalkTest >> testValidatorAcceptsTheWalk [
	| v dir spec scene |
	scene := self sceneDictionary.
	dir := self tempDir.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self assert: v isValid.
	self assert: v totalSeconds > 2
]

{ #category : 'tests validator' }
MKFlowWalkTest >> testValidatorRejectsAWalkNodeThatIsNotInNodes [
	| v dir spec scene flow |
	scene := self sceneDictionary.
	flow := self flowDictionary.
	flow at: 'walk' put: #('a' 'zz').
	scene at: 'flows' put: { flow }.
	dir := self tempDir.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'zz')
]

{ #category : 'tests validator' }
MKFlowWalkTest >> testValidatorRejectsAFrameNodeThatIsNotInNodes [
	| v dir spec scene flow |
	scene := self sceneDictionary.
	flow := self flowDictionary.
	flow at: 'frames' put: { OrderedDictionary new at: 'label' put: 'x'; at: 'nodes' put: #('nope'); yourself }.
	scene at: 'flows' put: { flow }.
	dir := self tempDir.
	spec := MKVideoSpec forScenes: { scene }.
	spec writeTo: (dir / 's.json') fullName.
	v := MKSpecValidator validateFile: (dir / 's.json') fullName.
	self deny: v isValid.
	self assert: (v report includesSubstring: 'nope')
]
