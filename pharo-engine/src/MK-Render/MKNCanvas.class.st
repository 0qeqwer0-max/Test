"
Native canvas wrapper over Athens/Cairo: surface, shapes, text, rounded rectangles, Arabic glyph forms, progress bars.
"
Class {
	#name : 'MKNCanvas',
	#superclass : 'Object',
	#instVars : [
		'surface',
		'w',
		'h'
	],
	#category : 'MK-Render',
	#package : 'MK-Render'
}

{ #category : 'instance creation' }
MKNCanvas class >> width: w height: h [ | inst | inst := self new. inst initW: w h: h. ^ inst
]

{ #category : 'operations' }
MKNCanvas >> ar: name rightX: x y: y alpha: a on: c [ | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: x - img width + 10 Y: y.
		c setPaint: (self arPaint: name on: c).
		c drawShape: (0@0 corner: img extent) ]
]

{ #category : 'operations' }
MKNCanvas >> arCentered: name y: y on: c [ | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: (w - img width) / 2 Y: y.
		c setPaint: (self arPaint: name on: c).
		c drawShape: (0@0 corner: img extent) ]
]

{ #category : 'operations' }
MKNCanvas >> arForm: name [ ^ (Smalltalk globals at: #MKArCache ifAbsentPut: [ Dictionary new ]) at: name ifAbsentPut: [ | sp | sp := (Smalltalk globals at: #MKArSpecs) at: name. (Smalltalk globals at: #MKPango) form: (sp at: 1) font: (sp at: 2) rgb: (sp at: 3) width: (sp at: 4) ]
]

{ #category : 'accessing' }
MKNCanvas >> arHeight: name [ ^ (self arForm: name) height
]

{ #category : 'operations' }
MKNCanvas >> arPaint: name on: c [
	| cache key |
	cache := Smalltalk globals at: #MKArPaintCache ifAbsentPut: [ Dictionary new ].
	key := name -> c identityHash.
	^ cache at: key ifAbsentPut: [ (self arForm: name) asAthensPaintOn: c ]
]

{ #category : 'accessing' }
MKNCanvas >> arWidth: name [ ^ (self arForm: name) width - 20
]

{ #category : 'operations' }
MKNCanvas >> bg: aColor on: c [ c setPaint: aColor. c drawShape: (0@0 corner: w@h)
]

{ #category : 'operations' }
MKNCanvas >> captions: ws at: t atY: y size: px on: c [ | gap total x half |
	ws isEmpty ifTrue: [ ^ self ].
	gap := px * 0.3.
	total := (ws inject: 0 into: [:a :wd | a + (self widthOf: (wd at: 1) size: px) ]) + (gap * (ws size - 1)).
	(total > 1700 and: [ ws size > 1 ]) ifTrue: [ half := ws size // 2. self captions: (ws copyFrom: 1 to: half) at: t atY: y size: px on: c. ^ self captions: (ws copyFrom: half + 1 to: ws size) at: t atY: y + (px * 1.3) size: px on: c ].
	x := (w - total) / 2.
	ws do: [:wd | | active col lift |
		active := t >= (wd at: 2) and: [ t < (wd at: 3) ].
		col := active ifTrue: [ Color r: 0.92 g: 0.76 b: 0.45 ] ifFalse: [ t >= (wd at: 3) ifTrue: [ Color white ] ifFalse: [ Color r: 0.45 g: 0.42 b: 0.4 ] ].
		lift := active ifTrue: [ 12 * (MKRate dampedSpring: (t - (wd at: 2)) / 0.3) ] ifFalse: [ 0 ].
		self text: (wd at: 1) at: x @ (y - lift) size: px color: col on: c.
		x := x + (self widthOf: (wd at: 1) size: px) + gap ]
]

{ #category : 'operations' }
MKNCanvas >> circle: center radius: rad color: aColor on: c [ | p | c setPaint: aColor. p := c createPath: [:b | b absolute; moveTo: center + (rad@0); cwArcTo: center + (0@rad) angle: 1.5708; cwArcTo: center - (rad@0) angle: 1.5708; cwArcTo: center - (0@rad) angle: 1.5708; cwArcTo: center + (rad@0) angle: 1.5708]. c drawShape: p
]

{ #category : 'drawing' }
MKNCanvas >> draw: aBlock [ surface drawDuring: aBlock
]

{ #category : 'initialization' }
MKNCanvas >> initW: aw h: ah [ w := aw. h := ah. surface := AthensCairoSurface extent: w@h
]

{ #category : 'operations' }
MKNCanvas >> progressBar: t color: aColor height: hh on: c [ c setPaint: aColor. c drawShape: (0@0 corner: (w * (t max: 0) min: 1)@hh)
]

{ #category : 'operations' }
MKNCanvas >> rect: r color: aColor on: c [ c setPaint: aColor. c drawShape: r
]

{ #category : 'operations' }
MKNCanvas >> roundRect: r radius: rad color: aColor on: c [ | p x0 y0 x1 y1 k |
	x0 := r left. y0 := r top. x1 := r right. y1 := r bottom. k := rad min: ((r width min: r height) / 2).
	p := c createPath: [:b | b absolute; moveTo: (x0 + k)@y0; lineTo: (x1 - k)@y0; cwArcTo: x1@(y0 + k) angle: 1.5708; lineTo: x1@(y1 - k); cwArcTo: (x1 - k)@y1 angle: 1.5708; lineTo: (x0 + k)@y1; cwArcTo: x0@(y1 - k) angle: 1.5708; lineTo: x0@(y0 + k); cwArcTo: (x0 + k)@y0 angle: 1.5708].
	c setPaint: aColor. c drawShape: p
]

{ #category : 'accessing' }
MKNCanvas >> surface [ ^ surface
]

{ #category : 'operations' }
MKNCanvas >> text: s at: pt size: px color: aColor on: c [ | f |
	f := LogicalFont familyName: 'Source Sans Pro' pointSize: px.
	c pathTransform restoreAfter: [
		c pathTransform translateX: pt x Y: pt y + f getPreciseAscent.
		c setFont: f.
		c setPaint: aColor.
		c drawString: s from: 1 to: s size ]
]

{ #category : 'operations' }
MKNCanvas >> textC: s atY: y size: px color: aColor on: c [ | f tw |
	f := LogicalFont familyName: 'Source Sans Pro' pointSize: px.
	tw := [ s inject: 0 into: [:acc :ch | acc + (f getGlyphWidth: ch) ] ] on: Error do: [:e | s size * px * 0.55 ].
	self text: s at: ((w - tw) / 2)@y size: px color: aColor on: c
]

{ #category : 'operations' }
MKNCanvas >> widthOf: s size: px [ | f | ^ (Smalltalk globals at: #MKWidthCache ifAbsentPut: [ Dictionary new ]) at: { s. px } ifAbsentPut: [ f := LogicalFont familyName: 'Source Sans Pro' pointSize: px. [ s inject: 0 into: [:acc :ch | acc + (f getGlyphWidth: ch) ] ] on: Error do: [:e | s size * px * 0.55 ] ]
]
