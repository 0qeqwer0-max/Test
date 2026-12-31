"
numbered circle badge (1, 2, 3 ...) for step markers
Fluent builder for the badge visual (the former class-side method MKCharts class>>badge:). Setters: number, at, color, start. start: defaults to 0.
Round 7: split into drawDisc and drawNumber with defaults (color light blue, start 0) and alias position:.
"
Class {
	#name : 'MKBadgeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKBadgeVisual class >> home [
	^ Smalltalk at: #MKCharts
]

{ #category : 'parameters' }
MKBadgeVisual >> number: aValue [
	args at: #number put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'parameters' }
MKBadgeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'accessing' }
MKBadgeVisual >> number [
	^ self param: #number
]

{ #category : 'accessing' }
MKBadgeVisual >> position [
	^ self param: #at
]

{ #category : 'accessing' }
MKBadgeVisual >> color [
	^ self param: #color default: (Color r: 0.4 g: 0.8 b: 1)
]

{ #category : 'accessing' }
MKBadgeVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKBadgeVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKBadgeVisual >> position: aValue [
	self at: aValue
]

{ #category : 'private' }
MKBadgeVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'operations' }
MKBadgeVisual >> build [
	| disc |
	disc := self drawDisc.
	self drawNumber.
	^ disc
]

{ #category : 'private' }
MKBadgeVisual >> drawDisc [
	| d |
	d := MKMob circle: 24. d at: self position. d stroke: self color. d fill: (self color alpha: 0.25). d width: 3. self timeline add: d. self dev fade: d tl: self timeline from: self startTime to: nil.
	^ d
]

{ #category : 'private' }
MKBadgeVisual >> drawNumber [
	| l |
	l := self dev label: self number printString size: 28 color: Color white at: self position. self timeline add: l. self dev fade: l tl: self timeline from: self startTime to: nil
]
