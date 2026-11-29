"
git graph with automatic layout (mermaid gitGraph idea): commits {id. branch. parents} in commit order. column = commit order, lane = order in which the branch first appears. Branch-off edges leave the parent vertically with a rounded corner, merge edges run along the source lane then curve into the merge commit (radius 20, like gitGraphRenderer drawArrow). Branch name tags at the left. Returns Dictionary id -> point
Fluent builder for the gitAuto visual (the former class-side method MKDiagrams class>>gitAuto:). Setters: commits, at, dx, dy, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKGitAutoVisual',
	#superclass : 'MKVisual',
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

{ #category : 'operations' }
MKGitAutoVisual >> build [
	^ self gitAuto: (self param: #tl) commits: (self param: #commits) at: (self param: #at) dx: (self param: #dx) dy: (self param: #dy) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKGitAutoVisual >> gitAuto: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	"git graph with automatic layout (mermaid gitGraph idea): commits {id. branch. parents} in commit order. column = commit order, lane = order in which the branch first appears. Branch-off edges leave the parent vertically with a rounded corner, merge edges run along the source lane then curve into the merge commit (radius 20, like gitGraphRenderer drawArrow). Branch name tags at the left. Returns Dictionary id -> point"
	| lanes pts pal |
	lanes := OrderedCollection new. pts := Dictionary new.
	pal := { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55. Color r: 0.75 g: 0.6 b: 1 }.
	cs do: [:c | (lanes includes: (c at: 2)) ifFalse: [ lanes add: (c at: 2) ] ].
	cs doWithIndex: [:c :i | pts at: c first put: (pos x + ((i - 1) * dx))@(pos y + (((lanes indexOf: (c at: 2)) - 1) * dy)) ].
	lanes doWithIndex: [:b :i | | lb | lb := (Smalltalk at: #MKDevVisuals) mono: b size: 26 color: (pal at: (i - 1) \\ pal size + 1) at: (pos x - 200)@(pos y + ((i - 1) * dy)). tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: t to: nil ].
	cs doWithIndex: [:c :i | | tt p col lb d |
		tt := t + ((i - 1) * gp). p := pts at: c first. col := pal at: ((lanes indexOf: (c at: 2)) - 1) \\ pal size + 1.
		(c at: 3) doWithIndex: [:par :pi | | q ec route |
			q := pts at: par. ec := pi = 1 ifTrue: [ col ] ifFalse: [ pal at: ((lanes indexOf: ((cs detect: [:x | x first = par ]) at: 2)) - 1) \\ pal size + 1 ].
			route := q y = p y ifTrue: [ { q. p } ]
				ifFalse: [ pi = 1 ifTrue: [ self rounded: { q. q x@p y. p } radius: 20 ] ifFalse: [ self rounded: { q. p x@q y. p } radius: 20 ] ].
			self path: tl pts: route color: ec width: 6 head: false from: tt ].
		d := MKMob dot: 17. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. (Smalltalk at: #MKDevVisuals) fade: d tl: tl from: tt to: nil.
		lb := (Smalltalk at: #MKDevVisuals) mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x@(p y - 38). tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: tt to: nil ].
	^ pts
]
