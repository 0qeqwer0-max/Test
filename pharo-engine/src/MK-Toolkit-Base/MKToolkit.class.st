"
Abstract base for the class-side technical-visual toolkits. Holds the shared helpers: fade:tl:from:to: (opacity ramps), show:tl:from:to: (hard-cut visibility), label:size:color:at: (centred by real glyph ink, Arabic detected), mono:size:color:at:, box:h:at:stroke:fill:. Subclasses group tools by theme.
"
Class {
	#name : 'MKToolkit',
	#superclass : 'Object',
	#category : 'MK-Toolkit-Base',
	#package : 'MK-Toolkit-Base'
}

{ #category : 'building' }
MKToolkit class >> box: w h: h at: p stroke: c fill: f [
	| m |
	m := MKMob roundRect: w h: h r: 12. m at: p. m stroke: c. m fill: f. m width: 2. ^ m
]

{ #category : 'building' }
MKToolkit class >> fade: m tl: tl from: t0 to: t1 [
	"opacity keys: hidden until t0, visible until t1 (nil = forever)"
	| ks k a |
	a := t0 max: 0.02.
	ks := OrderedCollection new. ks add: { 0. { 0 } }. ks add: { a. { 0 } }. ks add: { a + 0.25. { 1 } }.
	t1 notNil ifTrue: [ ks add: { t1 - 0.25. { 1 } }. ks add: { t1. { 0 } } ].
	k := MKKeys on: m. k keys: ks kind: #opacity. tl play: k at: 0. ^ m
]

{ #category : 'building' }
MKToolkit class >> label: s size: px color: c at: p [
	"centred label (Arabic detected)"
	| m |
	m := (s anySatisfy: [:ch | ch asInteger > 1535 ]) ifTrue: [ MKMob arText: s size: px ] ifFalse: [ MKMob text: s size: px ].
	m stroke: c. m fitAt: p. ^ m
]

{ #category : 'building' }
MKToolkit class >> mono: s size: px color: c at: p [
	"left aligned monospace text starting at p"
	| m |
	m := MKMob text: s size: px. m mono. m stroke: c. m fitAt: (p x + (m textWidth / 2))@p y. ^ m
]

{ #category : 'building' }
MKToolkit class >> show: m tl: tl from: a to: b [
	"hard cut visibility (no fade ramps): visible in [a, b)"
	| ks k |
	ks := OrderedCollection new. ks add: { 0. { 0 } }.
	a > 0.003 ifTrue: [ ks add: { a - 0.002. { 0 } } ].
	ks add: { a max: 0.004. { 1 } }.
	b notNil ifTrue: [ ks add: { b - 0.002. { 1 } }. ks add: { b. { 0 } } ].
	k := MKKeys on: m. k keys: ks kind: #opacity. tl play: k at: 0. ^ m
]
