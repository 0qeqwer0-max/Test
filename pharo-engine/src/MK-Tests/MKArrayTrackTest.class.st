"
Tests for the array state track used by code lessons: cell geometry, the end marker of the active range, swaps, the bound badge, and the codeTour integration (a scene builds with array ops and the track moves with it).
"
Class {
	#name : 'MKArrayTrackTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests geometry' }
MKArrayTrackTest >> testCellRowIsCentred [
	| tr |
	tr := MKArrayTrack on: MKTimeline new values: #(100 80 10 30) size: 26 at: 960 @ 820.
	self assert: (tr cellX: 0) < (tr cellX: 1).
	self assert: ((tr cellX: 1) - (tr cellX: 0)) equals: ((tr cellX: 3) - (tr cellX: 2)).
	self assert: (((tr cellX: 0) + (tr cellX: 3)) / 2 - 960) abs < 0.001
]

{ #category : 'tests geometry' }
MKArrayTrackTest >> testMarkerSitsPastTheLastCellInRange [
	| tr |
	tr := MKArrayTrack on: MKTimeline new values: #(100 80 10 30) size: 26 at: 960 @ 820.
	self assert: (tr markerXFor: 3) > (tr cellX: 2).
	self assert: (tr markerXFor: 1) < (tr markerXFor: 2).
	self assert: (tr markerXFor: 2) < (tr markerXFor: 3)
]

{ #category : 'tests operations' }
MKArrayTrackTest >> testSwapExchangesValues [
	| tr |
	tr := MKArrayTrack on: MKTimeline new values: #(100 80 10 30) size: 26 at: 960 @ 820.
	tr swap: 0 with: 1 at: 1.0 dur: 0.5.
	self assert: tr values asArray equals: #(80 100 10 30).
	tr swap: 1 with: 2 at: 2.0 dur: 0.5.
	self assert: tr values asArray equals: #(80 10 100 30)
]

{ #category : 'tests operations' }
MKArrayTrackTest >> testTrackBuildsAnimatedMobjects [
	| tl tr |
	tl := MKTimeline new.
	tr := MKArrayTrack on: tl values: #(100 80 10 30) size: 26 at: 960 @ 820.
	tr showAt: 0.5.
	tr compare: 0 with: 1 from: 1.0 to: 2.0.
	tr swap: 0 with: 1 at: 1.5 dur: 0.5.
	tr badge: '4 - i - 1 = 3' at: 3 from: 2.0 to: 3.0.
	tr limit: 2 at: 3.0 dur: 0.4.
	tr freeze: 3 at: 3.5.
	tr finish.
	self assert: tl endTime > 3.5.
	self assert: tr values asArray equals: #(80 100 10 30)
]

{ #category : 'tests keyframes' }
MKArrayTrackTest >> testKeysPositionKindMovesTheMobject [
	| m k |
	m := MKMob dot: 5.
	m at: 10 @ 20.
	k := MKKeys on: m.
	k keys: (OrderedCollection with: { 0. { 10. 20 } } with: { 2. { 110. 60 } }) kind: #position.
	m st reset.
	k applyAt: 2.
	self assert: m st dx closeTo: 100.
	self assert: m st dy closeTo: 40.
	m st reset.
	k applyAt: 1.
	self assert: m st dx closeTo: 50
]

{ #category : 'tests keyframes' }
MKArrayTrackTest >> testKeysPositionHoldsAcrossSeveralMoves [
	"one keys list can move a mobject twice: each time gives an absolute offset, so the same time always draws in the same place"
	| m k |
	m := MKMob dot: 5.
	m at: 0 @ 0.
	k := MKKeys on: m.
	k keys: (OrderedCollection with: { 0. { 0. 0 } } with: { 1. { 40. 0 } } with: { 2. { 90. 25 } }) kind: #position.
	m st reset. k applyAt: 1.
	self assert: m st dx closeTo: 40.
	m st reset. k applyAt: 2.
	self assert: m st dx closeTo: 90.
	self assert: m st dy closeTo: 25.
	m st reset. k applyAt: 2.
	self assert: m st dx closeTo: 90
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> sortLines [
	^ #('int a[4] = { 100, 80, 10, 30 };' 'for (int i = 0; i < 4 - 1; i++) {' '  for (int k = 0; k < 4 - i - 1; k++)' '    if (a[k] > a[k + 1]) { int t = a[k]; a[k] = a[k + 1]; a[k + 1] = t; }' '  }' '}')
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> tourScene [
	^ OrderedDictionary new
		at: 'kind' put: 'codeTour';
		at: 'code' put: self sortLines;
		at: 'array' put: #(100 80 10 30);
		at: 'arrayAt' put: { 960. 820 };
		at: 'cps' put: 400;
		at: 'steps' put: {
			OrderedDictionary new
				at: 'lines' put: #(4);
				at: 'say' put: 'بص على 100 و80';
				at: 'hold' put: 2;
				at: 'array' put: (OrderedDictionary new at: 'limit' put: 3; at: 'compare' put: #(0 1); at: 'swap' put: true; at: 'bound' put: '4 - 0 - 1 = 3'; yourself);
				yourself };
		yourself
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> testCodeTourSceneWithArrayTrackBuilds [
	| t sc |
	t := MKCodeTourTemplate spec: (MKVideoSpec forScenes: #()) scene: self tourScene.
	sc := t build.
	self assert: sc seconds > 2.
	self assert: t tourPlannedSeconds > 2
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> specWith: scenes [
	^ Dictionary new at: 'format' put: 'mk-video-spec'; at: 'version' put: 1; at: 'scenes' put: scenes; yourself
]

{ #category : 'tests operations' }
MKArrayTrackTest >> testTourStepDrivesTheTrack [
	"a codeTour step's array key reaches the track: the pair is compared and the values swap"
	| tl tour tr d |
	tl := MKTimeline new.
	tr := MKArrayTrack on: tl values: #(100 80 10 30) size: 34 at: 960 @ 800.
	tour := MKCodeTour on: tl lines: self sortLines size: 24 at: 687 @ 165.
	tour track: tr.
	tour cursorTo: 1.0.
	d := Dictionary new.
	d at: #lines put: #(4).
	d at: #hold put: 2.8.
	d at: #array put: (Dictionary new at: 'limit' put: 3; at: 'compare' put: #(0 1); at: 'swap' put: true; at: 'bound' put: 'i = 0: 4 - 0 - 1 = 3'; yourself).
	tour step: d.
	tr finish.
	self assert: tr values asArray equals: #(80 100 10 30)
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> testValidatorAcceptsArrayOps [
	| v |
	v := MKSpecValidator new validate: (self specWith: { self tourScene }).
	self assert: v isValid description: v report
]

{ #category : 'tests pipeline' }
MKArrayTrackTest >> testValidatorRejectsBadCompare [
	| v sc |
	sc := self tourScene.
	(sc at: 'steps') first at: 'array' put: (OrderedDictionary new at: 'compare' put: #(0); yourself).
	v := MKSpecValidator new validate: (self specWith: { sc }).
	self deny: v isValid.
	self assert: (v report includesSubstring: 'compare')
]
