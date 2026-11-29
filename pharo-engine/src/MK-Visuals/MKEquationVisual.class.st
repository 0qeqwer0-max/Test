"
equation reveal. parts: strings (shown as text, sup/sub not supported) or {numerator. denominator} fractions (bar between). Laid out left to right from the measured width of every part, centred on p, revealed one by one. Returns the x centre of every part
Fluent builder for the equation visual (the former class-side method MKMathVisuals class>>equation:). Setters: parts, at, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKEquationVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKEquationVisual class >> home [
	^ MKMathVisuals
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
MKEquationVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKEquationVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKEquationVisual >> build [
	^ self equation: (self param: #tl) parts: (self param: #parts) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKEquationVisual >> equation: tl parts: ps at: p size: px start: t gap: gp [
	"equation reveal. parts: strings (shown as text, sup/sub not supported) or {numerator. denominator} fractions (bar between). Laid out left to right from the measured width of every part, centred on p, revealed one by one. Returns the x centre of every part"
	| ws gapPx total x xs |
	gapPx := px * 0.35. ws := ps collect: [:q | q isString ifTrue: [ (MKMob text: q size: px) textWidth ] ifFalse: [ q size = 3 ifTrue: [ (MKMob text: q first size: px) textWidth + ((MKMob text: q last size: px * 0.6) textWidth) + 4 ] ifFalse: [ ((MKMob text: q first size: px) textWidth max: (MKMob text: q last size: px) textWidth) + 20 ] ] ].
	total := ws sum + ((ps size - 1) * gapPx). x := p x - (total / 2). xs := OrderedCollection new.
	ps doWithIndex: [:q :i | | w cx tt |
		w := ws at: i. cx := x + (w / 2). x := x + w + gapPx. xs add: cx. tt := t + ((i - 1) * gp).
		q isString
			ifTrue: [ | l | l := MKDevVisuals label: q size: px color: Color white at: cx@p y. tl add: l. MKDevVisuals fade: l tl: tl from: tt to: nil ]
			ifFalse: [ q size = 3 ifTrue: [ | bw base sc sy | bw := (MKMob text: q first size: px) textWidth. base := MKDevVisuals label: q first size: px color: Color white at: (cx - (w / 2) + (bw / 2))@p y.
				sc := MKDevVisuals label: q last size: px * 0.6 color: (Color r: 0.95 g: 0.78 b: 0.3) at: (cx + (w / 2) - ((MKMob text: q last size: px * 0.6) textWidth / 2))@(p y + ((q at: 2) = #sup ifTrue: [ px * -0.42 ] ifFalse: [ px * 0.32 ])).
				tl add: base. tl add: sc. MKDevVisuals fade: base tl: tl from: tt to: nil. MKDevVisuals fade: sc tl: tl from: tt to: nil ] ifFalse: [ | a b ln | a := MKDevVisuals label: q first size: px color: Color white at: cx@(p y - (px * 0.75)). b := MKDevVisuals label: q last size: px color: Color white at: cx@(p y + (px * 0.75)).
				ln := MKMob line: (cx - (w / 2))@p y to: (cx + (w / 2))@p y. ln stroke: Color white. ln width: 4. tl add: a. tl add: b. tl add: ln.
				MKDevVisuals fade: a tl: tl from: tt to: nil. MKDevVisuals fade: b tl: tl from: tt to: nil. MKDevVisuals fade: ln tl: tl from: tt to: nil ] ] ].
	^ xs asArray
]
