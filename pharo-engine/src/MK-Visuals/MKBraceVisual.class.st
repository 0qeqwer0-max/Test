"
curly brace between p and q (Manim Brace idea: hooked ends, a straight run, and a tip in the middle; sd = +1 draws it on the left side of p->q, -1 right). Label sits beyond the tip.
Fluent builder for the brace visual (the former class-side method MKCharts class>>brace:). Setters: from, to, depth, side, color, label, size, start. start: defaults to 0.
"
Class {
	#name : 'MKBraceVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBraceVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKBraceVisual >> from: aValue [
	args at: #from put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> to: aValue [
	args at: #to put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> depth: aValue [
	args at: #depth put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> side: aValue [
	args at: #side put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> label: aValue [
	args at: #label put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKBraceVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKBraceVisual >> build [
	^ self brace: (self param: #tl) from: (self param: #from) to: (self param: #to) depth: (self param: #depth) side: (self param: #side) color: (self param: #color) label: (self param: #label) size: (self param: #size) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKBraceVisual >> brace: tl from: p to: q depth: dp side: sd color: c label: s size: px start: t [
	"curly brace between p and q (Manim Brace idea: hooked ends, a straight run, and a tip in the middle; sd = +1 draws it on the left side of p->q, -1 right). Label sits beyond the tip."
	| u n len a pts tip lb m quad |
	len := (q - p) r. u := (q - p) / len. n := (u y negated)@(u x) * sd. a := (dp min: len / 4).
	quad := [:p0 :p1 :p2 | (0 to: 8) collect: [:k | | s2 v | s2 := k / 8.0. v := 1 - s2. (p0 * (v * v)) + (p1 * (2 * s2 * v)) + (p2 * (s2 * s2)) ] ].
	pts := OrderedCollection new.
	pts addAll: (quad value: p value: p + (n * (dp * 0.5)) value: p + (u * a) + (n * (dp * 0.5))).
	pts addAll: (quad value: p + (u * (len / 2 - a)) + (n * (dp * 0.5)) value: p + (u * (len / 2)) + (n * (dp * 0.5)) value: p + (u * (len / 2)) + (n * dp)).
	pts addAll: ((quad value: p + (u * (len / 2)) + (n * dp) value: p + (u * (len / 2)) + (n * (dp * 0.5)) value: p + (u * (len / 2 + a)) + (n * (dp * 0.5))) ).
	pts addAll: (quad value: p + (u * (len - a)) + (n * (dp * 0.5)) value: q + (n * (dp * 0.5)) value: q).
	m := MKMob polyline: pts asArray. m stroke: c. m width: 5. tl add: m. tl play: ((MKCreate on: m) dur: 0.7; yourself) at: t.
	tip := p + (u * (len / 2)) + (n * dp).
	lb := (Smalltalk at: #MKDevVisuals) label: s size: px color: c at: tip. lb fitAt: tip + (n * (((n x abs > 0.7) ifTrue: [ (lb textWidth / 2) + 34 ] ifFalse: [ px * 1.4 ]))) + (0@0). tl add: lb. (Smalltalk at: #MKDevVisuals) fade: lb tl: tl from: t + 0.5 to: nil. ^ m
]
