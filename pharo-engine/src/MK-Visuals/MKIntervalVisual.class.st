"
interval on a number line: thick segment, hollow end = open, filled end = closed. nl = result of numberLine:. label sits above the middle
Fluent builder for the interval visual (the former class-side method MKMathVisuals class>>interval:). Setters: on, from, to, openLo, openHi, y, color, label, start. start: defaults to 0.
"
Class {
	#name : 'MKIntervalVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKIntervalVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKIntervalVisual >> on: aValue [
	args at: #on put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> openLo: aValue [
	args at: #openLo put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> openHi: aValue [
	args at: #openHi put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> y: aValue [
	args at: #y put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> label: aValue [
	args at: #label put: aValue
]

{ #category : 'parameters' }
MKIntervalVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKIntervalVisual >> build [
	^ self interval: (self param: #tl) on: (self param: #on) from: (self param: #from) to: (self param: #to) openLo: (self param: #openLo) openHi: (self param: #openHi) y: (self param: #y) color: (self param: #color) label: (self param: #label) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKIntervalVisual >> interval: tl on: nl from: a to: b openLo: ol openHi: oh y: y color: c label: s start: t [
	"interval on a number line: thick segment, hollow end = open, filled end = closed. nl = result of numberLine:. label sits above the middle"
	| xa xb sg bg |
	xa := nl first + ((a - nl last) * (nl at: 2)). xb := nl first + ((b - nl last) * (nl at: 2)).
	bg := Color r: 0.03 g: 0.05 b: 0.1.
	sg := MKMob line: xa@y to: xb@y. sg stroke: c. sg width: 12. tl add: sg. (Smalltalk at: #MKDevVisuals) fade: sg tl: tl from: t to: nil.
	{ xa -> ol. xb -> oh } do: [:as | | d |
		d := MKMob circle: 14. d at: as key@y. d stroke: c. d width: 5. d fill: (as value ifTrue: [ bg ] ifFalse: [ c ]). tl add: d. (Smalltalk at: #MKDevVisuals) fade: d tl: tl from: t to: nil ].
	s notNil ifTrue: [ | l | l := (Smalltalk at: #MKDevVisuals) label: s size: 30 color: c at: ((xa + xb) / 2)@(y - 40). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t + 0.3 to: nil ].
	^ { xa. xb }
]
