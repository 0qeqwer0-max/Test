"
file tree: entries {depth. name. #dir or #file}; returns a Dictionary name -> row centre y
Fluent builder for the fileTree visual (the former class-side method MKDevVisuals class>>fileTree:). Setters: entries, at, size, start, gap. start: defaults to 0.
"
Class {
	#name : 'MKFileTreeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKFileTreeVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKFileTreeVisual >> entries: aValue [
	args at: #entries put: aValue
]

{ #category : 'parameters' }
MKFileTreeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKFileTreeVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKFileTreeVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKFileTreeVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKFileTreeVisual >> build [
	^ self fileTree: (self param: #tl) entries: (self param: #entries) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) gap: (self param: #gap)
]

{ #category : 'private' }
MKFileTreeVisual >> fileTree: tl entries: es at: pos size: px start: t gap: gp [
	"file tree: entries {depth. name. #dir or #file}; returns a Dictionary name -> row centre y"
	| ys |
	ys := Dictionary new.
	es doWithIndex: [:e :i | | y x ic m tt |
		y := pos y + ((i - 1) * px * 1.6). x := pos x + ((e first) * px * 1.2). ys at: (e at: 2) put: y.
		tt := t + ((i - 1) * gp).
		ic := (e at: 3) = #dir ifTrue: [ MKMob roundRect: px * 0.8 h: px * 0.55 r: 4 ] ifFalse: [ MKMob rect: px * 0.5 h: px * 0.65 ].
		ic at: x@(y + (px * 0.25)). ic stroke: ((e at: 3) = #dir ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ Color r: 0.6 g: 0.65 b: 0.75 ]). ic fill: (((e at: 3) = #dir) ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 alpha: 0.5 ] ifFalse: [ Color r: 0.2 g: 0.24 b: 0.34 ]). tl add: ic. self fade: ic tl: tl from: tt to: nil.
		m := self mono: (e at: 2) size: px color: Color white at: (x + (px * 0.8))@y. tl add: m. self fade: m tl: tl from: tt to: nil ].
	^ ys
]
