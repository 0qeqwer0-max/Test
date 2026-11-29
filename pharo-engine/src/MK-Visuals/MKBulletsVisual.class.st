"
bullet list reveal (slide style). Latin left aligned, Arabic right aligned in the same width. Returns end time
Fluent builder for the bullets visual (the former class-side method MKCharts class>>bullets:). Setters: items, at, width, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKBulletsVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBulletsVisual class >> home [
	^ MKCharts
]

{ #category : 'parameters' }
MKBulletsVisual >> items: aValue [
	args at: #items put: aValue
]

{ #category : 'parameters' }
MKBulletsVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBulletsVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKBulletsVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKBulletsVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKBulletsVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKBulletsVisual >> build [
	^ self bullets: (self param: #tl) items: (self param: #items) at: (self param: #at) width: (self param: #width) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKBulletsVisual >> bullets: tl items: its at: pos width: w size: px start: t gap: gp [
	"bullet list reveal (slide style). Latin left aligned, Arabic right aligned in the same width. Returns end time"
	its doWithIndex: [:s :i | | m d tt y ar |
		tt := t + ((i - 1) * gp). y := pos y + ((i - 1) * px * 1.9). ar := s anySatisfy: [:ch | ch asInteger > 1535 ].
		m := ar ifTrue: [ MKMob arText: s size: px ] ifFalse: [ MKMob text: s size: px ]. m stroke: Color white.
		m fitAt: (ar ifTrue: [ (pos x + w - 40 - (m textWidth / 2))@y ] ifFalse: [ (pos x + 40 + (m textWidth / 2))@y ]). tl add: m. MKDevVisuals fade: m tl: tl from: tt to: nil.
		d := MKMob dot: px * 0.28. d at: (ar ifTrue: [ pos x + w ] ifFalse: [ pos x ])@y. d fill: (Color r: 0.95 g: 0.78 b: 0.3). d stroke: (Color r: 0.95 g: 0.78 b: 0.3). tl add: d. MKDevVisuals fade: d tl: tl from: tt to: nil ].
	^ t + (its size * gp) + 0.5
]
