"
hand-drawn style underline that draws on (wavy)
Fluent builder for the underline visual (the former class-side method MKCharts class>>underline:). Setters: from, to, color, start. start: defaults to 0.
"
Class {
	#name : 'MKUnderlineVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKUnderlineVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKUnderlineVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKUnderlineVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKUnderlineVisual >> build [
	^ self underline: (self param: #tl) from: (self param: #from) to: (self param: #to) color: (self param: #color) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKUnderlineVisual >> underline: tl from: p to: q color: c start: t [
	"hand-drawn style underline that draws on (wavy)"
	| pts m |
	pts := (0 to: 40) collect: [:i | | s | s := i / 40.0. (p + ((q - p) * s)) + (0@(5 * (s * 14) sin)) ].
	m := MKMob polyline: pts. m stroke: c. m width: 4. tl add: m. tl play: ((MKCreate on: m) dur: 0.6; yourself) at: t. ^ m
]
