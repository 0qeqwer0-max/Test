"
formula bar: fx badge and a monospace formula, shown in [t, t1)
Fluent builder for the formulaBar visual (the former class-side method MKSheets class>>formulaBar:). Setters: text, at, w, start, until. start: defaults to 0.
"
Class {
	#name : 'MKFormulaBarVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKFormulaBarVisual class >> home [
	^ Smalltalk at: #MKSheets
]

{ #category : 'parameters' }
MKFormulaBarVisual >> text: aValue [
	args at: #text put: aValue
]

{ #category : 'parameters' }
MKFormulaBarVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKFormulaBarVisual >> w: aValue [
	args at: #w put: aValue
]

{ #category : 'parameters' }
MKFormulaBarVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKFormulaBarVisual >> until: aValue [
	args at: #until put: aValue
]

{ #category : 'operations' }
MKFormulaBarVisual >> build [
	^ self formulaBar: (self param: #tl) text: (self param: #text) at: (self param: #at) w: (self param: #w) start: (self param: #start default: 0) until: (self param: #until)
]

{ #category : 'private' }
MKFormulaBarVisual >> formulaBar: tl text: s at: p w: w start: t until: t1 [
	"formula bar: fx badge and a monospace formula, shown in [t, t1)"
	| bx fx f T4 |
	T4 := Smalltalk globals at: #MKWidgets.
	bx := (Smalltalk at: #MKDevVisuals) box: w h: 60 at: p stroke: (Color r: 0.35 g: 0.4 b: 0.55) fill: (Color r: 0.04 g: 0.06 b: 0.12). tl add: bx. (Smalltalk at: #MKDevVisuals) fade: bx tl: tl from: t to: nil.
	fx := (Smalltalk at: #MKDevVisuals) label: 'fx' size: 30 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (p x - (w / 2) + 40)@(p y). tl add: fx. (Smalltalk at: #MKDevVisuals) fade: fx tl: tl from: t to: nil.
	f := (Smalltalk at: #MKDevVisuals) mono: s size: 32 color: Color white at: (p x - (w / 2) + 90)@(p y). tl add: f. T4 show: f tl: tl from: t to: t1. ^ f
]
