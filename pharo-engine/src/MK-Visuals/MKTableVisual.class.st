"
table / CSV viewer: first row is the header; hl = {row. column} cells to flash (1-based, header excluded) or nil. Returns end time
Fluent builder for the table visual (the former class-side method MKDiagrams class>>table:). Setters: rows, at, colW, size, start, gap, highlight. start: defaults to 0.
"
Class {
	#name : 'MKTableVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTableVisual class >> home [
	^ MKDiagrams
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

{ #category : 'operations' }
MKTableVisual >> build [
	^ self table: (self param: #tl) rows: (self param: #rows) at: (self param: #at) colW: (self param: #colW) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap) highlight: (self param: #highlight)
]

{ #category : 'private' }
MKTableVisual >> table: tl rows: rows at: pos colW: cw size: px start: t gap: gp highlight: hl [
	"table / CSV viewer: first row is the header; hl = {row. column} cells to flash (1-based, header excluded) or nil. Returns end time"
	| nc rh w now |
	nc := (rows collect: [:r | r size ]) max. rh := px * 1.9. w := cw * nc. now := t.
	rows doWithIndex: [:r :i | | y bar |
		y := pos y + ((i - 1) * rh).
		bar := MKDevVisuals box: w h: rh - 4 at: (pos x + (w / 2))@(y + (rh / 2)) stroke: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color r: 0.25 g: 0.3 b: 0.42 ]) fill: (i = 1 ifTrue: [ Color r: 0.18 g: 0.15 b: 0.06 ] ifFalse: [ i even ifTrue: [ Color r: 0.07 g: 0.09 b: 0.14 ] ifFalse: [ Color r: 0.1 g: 0.12 b: 0.19 ] ]).
		tl add: bar. MKDevVisuals fade: bar tl: tl from: now to: nil.
		r doWithIndex: [:cell :j | | lb |
			lb := MKDevVisuals label: cell asString size: px color: (i = 1 ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color white ]) at: (pos x + ((j - 0.5) * cw))@(y + (rh / 2)).
			tl add: lb. MKDevVisuals fade: lb tl: tl from: now to: nil ].
		now := now + gp ].
	hl notNil ifTrue: [ hl doWithIndex: [:h :i | | c |
		c := MKDevVisuals box: cw - 8 h: rh - 8 at: (pos x + (((h at: 2) - 0.5) * cw))@(pos y + (h first * rh) + (rh / 2)) stroke: (Color r: 1 g: 0.45 b: 0.45) fill: (Color r: 1 g: 0.3 b: 0.3 alpha: 0.2).
		c width: 5. tl add: c. MKDevVisuals fade: c tl: tl from: now + ((i - 1) * 0.6) to: now + (i * 0.6) ] ].
	^ now + (hl isNil ifTrue: [ 0 ] ifFalse: [ hl size * 0.6 ])
]
