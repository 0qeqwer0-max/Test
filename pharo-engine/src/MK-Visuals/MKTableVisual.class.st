"
table / CSV viewer: first row is the header; hl = {row. column} cells to flash (1-based, header excluded) or nil. Returns end time
Fluent builder for the table visual (the former class-side method MKDiagrams class>>table:). Setters: rows, at, colW, size, start, gap, highlight. start: defaults to 0.
Round 4: split into drawRow:index:at: and drawHighlights:, with defaults (at 420@300, colW 440, size 34, gap 0.5) and aliases position:, columnWidth:, fontSize:, stagger:.
"
Class {
	#name : 'MKTableVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTableVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKTableVisual >> rows: aValue [
	args at: #rows put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> colW: aValue [
	args at: #colW put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKTableVisual >> highlight: aValue [
	args at: #highlight put: aValue
]

{ #category : 'accessing' }
MKTableVisual >> rows [
	^ self param: #rows
]

{ #category : 'accessing' }
MKTableVisual >> position [
	^ self param: #at default: 420 @ 300
]

{ #category : 'accessing' }
MKTableVisual >> columnWidth [
	^ self param: #colW default: 440
]

{ #category : 'accessing' }
MKTableVisual >> fontSize [
	^ self param: #size default: 34
]

{ #category : 'accessing' }
MKTableVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKTableVisual >> stepSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'accessing' }
MKTableVisual >> highlights [
	^ self param: #highlight default: nil
]

{ #category : 'accessing' }
MKTableVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKTableVisual >> position: aValue [
	self at: aValue
]

{ #category : 'parameters' }
MKTableVisual >> columnWidth: aValue [
	self colW: aValue
]

{ #category : 'parameters' }
MKTableVisual >> fontSize: aValue [
	self size: aValue
]

{ #category : 'parameters' }
MKTableVisual >> stagger: aValue [
	self gap: aValue
]

{ #category : 'accessing' }
MKTableVisual >> rowHeight [
	^ self fontSize * 1.9
]

{ #category : 'operations' }
MKTableVisual >> build [
	| now |
	now := self startTime.
	self rows doWithIndex: [:r :i |
		self drawRow: r index: i at: now.
		now := now + self stepSeconds ].
	^ self drawHighlights: now
]

{ #category : 'private' }
MKTableVisual >> drawRow: r index: i at: now [
	| nc w rh y bar pos cw px |
	pos := self position. cw := self columnWidth. px := self fontSize. rh := self rowHeight.
	nc := (self rows collect: [:row | row size ]) max. w := cw * nc.
	y := pos y + ((i - 1) * rh).
	bar := (Smalltalk at: #MKDevVisuals) box: w h: rh - 4 at: (pos x + (w / 2)) @ (y + (rh / 2)) stroke: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color r: 0.25 g: 0.3 b: 0.42 ]) fill: (i = 1 ifTrue: [ Color r: 0.18 g: 0.15 b: 0.06 ] ifFalse: [ i even ifTrue: [ Color r: 0.07 g: 0.09 b: 0.14 ] ifFalse: [ Color r: 0.1 g: 0.12 b: 0.19 ] ]).
	self timeline add: bar. (Smalltalk at: #MKDevVisuals) fade: bar tl: self timeline from: now to: nil.
	r doWithIndex: [:cell :j | | lb |
		lb := (Smalltalk at: #MKDevVisuals) label: cell asString size: px color: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color white ]) at: (pos x + ((j - 0.5) * cw)) @ (y + (rh / 2)).
		self timeline add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: self timeline from: now to: nil ]
]

{ #category : 'private' }
MKTableVisual >> drawHighlights: now [
	"flash the highlighted cells one after another; answers the end time"
	| pos cw rh hl |
	hl := self highlights. pos := self position. cw := self columnWidth. rh := self rowHeight.
	hl isNil ifTrue: [ ^ now ].
	hl doWithIndex: [:h :i | | c |
		c := (Smalltalk at: #MKDevVisuals) box: cw - 8 h: rh - 8 at: (pos x + (((h at: 2) - 0.5) * cw)) @ (pos y + (h first * rh) + (rh / 2)) stroke: (Color r: 1 g: 0.45 b: 0.45) fill: (Color r: 1 g: 0.3 b: 0.3 alpha: 0.2).
		c width: 5. self timeline add: c. (Smalltalk at: #MKDevVisuals) fade: c tl: self timeline from: now + ((i - 1) * 0.6) to: now + (i * 0.6) ].
	^ now + (hl size * 0.6)
]
