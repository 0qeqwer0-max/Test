"
Roassal editor for a layout: draggable nodes at the positions of an MKErdVisual build, edges that follow them, a dashed frame guide, a Save positions button (writes the positions file) and a Reset to auto button. The user runs open on a machine with a display. buildCanvas, dragging, Save and Reset are tested headless in this repo (events announced on the shapes, canvas rendered with asForm); the real window, zoom and pan with the mouse are UNTESTED. Based on the interaction model of the user's ERDGraph>>openInteractiveStudio (see NOTICE) but with MK positions, not the user's code.
"
Class {
	#name : 'MKLayoutEditor',
	#superclass : 'Object',
	#instVars : [
		'nodes',
		'start',
		'edges',
		'frame',
		'path',
		'canvas',
		'shapes',
		'status',
		'saveButton',
		'resetButton'
	],
	#category : 'MK-Layout-Gallery',
	#package : 'MK-Layout-Gallery'
}

{ #category : 'instance creation' }
MKLayoutEditor class >> forErd: aVisual path: aPath [
	"aVisual must have been built; the editor starts from its drawn layout and writes the positions file to aPath"
	^ self new setNodes: aVisual nodes layout: aVisual layoutResult edges: aVisual edgeList rect: aVisual canvas path: aPath
]

{ #category : 'initialization' }
MKLayoutEditor >> setNodes: ns layout: r edges: es rect: rect path: p [
	nodes := ns. start := r copyResult. edges := es. frame := rect. path := p. shapes := Dictionary new
]

{ #category : 'accessing' }
MKLayoutEditor >> shapes [
	"id -> the draggable composite (available after buildCanvas)"
	^ shapes
]

{ #category : 'accessing' }
MKLayoutEditor >> canvas [
	^ canvas
]

{ #category : 'accessing' }
MKLayoutEditor >> path [
	^ path
]

{ #category : 'accessing' }
MKLayoutEditor >> rs: aName [
	"Roassal classes are looked up at run time: MK does not depend on Roassal, only this editor does"
	^ Smalltalk at: aName ifAbsent: [ self error: 'Roassal is not loaded: ', aName ]
]

{ #category : 'accessing' }
MKLayoutEditor >> isAvailable [
	^ (Smalltalk includesKey: #RSCanvas) and: [ Smalltalk includesKey: #RSDraggable ]
]

{ #category : 'building' }
MKLayoutEditor >> shapeFor: aNode [
	| sz body label comp edgeColor |
	sz := start sizeOf: aNode id.
	edgeColor := aNode isRelationship ifTrue: [ Color r: 0.95 g: 0.78 b: 0.3 ] ifFalse: [ aNode isEntity ifTrue: [ Color r: 0.4 g: 0.8 b: 1 ] ifFalse: [ Color r: 0.5 g: 0.9 b: 0.6 ] ].
	body := aNode isRelationship
		ifTrue: [ (self rs: #RSPolygon) new points: { 0 @ (sz y / -2). (sz x / 2) @ 0. 0 @ (sz y / 2). (sz x / -2) @ 0 } ]
		ifFalse: [ aNode isEntity ifTrue: [ (self rs: #RSBox) new extent: sz ] ifFalse: [ (self rs: #RSEllipse) new extent: sz ] ].
	body color: (Color r: 0.07 g: 0.09 b: 0.15). body border: ((self rs: #RSBorder) new color: edgeColor; width: (aNode isWeak ifTrue: [ 5 ] ifFalse: [ 2 ]); yourself).
	label := (self rs: #RSLabel) new text: aNode label; color: Color white; fontSize: 16; yourself.
	comp := (self rs: #RSComposite) new shapes: { body. label }; model: aNode id; yourself.
	comp position: (start at: aNode id).
	comp @ (self rs: #RSDraggable).
	shapes at: aNode id put: comp.
	^ comp
]

{ #category : 'building' }
MKLayoutEditor >> addFrameGuide [
	"dashed rectangle = the video frame area the layout was fitted into"
	| g |
	g := (self rs: #RSBox) new extent: frame extent; color: Color transparent; border: ((self rs: #RSBorder) new color: Color gray; width: 1; yourself); yourself.
	g position: frame center.
	canvas add: g
]

{ #category : 'building' }
MKLayoutEditor >> addEdges [
	edges do: [:e | | line |
		line := (self rs: #RSLine) new from: (shapes at: e first); to: (shapes at: (e at: 2)); color: (Color r: 0.7 g: 0.75 b: 0.9); yourself.
		canvas add: line.
		(line respondsTo: #pushBack) ifTrue: [ line pushBack ] ]
]

{ #category : 'building' }
MKLayoutEditor >> buttonLabeled: aString at: aPoint action: aBlock [
	| box label comp |
	box := (self rs: #RSBox) new extent: 130 @ 36; color: (Color r: 0.1 g: 0.3 b: 0.8); cornerRadius: 8; yourself.
	label := (self rs: #RSLabel) new text: aString; color: Color white; yourself.
	comp := (self rs: #RSComposite) new shapes: { box. label }; yourself.
	comp position: aPoint. comp isFixed: true.
	comp when: (self rs: #RSMouseClick) do: aBlock for: self.
	box when: (self rs: #RSMouseClick) do: aBlock for: self.
	label when: (self rs: #RSMouseClick) do: aBlock for: self.
	canvas add: comp.
	^ comp
]

{ #category : 'building' }
MKLayoutEditor >> addControls [
	saveButton := self buttonLabeled: 'Save positions' at: 90 @ 30 action: [ self saveNow ].
	resetButton := self buttonLabeled: 'Reset to auto' at: 235 @ 30 action: [ self resetNow ].
	status := (self rs: #RSLabel) new text: 'drag nodes, then Save positions'; color: Color white; fontSize: 14; yourself.
	status isFixed: true. status position: 300 @ 72.
	canvas add: status
]

{ #category : 'building' }
MKLayoutEditor >> buildCanvas [
	"builds the Roassal canvas (no window). Positions are the frame pixels of the video, so a shape at 960@540 is the frame centre"
	canvas := (self rs: #RSCanvas) new.
	canvas color: (Color r: 0.03 g: 0.04 b: 0.08).
	shapes := Dictionary new.
	self addFrameGuide.
	nodes do: [:n | canvas add: (self shapeFor: n) ].
	self addEdges.
	self addControls.
	^ canvas
]

{ #category : 'running' }
MKLayoutEditor >> open [
	"opens the editor window. UNTESTED here (no display in the build environment); buildCanvas, drag, save and reset are tested headless."
	self buildCanvas.
	canvas @ (self rs: #RSCanvasController).
	^ canvas open setLabel: 'MK Layout Editor'; yourself
]

{ #category : 'operations' }
MKLayoutEditor >> currentResult [
	"MKLayoutResult with the positions the shapes have now"
	| r |
	r := start copyResult.
	shapes keysAndValuesDo: [:id :s | r at: id put: s position ].
	r name: 'edited'.
	^ r
]

{ #category : 'operations' }
MKLayoutEditor >> movedIds [
	"ids whose shape moved more than half a pixel since the start layout"
	^ shapes keys select: [:id | ((shapes at: id) position - (start at: id)) r > 0.5 ]
]

{ #category : 'operations' }
MKLayoutEditor >> positionsFile [
	| f |
	f := MKPositionsFile fromResult: self currentResult canvas: frame.
	f layoutName: 'edited'.
	self movedIds do: [:id | f pinned add: id ].
	^ f
]

{ #category : 'operations' }
MKLayoutEditor >> saveNow [
	"writes the positions file (all nodes, moved ones pinned) and answers it"
	| f |
	f := self positionsFile.
	f writeTo: path.
	status ifNotNil: [ status text: 'saved ', f result size printString, ' nodes (', f pinned size printString, ' moved) to ', path asFileReference basename. canvas signalUpdate ].
	^ f
]

{ #category : 'operations' }
MKLayoutEditor >> resetNow [
	"puts every node back where the auto layout put it (the file on disk is not touched until Save)"
	shapes keysAndValuesDo: [:id :s | s position: (start at: id) ].
	status ifNotNil: [ status text: 'reset to auto layout (not saved)' ].
	canvas signalUpdate
]

{ #category : 'operations' }
MKLayoutEditor >> form [
	"offscreen picture of the canvas (Form), for checks; depends on the canvas extent"
	^ canvas asForm
]
