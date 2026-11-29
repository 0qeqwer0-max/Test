"
unified line diff view (LCS): common lines grey, removed red with bar, added green with bar
Fluent builder for the diff visual (the former class-side method MKDevVisuals class>>diff:). Setters: old, new, at, size, start, gap. start: defaults to 0.
Round 5: split into diffRows (LCS) and drawRow:index:at: with defaults (at 1050@380, size 28, gap 0.5) and aliases position:, fontSize:, stagger:.
"
Class {
	#name : 'MKDiffVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'barWidth'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKDiffVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKDiffVisual >> old: aValue [
	args at: #old put: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> new: aValue [
	args at: #new put: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKDiffVisual >> old [
	^ self param: #old
]

{ #category : 'accessing' }
MKDiffVisual >> new [
	^ self param: #new
]

{ #category : 'accessing' }
MKDiffVisual >> position [
	^ self param: #at default: 1050 @ 380
]

{ #category : 'accessing' }
MKDiffVisual >> fontSize [
	^ self param: #size default: 28
]

{ #category : 'accessing' }
MKDiffVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKDiffVisual >> stepSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'accessing' }
MKDiffVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKDiffVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> fontSize: aValue [
	self size: aValue
]

{ #category : 'parameters' }
MKDiffVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKDiffVisual >> diffRows [
	"LCS line diff: rows of {marker. line}, marker $  common, $- removed, $+ added"
	| o n dp rows i j |
	o := self old. n := self new.
	dp := (0 to: o size) collect: [:k | Array new: n size + 1 withAll: 0 ].
	o size to: 1 by: -1 do: [:a | n size to: 1 by: -1 do: [:b | (dp at: a) at: b put: ((o at: a) = (n at: b) ifTrue: [ ((dp at: a + 1) at: b + 1) + 1 ] ifFalse: [ (((dp at: a + 1) at: b) max: ((dp at: a) at: b + 1)) ]) ] ].
	rows := OrderedCollection new. i := 1. j := 1.
	[ i <= o size or: [ j <= n size ] ] whileTrue: [
		(i <= o size and: [ j <= n size and: [ (o at: i) = (n at: j) ] ]) ifTrue: [ rows add: { $ . o at: i }. i := i + 1. j := j + 1 ]
		ifFalse: [ (j > n size or: [ i <= o size and: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ] ]) ifTrue: [ rows add: { $-. o at: i }. i := i + 1 ] ifFalse: [ rows add: { $+. n at: j }. j := j + 1 ] ] ].
	^ rows
]

{ #category : 'operations' }
MKDiffVisual >> build [
	| rows now |
	rows := self diffRows. barWidth := (rows inject: 0 into: [:a :r | a max: r last size ]) * self fontSize * 0.602 + 80. now := self startTime.
	rows doWithIndex: [:r :k |
		self drawRow: r index: k at: now.
		now := now + self stepSeconds ].
	^ now
]

{ #category : 'private' }
MKDiffVisual >> drawRow: r index: k at: now [
	| c bar m y px pos tl w |
	px := self fontSize. pos := self position. tl := self timeline. w := barWidth.
	y := pos y + ((k - 1) * px * 1.5).
	c := r first = $- ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ r first = $+ ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ Color r: 0.7 g: 0.74 b: 0.84 ] ].
	r first = $  ifFalse: [ bar := MKMob rect: w h: px * 1.45. bar at: (pos x + (w / 2) - 20) @ y. bar stroke: (c alpha: 0.0). bar fill: (c alpha: 0.16). tl add: bar. self fade: bar tl: tl from: now to: nil ].
	m := self mono: (String with: r first), ' ', r last size: px color: c at: pos x @ y. tl add: m. self fade: m tl: tl from: now to: nil
]
