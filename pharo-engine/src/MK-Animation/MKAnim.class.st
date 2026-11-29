"
Abstract animation. Subclasses override apply:at: (or overlayOn:at:) to write the mobject state for alpha in 0..1; start, dur, rate, lag and intro/remove flags are common. Built with MKAnim class>>on: and played by MKTimeline.
"
Class {
	#name : 'MKAnim',
	#superclass : 'Object',
	#instVars : [
		'mob',
		'start',
		'dur',
		'rate',
		'intro',
		'remove',
		'lag'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'instance creation' }
MKAnim class >> on: m [
	^ self new setMob: m
]

{ #category : 'operations' }
MKAnim >> alphaAt: t [
	"lag = 0: rate_func(alpha). With lag the raw alpha is passed down and each leaf applies rate_func itself (Manim Animation.get_sub_alpha)"
	lag = 0 ifTrue: [ ^ MKRate clip: (self rateFunction value: (MKRate clip: (t - start) / dur)) ].
	^ MKRate clip: (t - start) / dur
]

{ #category : 'animation hooks' }
MKAnim >> apply: a at: t [
	^ self
]

{ #category : 'animation' }
MKAnim >> applyAt: t [
	t < start ifTrue: [ ^ self ].
	self apply: (self alphaAt: t) at: t
]

{ #category : 'accessing' }
MKAnim >> dur [
	^ dur
]

{ #category : 'accessing' }
MKAnim >> dur: d [
	dur := d
]

{ #category : 'operations' }
MKAnim >> eachLeaf: blk alpha: a [
	| ls |
	ls := mob leaves.
	ls doWithIndex: [:l :i | blk value: l value: (self leafAlpha: a index: i of: ls size) ]
]

{ #category : 'accessing' }
MKAnim >> end [
	^ start + dur
]

{ #category : 'testing' }
MKAnim >> isIntro [
	^ intro
]

{ #category : 'testing' }
MKAnim >> isRemove [
	^ remove
]

{ #category : 'accessing' }
MKAnim >> lag: l [
	lag := l
]

{ #category : 'operations' }
MKAnim >> leafAlpha: a index: i of: n [
	"lagged progress for the i-th leaf of a group (Manim lag_ratio)"
	| full value |
	lag = 0 ifTrue: [ ^ a ].
	full := ((n - 1) * lag) + 1. value := a * full.
	^ MKRate clip: (self rateFunction value: (MKRate clip: value - ((i - 1) * lag)))
]

{ #category : 'accessing' }
MKAnim >> mob [
	^ mob
]

{ #category : 'drawing hooks' }
MKAnim >> overlayOn: c at: t [
	^ self
]

{ #category : 'accessing' }
MKAnim >> rateFunction [
	"the rate as an MKRateFunction (subclasses may still assign a selector symbol to rate; it is converted once here)"
	^ rate := MKRateFunction from: rate
]

{ #category : 'accessing' }
MKAnim >> rate: r [
	"r: a selector symbol like #outBounce: or an MKRateFunction"
	rate := MKRateFunction from: r
]

{ #category : 'initialization' }
MKAnim >> setMob: m [
	mob := m. start := 0. dur := 1. rate := MKRateFunction smooth. intro := false. remove := false. lag := 0
]

{ #category : 'accessing' }
MKAnim >> start [
	^ start
]

{ #category : 'accessing' }
MKAnim >> start: t [
	start := t
]
