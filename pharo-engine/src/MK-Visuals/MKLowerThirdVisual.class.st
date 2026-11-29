"
lower third: accent bar slides in from the left, name and role fit their text, everything leaves after du seconds. p = left-bottom corner
Fluent builder for the lowerThird visual (the former class-side method MKTransitions class>>lowerThird:). Setters: name, role, at, start, dur. start: defaults to 0.
"
Class {
	#name : 'MKLowerThirdVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKLowerThirdVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKLowerThirdVisual >> name: aValue [
	args at: #name put: aValue
]

{ #category : 'parameters' }
MKLowerThirdVisual >> role: aValue [
	args at: #role put: aValue
]

{ #category : 'parameters' }
MKLowerThirdVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKLowerThirdVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKLowerThirdVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'operations' }
MKLowerThirdVisual >> build [
	^ self lowerThird: (self param: #tl) name: (self param: #name) role: (self param: #role) at: (self param: #at) start: (self param: #start default: 0) dur: (self param: #dur)
]

{ #category : 'private' }
MKLowerThirdVisual >> lowerThird: tl name: nm role: rl at: p start: t dur: du [
	"lower third: accent bar slides in from the left, name and role fit their text, everything leaves after du seconds. p = left-bottom corner"
	| w bar l1 l2 bx |
	l1 := (Smalltalk at: #MKDevVisuals) label: nm size: 40 color: Color white at: 0@0. l2 := (Smalltalk at: #MKDevVisuals) label: rl size: 28 color: (Color r: 0.95 g: 0.78 b: 0.3) at: 0@0.
	w := (l1 textWidth max: l2 textWidth) + 80.
	bx := (Smalltalk at: #MKDevVisuals) box: w h: 110 at: (p x + (w / 2))@(p y - 55) stroke: (Color r: 0.35 g: 0.45 b: 0.7) fill: (Color r: 0.07 g: 0.1 b: 0.18). tl addFixed: bx.
	bar := MKMob rect: 10 h: 110. bar at: (p x + 5)@(p y - 55). bar stroke: (Color r: 0.95 g: 0.78 b: 0.3). bar fill: (Color r: 0.95 g: 0.78 b: 0.3). tl addFixed: bar.
	l1 fitAt: (p x + 40 + (l1 textWidth / 2))@(p y - 78). l2 fitAt: (p x + 40 + (l2 textWidth / 2))@(p y - 36). tl addFixed: l1. tl addFixed: l2.
	{ bx. bar. l1. l2 } do: [:m | (Smalltalk at: #MKDevVisuals) fade: m tl: tl from: t to: t + du.
		tl play: ((MKShift on: m) by: -200@0; dur: 0.01; yourself) at: 0.001.
		tl play: ((MKShift on: m) by: 200@0; dur: 0.5; rate: #smooth:; yourself) at: t ].
	^ t + du
]
