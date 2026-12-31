"
SUnit tests for the narrated scene DSL: script text, scene count and the build step with a small words fixture.
"
Class {
	#name : 'MKNarratedVideoTest',
	#superclass : 'TestCase',
	#category : 'MK-Extras-Tests',
	#package : 'MK-Extras-Tests'
}

{ #category : 'tests' }
MKNarratedVideoTest >> testBuildWithEvenTimings [
	| v scenes |
	v := MKNarratedVideo new.
	v title: 'One' sub: 'Two' says: 'العلم نور والجهل ظلام'; list: 'Head' items: #('x' 'y') says: 'نقرأ ثم نفهم ثم نطبق'.
	v evenTimings: 2; total: 8.
	scenes := v build.
	self assert: scenes size equals: 2.
	self assert: (scenes first isKindOf: MKTitleScene).
	self assert: (scenes last isKindOf: MKListScene)
]

{ #category : 'tests' }
MKNarratedVideoTest >> testBuildNeedsTimings [
	self should: [ MKNarratedVideo new title: 'a' sub: 'b' says: 'c'; total: 3; build ] raise: Error
]

{ #category : 'tests' }
MKNarratedVideoTest >> testScriptTextFormat [
	| v lines |
	v := MKNarratedVideo new.
	v title: 'H' sub: 'S' says: 'one two'; numberedList: 'L' items: #('a' 'b') says: 'three'; quote: 'Q' source: 'who' says: 'four'.
	lines := v scriptText lines.
	self assert: lines size equals: 3.
	self assert: lines first equals: 'title|0|one two|H|S'.
	self assert: (lines at: 2) equals: 'list|1|three|L|a;b'.
	self assert: lines last equals: 'quote|0|four|Q|who'.
	self assert: v sceneCount equals: 3
]
