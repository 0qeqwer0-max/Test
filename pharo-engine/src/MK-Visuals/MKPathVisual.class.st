"
draws a (rounded) path with optional arrowhead, revealed at t0
Fluent builder for the path visual (the former class-side method MKDiagrams class>>path:). Setters: pts, color, width, head, from.
"
Class {
	#name : 'MKPathVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKPathVisual class >> home [
	^ Smalltalk at: #MKDiagrams
]

{ #category : 'parameters' }
MKPathVisual >> pts: aValue [
	args at: #pts put: aValue
]

{ #category : 'parameters' }
MKPathVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKPathVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKPathVisual >> head: aValue [
	args at: #head put: aValue
]

{ #category : 'parameters' }
MKPathVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'operations' }
MKPathVisual >> build [
	^ self path: (self param: #tl) pts: (self param: #pts) color: (self param: #color) width: (self param: #width) head: (self param: #head) from: (self param: #from)
]

{ #category : 'private' }
MKPathVisual >> path: tl pts: pts color: c width: w head: hd from: t0 [
	"draws a (rounded) path with optional arrowhead, revealed at t0"
	| m h n d l |
	m := MKMob polyline: pts. m stroke: c. m width: w. tl add: m. (Smalltalk at: #MKDevVisuals) fade: m tl: tl from: t0 to: nil.
	hd ifTrue: [ n := pts size. d := (pts at: n) - (pts at: n - 1). l := d r max: 0.001.
		h := MKMob arrow: (pts last - (d / l * 24)) to: pts last. h stroke: c. h width: w. tl add: h. (Smalltalk at: #MKDevVisuals) fade: h tl: tl from: t0 to: nil ].
	^ m
]
