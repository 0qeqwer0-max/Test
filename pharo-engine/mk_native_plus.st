| E C |
E := Smalltalk globals at: #MKEase. C := Smalltalk globals at: #MKNCanvas.
E class compile: 'spring: x | c | c := self clamp01: x. ^ 1 - ((2.718281828 raisedTo: -6 * c) * (c * 12) cos)' classified: 'physics'.
E class compile: 'bounce: x | c | c := self clamp01: x. c < (1/2.75) ifTrue: [ ^ 7.5625 * c * c ]. c < (2/2.75) ifTrue: [ c := c - (1.5/2.75). ^ (7.5625 * c * c) + 0.75 ]. c < (2.5/2.75) ifTrue: [ c := c - (2.25/2.75). ^ (7.5625 * c * c) + 0.9375 ]. c := c - (2.625/2.75). ^ (7.5625 * c * c) + 0.984375' classified: 'physics'.
E class compile: 'stagger: i step: st at: t dur: d ^ self out: (t - (i * st)) / d' classified: 'physics'.
C compile: 'widthOf: s size: px | f | ^ (Smalltalk globals at: #MKWidthCache ifAbsentPut: [ Dictionary new ]) at: { s. px } ifAbsentPut: [ f := LogicalFont familyName: ''Source Sans Pro'' pointSize: px. [ s inject: 0 into: [:acc :ch | acc + (f getGlyphWidth: ch) ] ] on: Error do: [:e | s size * px * 0.55 ] ]' classified: 'measure'.
C compile: 'captions: ws at: t atY: y size: px on: c | gap total x half |
	ws isEmpty ifTrue: [ ^ self ].
	gap := px * 0.3.
	total := (ws inject: 0 into: [:a :wd | a + (self widthOf: (wd at: 1) size: px) ]) + (gap * (ws size - 1)).
	(total > 1700 and: [ ws size > 1 ]) ifTrue: [ half := ws size // 2. self captions: (ws copyFrom: 1 to: half) at: t atY: y size: px on: c. ^ self captions: (ws copyFrom: half + 1 to: ws size) at: t atY: y + (px * 1.3) size: px on: c ].
	x := (w - total) / 2.
	ws do: [:wd | | active col lift |
		active := t >= (wd at: 2) and: [ t < (wd at: 3) ].
		col := active ifTrue: [ Color r: 0.92 g: 0.76 b: 0.45 ] ifFalse: [ t >= (wd at: 3) ifTrue: [ Color white ] ifFalse: [ Color r: 0.45 g: 0.42 b: 0.4 ] ].
		lift := active ifTrue: [ 12 * (MKEase spring: (t - (wd at: 2)) / 0.3) ] ifFalse: [ 0 ].
		self text: (wd at: 1) at: x @ (y - lift) size: px color: col on: c.
		x := x + (self widthOf: (wd at: 1) size: px) + gap ]' classified: 'draw'.
