"
box that fits its text: width = real text width + 1.2*px padding, height = 1.55*px; text centred with real metrics. Returns {box. text}
Fluent builder for the chip visual (the former class-side method MKDiagrams class>>chip:). Setters: text, size, color, stroke, fill, at, from, to.
"
Class {
	#name : 'MKChipVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKChipVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKChipVisual >> text: aValue [
	args at: #text put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> stroke: aValue [
	args at: #stroke put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> fill: aValue [
	args at: #fill put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKChipVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'operations' }
MKChipVisual >> build [
	^ self chip: (self param: #tl) text: (self param: #text) size: (self param: #size) color: (self param: #color) stroke: (self param: #stroke) fill: (self param: #fill) at: (self param: #at) from: (self param: #from) to: (self param: #to)
]

{ #category : 'private' }
MKChipVisual >> chip: tl text: s size: px color: c stroke: sc fill: f at: p from: t0 to: t1 [
	"box that fits its text: width = real text width + 1.2*px padding, height = 1.55*px; text centred with real metrics. Returns {box. text}"
	| tx bx |
	tx := (Smalltalk at: #MKDevVisuals) label: s size: px color: c at: p. bx := MKMob roundRect: tx textWidth + (px * 1.2) h: px * 1.55 r: px * 0.3. bx at: p. bx stroke: sc. bx fill: f. bx width: 2.
	tl add: bx. tl add: tx. (Smalltalk at: #MKDevVisuals) fade: bx tl: tl from: t0 to: t1. (Smalltalk at: #MKDevVisuals) fade: tx tl: tl from: t0 to: t1. ^ { bx. tx }
]
