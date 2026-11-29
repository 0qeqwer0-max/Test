"
git graph: commits {id. lane. col. parents(ids)}; lanes get their own colour; returns Dictionary id -> point
Fluent builder for the git visual (the former class-side method MKDevVisuals class>>git:). Setters: commits, at, dx, dy, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKGitVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKGitVisual class >> home [
	^ MKDevVisuals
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

{ #category : 'operations' }
MKGitVisual >> build [
	^ self git: (self param: #tl) commits: (self param: #commits) at: (self param: #at) dx: (self param: #dx) dy: (self param: #dy) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKGitVisual >> git: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	"git graph: commits {id. lane. col. parents(ids)}; lanes get their own colour; returns Dictionary id -> point"
	| pts pal |
	pts := Dictionary new. pal := { Color r: 0.4 g: 0.8 b: 1. Color r: 0.95 g: 0.78 b: 0.3. Color r: 0.5 g: 0.9 b: 0.6. Color r: 1 g: 0.5 b: 0.55 }.
	cs do: [:c | pts at: c first put: (pos x + ((c at: 3) * dx))@(pos y + ((c at: 2) * dy)) ].
	cs doWithIndex: [:c :i | | tt p col d lb |
		tt := t + ((i - 1) * gp). p := pts at: c first. col := pal at: ((c at: 2) \\ pal size) + 1.
		(c at: 4) do: [:par | | ln | ln := MKMob line: (pts at: par) to: p. ln stroke: col. ln width: 5. tl add: ln. self fade: ln tl: tl from: tt to: nil ].
		d := MKMob dot: 16. d at: p. d fill: col. d stroke: Color white. d width: 3. tl add: d. self fade: d tl: tl from: tt to: nil.
		lb := self mono: c first size: 22 color: (Color r: 0.8 g: 0.85 b: 0.95) at: (p x - 24)@(p y - 40). tl add: lb. self fade: lb tl: tl from: tt to: nil ].
	^ pts
]
