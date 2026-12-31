"
Remotion wipe idea (clip polygon swept across the frame), done as a full-frame cover panel with a gold leading edge that crosses the screen in du seconds (smooth). The panel covers everything at t + du/2: cut your scene there. Screen fixed (camera does not matter). d = #left #right #up #down (direction of travel). Returns the cut time
Fluent builder for the wipe visual (the former class-side method MKTransitions class>>wipe:). Setters: dir, at, dur, color.
"
Class {
	#name : 'MKWipeVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals-Gallery',
	#package : 'MK-Visuals-Gallery'
}

{ #category : 'accessing' }
MKWipeVisual class >> home [
	^ Smalltalk at: #MKTransitions
]

{ #category : 'parameters' }
MKWipeVisual >> dir: aValue [
	args at: #dir put: aValue
]

{ #category : 'parameters' }
MKWipeVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKWipeVisual >> dur: aValue [
	args at: #dur put: aValue
]

{ #category : 'parameters' }
MKWipeVisual >> color: aValue [
	args at: #color put: aValue
]

{ #category : 'operations' }
MKWipeVisual >> build [
	^ self wipe: (self param: #tl) dir: (self param: #dir) at: (self param: #at) dur: (self param: #dur) color: (self param: #color)
]

{ #category : 'private' }
MKWipeVisual >> wipe: tl dir: d at: t dur: du color: c [
	"Remotion wipe idea (clip polygon swept across the frame), done as a full-frame cover panel with a gold leading edge that crosses the screen in du seconds (smooth). The panel covers everything at t + du/2: cut your scene there. Screen fixed (camera does not matter). d = #left #right #up #down (direction of travel). Returns the cut time"
	| v w h s st ed |
	v := { #left -> (1@0). #right -> (-1@0). #up -> (0@1). #down -> (0@(-1)) } asDictionary at: d.
	w := 1920. h := 1080. s := (v x abs > 0) ifTrue: [ w ] ifFalse: [ h ].
	st := MKMob rect: w h: h. st at: 960@540 - (v * s). st stroke: c. st fill: c. st width: 1. tl addFixed: st.
	ed := MKMob rect: (v x abs > 0 ifTrue: [ 30 ] ifFalse: [ w ]) h: (v x abs > 0 ifTrue: [ h ] ifFalse: [ 30 ]). ed at: (960@540 - (v * s)) + (v * ((s / 2) + 15)). ed stroke: (Color r: 0.95 g: 0.78 b: 0.3). ed fill: (Color r: 0.95 g: 0.78 b: 0.3). ed width: 1. tl addFixed: ed.
	{ st. ed } do: [:m | (Smalltalk at: #MKWidgets) show: m tl: tl from: t to: t + du + 0.05.
		tl play: ((MKShift on: m) by: v * (s * 2); dur: du; rate: #smooth:; yourself) at: t ].
	^ t + (du / 2)
]
