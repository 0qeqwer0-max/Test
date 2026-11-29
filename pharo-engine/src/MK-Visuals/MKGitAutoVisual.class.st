"
git graph with automatic layout (mermaid gitGraph idea): commits {id. branch. parents} in commit order. column = commit order, lane = order in which the branch first appears. Branch-off edges leave the parent vertically with a rounded corner, merge edges run along the source lane then curve into the merge commit (radius 20, like gitGraphRenderer drawArrow). Branch name tags at the left. Returns Dictionary id -> point
Fluent builder for the gitAuto visual (the former class-side method MKDiagrams class>>gitAuto:). Setters: commits, at, dx, dy, start, gap. start: defaults to 0.
Round 6: split into computeLayout, drawLaneLabels and drawCommit:index: with defaults (at 1130@420, dx 88, dy 120, gap 0.55) and aliases position:, horizontalSpacing:, verticalSpacing:, stagger:.
"
Class {
	#name : 'MKGitAutoVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'lanes',
		'points'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKGitAutoVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKGitAutoVisual >> commits: aValue [
	args at: #commits put: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKGitAutoVisual >> commits [
	^ self param: #commits
]

{ #category : 'accessing' }
MKGitAutoVisual >> position [
	^ self param: #at default: 1130 @ 420
]

{ #category : 'accessing' }
MKGitAutoVisual >> horizontalSpacing [
	^ self param: #dx default: 88
]

{ #category : 'accessing' }
MKGitAutoVisual >> verticalSpacing [
	^ self param: #dy default: 120
]

{ #category : 'accessing' }
MKGitAutoVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKGitAutoVisual >> stepSeconds [
	^ self param: #gap default: 0.55
]

{ #category : 'accessing' }
MKGitAutoVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKGitAutoVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> horizontalSpacing: aValue [
	self dx: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> verticalSpacing: aValue [
	self dy: aValue
]

{ #category : 'parameters' }
MKGitAutoVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKGitAutoVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKGitAutoVisual >> palette [
	^ { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }
]

{ #category : 'private' }
MKGitAutoVisual >> laneColor: branch [
	^ self palette at: ((lanes indexOf: branch) - 1) \\ self palette size + 1
]

{ #category : 'private' }
MKGitAutoVisual >> computeLayout [
	"lane = order in which a branch first appears; column = commit order"
	lanes := OrderedCollection new. points := Dictionary new.
	self commits do: [:c | (lanes includes: (c at: 2)) ifFalse: [ lanes add: (c at: 2) ] ].
	self commits doWithIndex: [:c :i | points at: c first put: (self position x + ((i - 1) * self horizontalSpacing)) @ (self position y + (((lanes indexOf: (c at: 2)) - 1) * self verticalSpacing)) ]
]

{ #category : 'operations' }
MKGitAutoVisual >> build [
	self computeLayout.
	self drawLaneLabels.
	self commits doWithIndex: [:c :i | self drawCommit: c index: i ].
	^ points
]

{ #category : 'private' }
MKGitAutoVisual >> drawLaneLabels [
	lanes doWithIndex: [:b :i | | lb |
		lb := self dev mono: b size: 26 color: (self palette at: (i - 1) \\ self palette size + 1) at: (self position x - 200) @ (self position y + ((i - 1) * self verticalSpacing)).
		self timeline add: lb. self dev fade: lb tl: self timeline from: self startTime to: nil ]
]

{ #category : 'private' }
MKGitAutoVisual >> drawCommit: c index: i [
	| tt p col lb d tl |
	tl := self timeline.
	tt := self startTime + ((i - 1) * self stepSeconds). p := points at: c first. col := self laneColor: (c at: 2).
	(c at: 3) doWithIndex: [:par :pi | | q ec route |
		q := points at: par. ec := pi = 1 ifTrue: [ col ] ifFalse: [ self laneColor: ((self commits detect: [:x | x first = par ]) at: 2) ].
		route := q y = p y ifTrue: [ { q. p } ]
			ifFalse: [ pi = 1 ifTrue: [ self rounded: { q. q x @ p y. p } radius: 20 ] ifFalse: [ self rounded: { q. p x @ q y. p } radius: 20 ] ].
		self path: tl pts: route color: ec width: 6 head: false from: tt ].
	d := MKMob dot: 17. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. self dev fade: d tl: tl from: tt to: nil.
	lb := self dev mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x @ (p y - 38). tl add: lb. self dev fade: lb tl: tl from: tt to: nil
]
