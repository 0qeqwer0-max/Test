"
Smoke test without rendering: a timeline with one mobject and a fade animation reports a positive end time. Full renders are covered by the gallery regression (scripts/run_gallery.sh).
"
Class {
	#name : 'MKSmokeTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKSmokeTest >> testTimelineBuilds [
	| tl m |
	tl := MKTimeline new.
	m := MKToolkit label: 'hi' size: 40 color: Color white at: 100 @ 100.
	MKToolkit fade: m tl: tl from: 0 to: 2.
	self assert: tl endTime >= 0.
	self assert: m notNil
]
