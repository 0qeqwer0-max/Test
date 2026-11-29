"
Equation reveal. parts: strings (shown as text), {base. #sup|#sub. script} (a script next to the base) or {numerator. denominator} fractions (bar between). Laid out left to right from the measured width of every part, centred on at, revealed one by one. build answers the x centre of every part.
Fluent builder (the former class-side method MKMathVisuals class>>equation:). Setters: parts, at (alias position), size (alias fontSize), start, gap (alias stagger). Defaults: at 960@540, size 60, start 0, gap 0.6. Round 3: split into small steps (partWidths, drawText:, drawScript:, drawFraction:).
"
Class {
	#name : 'MKEquationVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'widths'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKEquationVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKEquationVisual >> parts: aValue [
	args at: #parts put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKEquationVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> fontSize: aNumber [
	self size: aNumber
]

{ #category : 'parameters' }
MKEquationVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> stagger: seconds [
	self gap: seconds
]

{ #category : 'accessing' }
MKEquationVisual >> parts [
	^ self param: #parts
]

{ #category : 'accessing' }
MKEquationVisual >> position [
	^ self param: #at default: 960 @ 540
]

{ #category : 'accessing' }
MKEquationVisual >> fontSize [
	^ self param: #size default: 60
]

{ #category : 'accessing' }
MKEquationVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKEquationVisual >> stepSeconds [
	^ self param: #gap default: 0.6
]

{ #category : 'accessing' }
MKEquationVisual >> timeline [
	^ self param: #tl
]

{ #category : 'operations' }
MKEquationVisual >> build [
	| ps px p gapPx total x xs |
	ps := self parts. px := self fontSize. p := self position.
	gapPx := px * 0.35. self measureParts.
	total := widths sum + ((ps size - 1) * gapPx). x := p x - (total / 2). xs := OrderedCollection new.
	ps doWithIndex: [:q :i | | w cx tt |
		w := widths at: i. cx := x + (w / 2). x := x + w + gapPx. xs add: cx.
		tt := self startTime + ((i - 1) * self stepSeconds).
		self draw: q centreX: cx width: w at: tt ].
	^ xs asArray
]

{ #category : 'layout' }
MKEquationVisual >> measureParts [
	| px |
	px := self fontSize.
	widths := self parts collect: [:q | self widthOf: q size: px ]
]

{ #category : 'layout' }
MKEquationVisual >> widthOf: q size: px [
	q isString ifTrue: [ ^ (MKMob text: q size: px) textWidth ].
	q size = 3 ifTrue: [ ^ (MKMob text: q first size: px) textWidth + (MKMob text: q last size: px * 0.6) textWidth + 4 ].
	^ ((MKMob text: q first size: px) textWidth max: (MKMob text: q last size: px) textWidth) + 20
]

{ #category : 'drawing' }
MKEquationVisual >> draw: q centreX: cx width: w at: tt [
	q isString ifTrue: [ ^ self drawText: q centreX: cx at: tt ].
	q size = 3 ifTrue: [ ^ self drawScript: q centreX: cx width: w at: tt ].
	^ self drawFraction: q centreX: cx width: w at: tt
]

{ #category : 'drawing' }
MKEquationVisual >> show: aMob at: tt [
	self timeline add: aMob.
	(Smalltalk at: #MKDevVisuals) fade: aMob tl: self timeline from: tt to: nil
]

{ #category : 'drawing' }
MKEquationVisual >> drawText: q centreX: cx at: tt [
	self show: ((Smalltalk at: #MKDevVisuals) label: q size: self fontSize color: Color white at: cx @ self position y) at: tt
]

{ #category : 'drawing' }
MKEquationVisual >> drawScript: q centreX: cx width: w at: tt [
	| px bw base sc |
	px := self fontSize. bw := (MKMob text: q first size: px) textWidth.
	base := (Smalltalk at: #MKDevVisuals) label: q first size: px color: Color white at: (cx - (w / 2) + (bw / 2)) @ self position y.
	sc := (Smalltalk at: #MKDevVisuals) label: q last size: px * 0.6 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (cx + (w / 2) - ((MKMob text: q last size: px * 0.6) textWidth / 2)) @ (self position y + ((q at: 2) = #sup ifTrue: [ px * -0.42 ] ifFalse: [ px * 0.32 ])).
	self show: base at: tt. self show: sc at: tt
]

{ #category : 'drawing' }
MKEquationVisual >> drawFraction: q centreX: cx width: w at: tt [
	| px y a b ln |
	px := self fontSize. y := self position y.
	a := (Smalltalk at: #MKDevVisuals) label: q first size: px color: Color white at: cx @ (y - (px * 0.75)).
	b := (Smalltalk at: #MKDevVisuals) label: q last size: px color: Color white at: cx @ (y + (px * 0.75)).
	ln := MKMob line: (cx - (w / 2)) @ y to: (cx + (w / 2)) @ y. ln stroke: Color white. ln width: 4.
	self show: a at: tt. self show: b at: tt. self show: ln at: tt
]
