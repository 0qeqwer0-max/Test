"
Fluent builder for a terminal window. Lines starting with '$ ' are typed word by word at typingSpeed characters per second; other lines (output) appear one by one, FAIL lines red and PASS lines green. Setters: lines: (required), at: or position: (top-left, default 40@40), size: or fontSize: (default 36), start: (default 0), cps: or typingSpeed: (default 24), gap: or lineGap: (seconds between output lines, default 0.5). build answers the end time. Replaces the old long method MKDevVisuals class>>terminal:...
"
Class {
	#name : 'MKTerminalVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'tl',
		'cursor',
		'charWidth'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTerminalVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKTerminalVisual >> at: aPoint [
	args at: #at put: aPoint
]

{ #category : 'parameters' }
MKTerminalVisual >> cps: aNumber [
	args at: #cps put: aNumber
]

{ #category : 'parameters' }
MKTerminalVisual >> fontSize: aNumber [
	args at: #size put: aNumber
]

{ #category : 'parameters' }
MKTerminalVisual >> gap: seconds [
	args at: #gap put: seconds
]

{ #category : 'parameters' }
MKTerminalVisual >> lineGap: seconds [
	self gap: seconds
]

{ #category : 'parameters' }
MKTerminalVisual >> lines: aCollection [
	args at: #lines put: aCollection
]

{ #category : 'parameters' }
MKTerminalVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKTerminalVisual >> size: aNumber [
	args at: #size put: aNumber
]

{ #category : 'parameters' }
MKTerminalVisual >> start: seconds [
	args at: #start put: seconds
]

{ #category : 'parameters' }
MKTerminalVisual >> typingSpeed: charsPerSecond [
	self cps: charsPerSecond
]

{ #category : 'accessing' }
MKTerminalVisual >> fontSize [
	^ self param: #size default: 36
]

{ #category : 'accessing' }
MKTerminalVisual >> lineGapSeconds [
	^ self param: #gap default: 0.5
]

{ #category : 'accessing' }
MKTerminalVisual >> lines [
	^ self param: #lines
]

{ #category : 'accessing' }
MKTerminalVisual >> position [
	^ self param: #at default: 40 @ 40
]

{ #category : 'accessing' }
MKTerminalVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKTerminalVisual >> typingSpeed [
	^ self param: #cps default: 24
]

{ #category : 'operations' }
MKTerminalVisual >> build [
	tl := self param: #tl.
	charWidth := self fontSize * 0.602.
	self addWindow; addDots.
	cursor := self startTime + 0.4.
	self lines doWithIndex: [:line :i | | y |
		y := self position y + 62 + ((i - 1) * self fontSize * 1.5).
		(line beginsWith: '$ ') ifTrue: [ self typeCommand: line at: y ] ifFalse: [ self showOutput: line at: y ] ].
	^ cursor
]

{ #category : 'colours' }
MKTerminalVisual >> outputColorFor: aLine [
	(aLine beginsWith: 'FAIL') ifTrue: [ ^ Color r: 1 g: 0.4 b: 0.4 ].
	(aLine beginsWith: 'PASS') ifTrue: [ ^ Color r: 0.4 g: 0.9 b: 0.55 ].
	^ Color r: 0.72 g: 0.76 b: 0.85
]

{ #category : 'private' }
MKTerminalVisual >> addDots [
	{ Color r: 1 g: 0.38 b: 0.35. Color r: 1 g: 0.78 b: 0.2. Color r: 0.3 g: 0.8 b: 0.5 } doWithIndex: [:colour :i | | d |
		d := MKMob dot: 8. d at: (self position x + 22 + (i * 24)) @ (self position y + 24). d fill: colour. d stroke: colour.
		tl add: d. self fade: d tl: tl from: self startTime to: nil ]
]

{ #category : 'private' }
MKTerminalVisual >> addWindow [
	| w h box |
	w := ((self lines inject: 0 into: [:a :l | a max: l size ]) * charWidth) + 90.
	h := (self lines size * self fontSize * 1.5) + 100.
	box := self box: w h: h at: (self position x + (w / 2)) @ (self position y + (h / 2)) stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.03 g: 0.04 b: 0.07).
	tl add: box. self fade: box tl: tl from: self startTime to: nil
]

{ #category : 'private' }
MKTerminalVisual >> addText: aString color: aColor at: aPoint [
	| m |
	m := self mono: aString size: self fontSize color: aColor at: aPoint.
	tl add: m. self fade: m tl: tl from: cursor to: nil
]

{ #category : 'private' }
MKTerminalVisual >> showOutput: aLine at: y [
	self addText: aLine color: (self outputColorFor: aLine) at: (self position x + 30) @ y.
	cursor := cursor + self lineGapSeconds
]

{ #category : 'private' }
MKTerminalVisual >> typeCommand: aLine at: y [
	| col |
	self addText: '$' color: (Color r: 0.4 g: 0.9 b: 0.55) at: (self position x + 30) @ y.
	col := 2.
	(aLine allButFirst: 2) substrings do: [:word |
		self addText: word color: Color white at: (self position x + 30 + (col * charWidth)) @ y.
		cursor := cursor + ((word size + 1) / self typingSpeed). col := col + word size + 1 ].
	cursor := cursor + 0.3
]
