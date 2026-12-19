"
Tests for the reference / copy memory track used by code lessons: which names point at the same box, the box growing when a second name joins it, value changes in place, the note, and the codeTour integration (a scene builds with ref ops and the step log covers them).
"
Class {
	#name : 'MKRefTrackTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests geometry' }
MKRefTrackTest >> testRowsAreStackedAndCentred [
	| tr |
	tr := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	self assert: (tr rowY: 1) < (tr rowY: 2).
	self assert: ((tr rowY: 2) - (tr rowY: 1)) equals: 30 * 2.6.
	self assert: (tr tagX) < 960
]

{ #category : 'tests geometry' }
MKRefTrackTest >> testSharedBoxCoversBothRows [
	"two names on one box: the box is taller than a single-row box and centred between the rows"
	| shared copy |
	shared := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	copy := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 2) values: #(5 5) size: 30 at: 960 @ 760.
	self assert: (shared boxHeightFor: 1) > (copy boxHeightFor: 1).
	self assert: (shared boxHeightFor: 1) equals: ((copy boxHeightFor: 1) + (shared rowY: 2) - (shared rowY: 1)).
	self assert: (shared boxCenterYFor: 1) equals: ((shared rowY: 1) + (shared rowY: 2)) / 2.
	self assert: (copy boxCenterYFor: 2) equals: (copy rowY: 2)
]

{ #category : 'tests geometry' }
MKRefTrackTest >> testEachNameKnowsItsBox [
	| tr |
	tr := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 2) values: #(5 5) size: 30 at: 960 @ 760.
	self assert: (tr boxFor: 'a') equals: 1.
	self assert: (tr boxFor: 'x') equals: 2.
	self assert: (tr namesOfBox: 1) asArray equals: #('a').
	tr := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	self assert: (tr namesOfBox: 1) asArray equals: #('a' 'x')
]

{ #category : 'tests operations' }
MKRefTrackTest >> testSetValueChangesTheSharedBox [
	"the write lands in the box, so the one value both names see is the new one"
	| tr |
	tr := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	tr setValue: 10 box: 1 at: 2.0.
	self assert: (tr valueFor: 1) equals: 10.
	self assert: tr values asArray equals: #(10)
]

{ #category : 'tests operations' }
MKRefTrackTest >> testCopyChangeLeavesTheOriginal [
	| tr |
	tr := MKRefTrack on: MKTimeline new names: #('a' 'x') boxes: #(1 2) values: #(5 5) size: 30 at: 960 @ 760.
	tr setValue: 10 box: 2 at: 2.0.
	self assert: (tr valueFor: 1) equals: 5.
	self assert: (tr valueFor: 2) equals: 10
]

{ #category : 'tests operations' }
MKRefTrackTest >> testTagsAndNotesBuildMobjects [
	| tl tr |
	tl := MKTimeline new.
	tr := MKRefTrack on: tl names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	self assert: (tr tagMobsFor: 'a') size equals: 3.
	self assert: (tr tagMobsFor: 'x') size equals: 3.
	tr showAt: 0.5.
	tr tag: 'a' at: 1.0.
	tr note: 'نفس الصندوق' at: 2.0.
	tr finish.
	self assert: tr noteCount equals: 1.
	self assert: tl endTime > 2.0
]

{ #category : 'tests operations' }
MKRefTrackTest >> testValueChangeAddsAKeyedLabel [
	"the old value leaves and a new label appears, both driven by keyframes"
	| tl tr old new |
	tl := MKTimeline new.
	tr := MKRefTrack on: tl names: #('a' 'x') boxes: #(1 1) values: #(5) size: 30 at: 960 @ 760.
	old := tr valueMobFor: 1.
	tr showAt: 0.5.
	tr setValue: 10 box: 1 at: 2.0.
	new := tr valueMobFor: 1.
	self deny: old == new.
	self assert: new textString equals: '10'.
	tr finish.
	self assert: tl endTime > 2.0
]

{ #category : 'tests operations' }
MKRefTrackTest >> testUnknownTagIsIgnored [
	| tl tr |
	tl := MKTimeline new.
	tr := MKRefTrack on: tl names: #('a') boxes: #(1) values: #(5) size: 30 at: 960 @ 760.
	tr tag: 'zzz' at: 1.0.
	tr flash: 9 from: 1.0 to: 2.0.
	tr finish.
	self assert: (tr tagMobsFor: 'zzz') isNil.
	self assert: (tr valueFor: 1) equals: 5
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> codeLines [
	^ #('void doubleIt(int &x) {' '  x = x * 2;' '}' 'int main() {' '  int a = 5;' '  doubleIt(a);' '  cout << a;' '}')
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> testTourStepDrivesTheRefTrack [
	| tl tour tr d |
	tl := MKTimeline new.
	tr := MKRefTrack on: tl names: #('a' 'x') boxes: #(1 1) values: #(5) size: 24 at: 960 @ 780.
	tour := MKCodeTour on: tl lines: self codeLines size: 24 at: 687 @ 165.
	tour ref: tr.
	tour cursorTo: 1.0.
	d := Dictionary new.
	d at: #lines put: #(2).
	d at: #hold put: 2.5.
	d at: #ref put: (Dictionary new at: 'value' put: 10; at: 'box' put: 1; yourself).
	tour step: d.
	tr finish.
	self assert: (tr valueFor: 1) equals: 10
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> refScene [
	^ OrderedDictionary new
		at: 'kind' put: 'codeTour';
		at: 'code' put: self codeLines;
		at: 'ref' put: (OrderedDictionary new
			at: 'names' put: #('a' 'x');
			at: 'boxes' put: #(1 1);
			at: 'values' put: #(5);
			at: 'size' put: 24;
			at: 'refAt' put: { 960. 780 };
			at: 'refFrom' put: 0.6;
			at: 'tagAt' put: (OrderedDictionary new at: 'a' put: 1.0; at: 'x' put: 2.0; yourself);
			at: 'note' put: 'نفس الصندوق';
			yourself);
		at: 'cps' put: 400;
		at: 'steps' put: {
			OrderedDictionary new at: 'lines' put: #(5); at: 'say' put: 'المتغير بياخد خمسة'; at: 'hold' put: 2; yourself.
			OrderedDictionary new at: 'lines' put: #(2); at: 'say' put: 'الدالة بتضاعف في نفس المكان'; at: 'hold' put: 2;
				at: 'ref' put: (OrderedDictionary new at: 'value' put: 10; at: 'box' put: 1; yourself); yourself };
		yourself
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> specWith: scenes [
	^ Dictionary new at: 'format' put: 'mk-video-spec'; at: 'version' put: 1; at: 'scenes' put: scenes; yourself
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> testCodeTourSceneWithRefTrackBuilds [
	| t sc |
	t := MKCodeTourTemplate spec: (MKVideoSpec forScenes: #()) scene: self refScene.
	sc := t build.
	self assert: sc seconds > 2.
	self assert: t tour ref notNil.
	self assert: (t tour ref valueFor: 1) equals: 10.
	self assert: t tourPlannedSeconds > 2
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> testValidatorAcceptsRefTrack [
	| v |
	v := MKSpecValidator new validate: (self specWith: { self refScene }).
	self assert: v isValid description: v report
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> testValidatorRejectsBoxWithoutValue [
	| v sc |
	sc := self refScene.
	(sc at: 'ref') at: 'values' put: #().
	v := MKSpecValidator new validate: (self specWith: { sc }).
	self deny: v isValid.
	self assert: (v report includesSubstring: 'ref.values')
]

{ #category : 'tests pipeline' }
MKRefTrackTest >> testValidatorRejectsUnknownTagName [
	| v sc |
	sc := self refScene.
	(sc at: 'ref') at: 'tagAt' put: (OrderedDictionary new at: 'zzz' put: 1.0; yourself).
	v := MKSpecValidator new validate: (self specWith: { sc }).
	self deny: v isValid.
	self assert: (v report includesSubstring: 'tagAt')
]
