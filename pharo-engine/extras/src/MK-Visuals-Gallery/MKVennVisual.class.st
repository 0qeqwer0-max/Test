"
Venn diagram. ss = { {name. color. centre. radius}. ... } (translucent discs, name outside the disc, away from the middle). ns = { {text. point. color}. ... } labels placed inside overlap regions, shown after the discs
Fluent builder for the venn visual (the former class-side method MKMathVisuals class>>venn:). Setters: sets, notes, start, gap. start: defaults to 0.
Round 5: split into drawSet:index:mean: and drawNote:index: with defaults (start 0, gap 0.6) and alias stagger:.
"
Class {
	#name : 'MKVennVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKVennVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKVennVisual >> sets: aValue [
	args at: #sets put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> notes: aValue [
	args at: #notes put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKVennVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'accessing' }
MKVennVisual >> sets [
	^ self param: #sets
]

{ #category : 'accessing' }
MKVennVisual >> notes [
	^ self param: #notes
]

{ #category : 'accessing' }
MKVennVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKVennVisual >> stepSeconds [
	^ self param: #gap default: 0.6
]

{ #category : 'accessing' }
MKVennVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKVennVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'private' }
MKVennVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKVennVisual >> meanCentre [
	^ (self sets inject: 0 @ 0 into: [:a :s | a + (s at: 3) ]) / self sets size
]

{ #category : 'operations' }
MKVennVisual >> build [
	| mean t gp |
	mean := self meanCentre. t := self startTime. gp := self stepSeconds.
	self sets doWithIndex: [:s :i | self drawSet: s index: i mean: mean ].
	self notes doWithIndex: [:n :i | self drawNote: n index: i ].
	^ t + (self sets size * gp) + (self notes size * 0.4) + 0.5
]

{ #category : 'private' }
MKVennVisual >> drawSet: s index: i mean: mean [
	| d l dir tt c tl |
	tl := self timeline. tt := self startTime + ((i - 1) * self stepSeconds). c := s at: 2.
	d := MKMob circle: (s at: 4). d at: (s at: 3). d stroke: c. d width: 4. d fill: (Color r: c red g: c green b: c blue alpha: 0.28). tl add: d. self dev fade: d tl: tl from: tt to: nil.
	dir := (s at: 3) - mean. dir := dir = (0 @ 0) ifTrue: [ 0 @ -1 ] ifFalse: [ dir / (dir r max: 1) ].
	l := self dev label: s first size: 34 color: c at: ((s at: 3) + (dir * ((s at: 4) + 30))). l fitAt: ((s at: 3) + (dir * ((s at: 4) + 30)) + ((dir x * ((l textWidth / 2) + 16)) @ 0)). tl add: l. self dev fade: l tl: tl from: tt + 0.2 to: nil
]

{ #category : 'private' }
MKVennVisual >> drawNote: n index: i [
	| l |
	l := self dev label: n first size: 28 color: (n at: 3) at: (n at: 2). self timeline add: l.
	self dev fade: l tl: self timeline from: self startTime + (self sets size * self stepSeconds) + ((i - 1) * 0.4) to: nil
]
