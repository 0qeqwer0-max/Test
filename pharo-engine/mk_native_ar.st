| C |
C := Smalltalk globals at: #MKNCanvas.
C compile: 'roundRect: r radius: rad color: aColor on: c | p x0 y0 x1 y1 k |
	x0 := r left. y0 := r top. x1 := r right. y1 := r bottom. k := rad min: ((r width min: r height) / 2).
	p := c createPath: [:b | b absolute; moveTo: (x0 + k)@y0; lineTo: (x1 - k)@y0; cwArcTo: x1@(y0 + k) angle: 1.5708; lineTo: x1@(y1 - k); cwArcTo: (x1 - k)@y1 angle: 1.5708; lineTo: (x0 + k)@y1; cwArcTo: x0@(y1 - k) angle: 1.5708; lineTo: x0@(y0 + k); cwArcTo: (x0 + k)@y0 angle: 1.5708].
	c setPaint: aColor. c drawShape: p' classified: 'shapes'.
C compile: 'progressBar: t color: aColor height: hh on: c c setPaint: aColor. c drawShape: (0@0 corner: (w * (t max: 0) min: 1)@hh)' classified: 'shapes'.
C compile: 'arForm: name ^ (Smalltalk globals at: #MKArCache ifAbsentPut: [ Dictionary new ]) at: name ifAbsentPut: [ ImageReadWriter formFromFileNamed: ''/tmp/ar/'', name, ''.png'' ]' classified: 'arabic'.
C compile: 'arWidth: name ^ (self arForm: name) width - 20' classified: 'arabic'.
C compile: 'arHeight: name ^ (self arForm: name) height' classified: 'arabic'.
C compile: 'ar: name rightX: x y: y alpha: a on: c | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: x - img width + 10 Y: y.
		c setPaint: (img asAthensPaintOn: c).
		c drawShape: (0@0 corner: img extent) ]' classified: 'arabic'.
C compile: 'arCentered: name y: y on: c | img |
	img := self arForm: name.
	c pathTransform restoreAfter: [
		c pathTransform translateX: (w - img width) / 2 Y: y.
		c setPaint: (img asAthensPaintOn: c).
		c drawShape: (0@0 corner: img extent) ]' classified: 'arabic'.
