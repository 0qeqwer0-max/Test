"
git graph: commits {id. lane. col. parents(ids)}; lanes get their own colour; returns Dictionary id -> point
Fluent builder for the git visual (the former class-side method MKDevVisuals class>>git:). Setters: commits, at, dx, dy, start, gap. start: defaults to 0.
Round 5: split into computePoints and drawCommit:index: with defaults (at 130@440, dx 150, dy 130, gap 0.7) and aliases position:, horizontalSpacing:, verticalSpacing:, stagger:.
"
Class {
	#name : 'MKGitVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'points'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKGitVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKGitVisual >> commits: aValue [
	args at: #commits put: aValue
]

{ #category : 'parameters' }
MKGitVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKGitVisual >> dx: aValue [
	args at: #dx put: aValue
]

{ #category : 'parameters' }
MKGitVisual >> dy: aValue [
	args at: #dy put: aValue
]

{ #category : 'parameters' }
MKGitVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKGitVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKGitVisual >> commits [
	^ self param: #commits
]

{ #category : 'accessing' }
MKGitVisual >> position [
	^ self param: #at default: 130 @ 440
]

{ #category : 'accessing' }
MKGitVisual >> horizontalSpacing [
	^ self param: #dx default: 150
]

{ #category : 'accessing' }
MKGitVisual >> verticalSpacing [
	^ self param: #dy default: 130
]

{ #category : 'accessing' }
MKGitVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKGitVisual >> stepSeconds [
	^ self param: #gap default: 0.7
]

{ #category : 'accessing' }
MKGitVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKGitVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKGitVisual >> horizontalSpacing: aValue [
	self dx: aValue
]

{ #category : 'parameters' }
MKGitVisual >> verticalSpacing: aValue [
	self dy: aValue
]

{ #category : 'parameters' }
MKGitVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKGitVisual >> palette [
	^ { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55 }
]

{ #category : 'private' }
MKGitVisual >> computePoints [
	"commit id -> screen point"
	points := Dictionary new.
	self commits do: [:c | points at: c first put: (self position x + ((c at: 3) * self horizontalSpacing)) @ (self position y + ((c at: 2) * self verticalSpacing)) ]
]

{ #category : 'operations' }
MKGitVisual >> build [
	self computePoints.
	self commits doWithIndex: [:c :i | self drawCommit: c index: i ].
	^ points
]

{ #category : 'private' }
MKGitVisual >> drawCommit: c index: i [
	| tt p col d lb tl pal |
	tl := self timeline. pal := self palette.
	tt := self startTime + ((i - 1) * self stepSeconds). p := points at: c first. col := pal at: ((c at: 2) \\ pal size) + 1.
	(c at: 4) do: [:par | | ln | ln := MKMob line: (points at: par) to: p. ln stroke: col. ln width: 5. tl add: ln. self fade: ln tl: tl from: tt to: nil ].
	d := MKMob dot: 16. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. self fade: d tl: tl from: tt to: nil.
	lb := self mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: (p x - 24) @ (p y - 40). tl add: lb. self fade: lb tl: tl from: tt to: nil
]
