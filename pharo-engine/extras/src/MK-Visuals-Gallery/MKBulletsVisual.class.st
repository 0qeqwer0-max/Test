"
Fluent builder for a bullet list reveal. Latin items are left aligned, Arabic items right aligned in the same width. Setters: items: (required), at: or position: (top-left, default 40@40), width: (default 700), size: or fontSize: (default 42), start: (default 0), gap: (seconds between bullets, default 0.8). build answers the end time. Replaces MKCharts class>>bullets:...
"
Class {
	#name : 'MKBulletsVisual',
	#superclass : 'MKVisual',
	#instVars : [
		'tl'
	],
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKBulletsVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKBulletsVisual >> at: aPoint [
	args at: #at put: aPoint
]

{ #category : 'parameters' }
MKBulletsVisual >> fontSize: aNumber [
	args at: #size put: aNumber
]

{ #category : 'parameters' }
MKBulletsVisual >> gap: seconds [
	args at: #gap put: seconds
]

{ #category : 'parameters' }
MKBulletsVisual >> items: aCollection [
	args at: #items put: aCollection
]

{ #category : 'parameters' }
MKBulletsVisual >> position: aPoint [
	self at: aPoint
]

{ #category : 'parameters' }
MKBulletsVisual >> size: aNumber [
	args at: #size put: aNumber
]

{ #category : 'parameters' }
MKBulletsVisual >> start: seconds [
	args at: #start put: seconds
]

{ #category : 'parameters' }
MKBulletsVisual >> width: aNumber [
	args at: #width put: aNumber
]

{ #category : 'accessing' }
MKBulletsVisual >> fontSize [
	^ self param: #size default: 42
]

{ #category : 'accessing' }
MKBulletsVisual >> gapSeconds [
	^ self param: #gap default: 0.8
]

{ #category : 'accessing' }
MKBulletsVisual >> items [
	^ self param: #items
]

{ #category : 'accessing' }
MKBulletsVisual >> position [
	^ self param: #at default: 40 @ 40
]

{ #category : 'accessing' }
MKBulletsVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKBulletsVisual >> width [
	^ self param: #width default: 700
]

{ #category : 'operations' }
MKBulletsVisual >> build [
	tl := self param: #tl.
	self items doWithIndex: [:item :i | self addBullet: item at: self startTime + ((i - 1) * self gapSeconds) row: i - 1 ].
	^ self startTime + (self items size * self gapSeconds) + 0.5
]

{ #category : 'private' }
MKBulletsVisual >> addBullet: aString at: time row: row [
	| text dot y rtl |
	y := self position y + (row * self fontSize * 1.9).
	rtl := aString anySatisfy: [:ch | ch asInteger > 1535 ].
	text := rtl ifTrue: [ MKMob arText: aString size: self fontSize ] ifFalse: [ MKMob text: aString size: self fontSize ].
	text stroke: Color white.
	text fitAt: (rtl
		ifTrue: [ (self position x + self width - 40 - (text textWidth / 2)) @ y ]
		ifFalse: [ (self position x + 40 + (text textWidth / 2)) @ y ]).
	tl add: text. self fade: text tl: tl from: time to: nil.
	dot := MKMob dot: self fontSize * 0.28.
	dot at: (rtl ifTrue: [ self position x + self width ] ifFalse: [ self position x ]) @ y.
	dot fill: self bulletColor. dot stroke: self bulletColor.
	tl add: dot. self fade: dot tl: tl from: time to: nil
]

{ #category : 'colours' }
MKBulletsVisual >> bulletColor [
	^ Color r: 0.95 g: 0.78 b: 0.3
]
