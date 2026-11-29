"
progress bar: track + fill that grows from the left, with a counting percentage on the right
Fluent builder for the progress visual (the former class-side method MKWidgets class>>progress:). Setters: at, width, value, start, dur. start: defaults to 0.
"
Class {
	#name : 'MKProgressVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKProgressVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKProgressVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> value: aValue [
	args at: #value put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKProgressVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'operations' }
MKProgressVisual >> build [
	^ self progress: (self param: #tl) at: (self param: #at) width: (self param: #width) value: (self param: #value) start: (self param: #start default: 0) dur: (self param: #dur)
]

{ #category : 'private' }
MKProgressVisual >> progress: tl at: p width: w value: v start: t dur: d [
	"progress bar: track + fill that grows from the left, with a counting percentage on the right"
	| tr fl |
	tr := (Smalltalk at: #MKDevVisuals) box: w h: 30 at: p stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.06 g: 0.08 b: 0.14). tl add: tr. (Smalltalk at: #MKDevVisuals) fade: tr tl: tl from: t to: nil.
	fl := MKMob roundRect: w * v h: 20 r: 10. fl at: (p x - (w / 2) + (w * v / 2))@p y. fl stroke: (Color r: 0.4 g: 0.85 b: 0.6). fl fill: (Color r: 0.4 g: 0.85 b: 0.6). fl width: 1. tl add: fl.
	tl play: ((MKGrow on: fl) from: (p x - (w / 2))@p y; dur: d; yourself) at: t.
	^ self counter: tl to: (v * 100) at: (p x + (w / 2) + 70)@p y size: 34 color: Color white start: t dur: d suffix: '%'
]
