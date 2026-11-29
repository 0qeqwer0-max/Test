"
square brackets around a w x h block centred at p
Fluent builder for the brackets visual (the former class-side method MKMathVisuals class>>brackets:). Setters: at, w, h, start. start: defaults to 0.
"
Class {
	#name : 'MKBracketsVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBracketsVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKBracketsVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBracketsVisual >> w: aValue [
	args at: #w put: aValue
]

{ #category : 'parameters' }
MKBracketsVisual >> h: aValue [
	args at: #h put: aValue
]

{ #category : 'parameters' }
MKBracketsVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKBracketsVisual >> build [
	^ self brackets: (self param: #tl) at: (self param: #at) w: (self param: #w) h: (self param: #h) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKBracketsVisual >> brackets: tl at: p w: w h: h start: t [
	"square brackets around a w x h block centred at p"
	{ -1. 1 } do: [:sd | | bx pl |
		bx := p x + (sd * ((w / 2) + 18)).
		pl := MKMob polyline: { (bx - (sd * 14))@(p y - (h / 2) - 8). bx@(p y - (h / 2) - 8). bx@(p y + (h / 2) + 8). (bx - (sd * 14))@(p y + (h / 2) + 8) }. pl stroke: Color white. pl width: 4. tl add: pl. (Smalltalk at: #MKDevVisuals) fade: pl tl: tl from: t to: nil ]
]
