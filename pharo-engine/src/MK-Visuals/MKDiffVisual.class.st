"
unified line diff view (LCS): common lines grey, removed red with bar, added green with bar
Fluent builder for the diff visual (the former class-side method MKDevVisuals class>>diff:). Setters: old, new, at, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKDiffVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKDiffVisual class >> home [
	^ MKDevVisuals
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

{ #category : 'operations' }
MKDiffVisual >> build [
	^ self diff: (self param: #tl) old: (self param: #old) new: (self param: #new) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKDiffVisual >> diff: tl old: o new: n at: pos size: px start: t gap: gp [
	"unified line diff view (LCS): common lines grey, removed red with bar, added green with bar"
	| dp rows i j w now y |
	dp := (0 to: o size) collect: [:k | Array new: n size + 1 withAll: 0 ].
	o size to: 1 by: -1 do: [:a | n size to: 1 by: -1 do: [:b | (dp at: a) at: b put: ((o at: a) = (n at: b) ifTrue: [ ((dp at: a + 1) at: b + 1) + 1 ] ifFalse: [ (((dp at: a + 1) at: b) max: ((dp at: a) at: b + 1)) ]) ] ].
	rows := OrderedCollection new. i := 1. j := 1.
	[ i <= o size or: [ j <= n size ] ] whileTrue: [
		(i <= o size and: [ j <= n size and: [ (o at: i) = (n at: j) ] ]) ifTrue: [ rows add: { $ . o at: i }. i := i + 1. j := j + 1 ]
		ifFalse: [ (j > n size or: [ i <= o size and: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ] ]) ifTrue: [ rows add: { $-. o at: i }. i := i + 1 ] ifFalse: [ rows add: { $+. n at: j }. j := j + 1 ] ] ].
	w := (rows inject: 0 into: [:a :r | a max: r last size ]) * px * 0.602 + 80. now := t.
	rows doWithIndex: [:r :k | | c bar m |
		y := pos y + ((k - 1) * px * 1.5).
		c := r first = $- ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ r first = $+ ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ Color r: 0.7 g: 0.74 b: 0.84 ] ].
		r first = $  ifFalse: [ bar := MKMob rect: w h: px * 1.45. bar at: (pos x + (w / 2) - 20)@y. bar stroke: (c alpha: 0.0). bar fill: (c alpha: 0.16). tl add: bar. self fade: bar tl: tl from: now to: nil ].
		m := self mono: (String with: r first), ' ', r last size: px color: c at: pos x@y. tl add: m. self fade: m tl: tl from: now to: nil.
		now := now + gp ].
	^ now
]
