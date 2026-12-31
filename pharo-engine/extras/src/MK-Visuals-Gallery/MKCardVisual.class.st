"
card: rounded box, gold title, grey body line. sz = {w. h}
Fluent builder for the card visual (the former class-side method MKWidgets class>>card:). Setters: title, body, at, size, start. start: defaults to 0.
Round 7: split into drawBox, drawTitle and drawBody with defaults (size #(300 130), start 0) and alias position:.
"
Class {
	#name : 'MKCardVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKCardVisual class >> home [
	^ Smalltalk at: #MKWidgets
]

{ #category : 'parameters' }
MKCardVisual >> title: aValue [
	args at: #title put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> body: aValue [
	args at: #body put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKCardVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'accessing' }
MKCardVisual >> title [
	^ self param: #title
]

{ #category : 'accessing' }
MKCardVisual >> body [
	^ self param: #body
]

{ #category : 'accessing' }
MKCardVisual >> position [
	^ self param: #at
]

{ #category : 'accessing' }
MKCardVisual >> cardSize [
	^ self param: #size default: #(300 130)
]

{ #category : 'accessing' }
MKCardVisual >> startTime [
	^ self param: #start default: 0
]

{ #category : 'accessing' }
MKCardVisual >> timeline [
	^ self param: #tl
]

{ #category : 'parameters' }
MKCardVisual >> position: aValue [
	self at: aValue
]

{ #category : 'private' }
MKCardVisual >> dev [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'private' }
MKCardVisual >> showMob: m [
	self timeline add: m. self dev fade: m tl: self timeline from: self startTime to: nil
]

{ #category : 'operations' }
MKCardVisual >> build [
	| box body |
	box := self drawBox.
	self drawTitle.
	body := self drawBody.
	body fitScale: self cardSize first - 40.
	^ box
]

{ #category : 'private' }
MKCardVisual >> drawBox [
	| b |
	b := self dev box: self cardSize first h: (self cardSize at: 2) at: self position stroke: (Color r: 0.35 g: 0.45 b: 0.7) fill: (Color r: 0.09 g: 0.12 b: 0.2). self showMob: b. ^ b
]

{ #category : 'private' }
MKCardVisual >> drawTitle [
	| l p |
	p := self position.
	l := self dev label: self title size: 34 color: (Color r: 0.95 g: 0.78 b: 0.3) at: p x @ (p y - 26). self showMob: l
]

{ #category : 'private' }
MKCardVisual >> drawBody [
	| l p |
	p := self position.
	l := self dev label: self body size: 26 color: (Color r: 0.8 g: 0.85 b: 0.95) at: p x @ (p y + 30). self showMob: l. ^ l
]
