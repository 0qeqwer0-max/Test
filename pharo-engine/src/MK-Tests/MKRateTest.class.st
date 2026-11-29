"
SUnit tests for the pure rate functions in MKRate: endpoints, monotonicity and name lookup.
"
Class {
	#name : 'MKRateTest',
	#superclass : 'TestCase',
	#category : 'MK-Tests',
	#package : 'MK-Tests'
}

{ #category : 'tests' }
MKRateTest >> testEndpoints [
	#(#linear: #smooth: #smoothstep: #smootherstep: #rushInto: #rushFrom: #slowInto:) do: [:s |
		self assert: ((MKRate perform: s with: 0) closeTo: 0) description: s.
		self assert: ((MKRate perform: s with: 1) closeTo: 1) description: s ]
]

{ #category : 'tests' }
MKRateTest >> testLinearIsIdentity [
	#(0 0.25 0.5 1) do: [:t | self assert: ((MKRate linear: t) closeTo: t) ]
]

{ #category : 'tests' }
MKRateTest >> testNamedLookupMatchesDirectCall [
	self assert: ((MKRate named: #smooth: value: 0.3) closeTo: (MKRate smooth: 0.3))
]

{ #category : 'tests' }
MKRateTest >> testSmoothIsMonotonic [
	| prev |
	prev := -1.
	0 to: 20 do: [:i | | v | v := MKRate smooth: i / 20.0. self assert: v >= prev. prev := v ]
]

{ #category : 'tests' }
MKRateTest >> testSmoothMidpoint [
	self assert: ((MKRate smooth: 0.5) closeTo: 0.5)
]
