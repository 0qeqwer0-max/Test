Object subclass: #MKEase
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'MontageKit-Native'.

(Smalltalk globals at: #MKEase) class compile: 'clamp01: x ^ (x max: 0.0) min: 1.0' classified: 'helpers'.
(Smalltalk globals at: #MKEase) class compile: 'lin: x ^ self clamp01: x' classified: 'helpers'.
(Smalltalk globals at: #MKEase) class compile: 'inOut: x | c | c := self clamp01: x. ^ c*c*(3 - (2*c))' classified: 'helpers'.
(Smalltalk globals at: #MKEase) class compile: 'out: x | c | c := self clamp01: x. ^ 1 - ((1-c) squared)' classified: 'helpers'.
(Smalltalk globals at: #MKEase) class compile: 'at: x span: from to: to ^ self inOut: (x - from) / (to - from)' classified: 'helpers'.

Object subclass: #MKNCanvas
	instanceVariableNames: 'surface w h'
	classVariableNames: ''
	package: 'MontageKit-Native'.

(Smalltalk globals at: #MKNCanvas) class compile: 'width: w height: h | inst | inst := self new. inst initW: w h: h. ^ inst' classified: 'instance creation'.
(Smalltalk globals at: #MKNCanvas) compile: 'initW: aw h: ah w := aw. h := ah. surface := AthensCairoSurface extent: w@h' classified: 'init'.
(Smalltalk globals at: #MKNCanvas) compile: 'surface ^ surface' classified: 'access'.
(Smalltalk globals at: #MKNCanvas) compile: 'draw: aBlock surface drawDuring: aBlock' classified: 'draw'.
(Smalltalk globals at: #MKNCanvas) compile: 'bg: aColor on: c c setPaint: aColor. c drawShape: (0@0 corner: w@h)' classified: 'draw'.
(Smalltalk globals at: #MKNCanvas) compile: 'rect: r color: aColor on: c c setPaint: aColor. c drawShape: r' classified: 'draw'.
(Smalltalk globals at: #MKNCanvas) compile: 'circle: center radius: rad color: aColor on: c | p | c setPaint: aColor. p := c createPath: [:b | b absolute; moveTo: center + (rad@0); cwArcTo: center + (0@rad) angle: 1.5708; cwArcTo: center - (rad@0) angle: 1.5708; cwArcTo: center - (0@rad) angle: 1.5708; cwArcTo: center + (rad@0) angle: 1.5708]. c drawShape: p' classified: 'draw'.
(Smalltalk globals at: #MKNCanvas) compile: 'text: s at: pt size: px color: aColor on: c | f |
	f := LogicalFont familyName: ''Source Sans Pro'' pointSize: px.
	c pathTransform restoreAfter: [
		c pathTransform translateX: pt x Y: pt y + f getPreciseAscent.
		c setFont: f.
		c setPaint: aColor.
		c drawString: s from: 1 to: s size ]' classified: 'draw'.
(Smalltalk globals at: #MKNCanvas) compile: 'textC: s atY: y size: px color: aColor on: c | f tw |
	f := LogicalFont familyName: ''Source Sans Pro'' pointSize: px.
	tw := [ s inject: 0 into: [:acc :ch | acc + (f getGlyphWidth: ch) ] ] on: Error do: [:e | s size * px * 0.55 ].
	self text: s at: ((w - tw) / 2)@y size: px color: aColor on: c' classified: 'draw'.

Object subclass: #MKNScene
	instanceVariableNames: 'seconds paint'
	classVariableNames: ''
	package: 'MontageKit-Native'.

(Smalltalk globals at: #MKNScene) class compile: 'seconds: s paint: aBlock | inst | inst := self new. inst seconds: s; paint: aBlock. ^ inst' classified: 'instance creation'.
(Smalltalk globals at: #MKNScene) compile: 'seconds: s seconds := s' classified: 'access'.
(Smalltalk globals at: #MKNScene) compile: 'paint: b paint := b' classified: 'access'.
(Smalltalk globals at: #MKNScene) compile: 'seconds ^ seconds' classified: 'access'.
(Smalltalk globals at: #MKNScene) compile: 'paint ^ paint' classified: 'access'.

Object subclass: #MKNRenderTool
	instanceVariableNames: ''
	classVariableNames: ''
	package: 'MontageKit-Native'.

(Smalltalk globals at: #MKNRenderTool) compile: 'render: scenes w: w h: h fps: fps to: outPath | surf nc ba libc stream fifo ffCmd o total fDone i sceneAcc |
	o := Stdio stdout.
	fifo := ''/tmp/mkn_fifo_'', outPath hash printString.
	LibC uniqueInstance system: ''rm -f '', fifo, '' && mkfifo '', fifo.
	ffCmd := ''(ffmpeg -y -loglevel error -f rawvideo -pix_fmt bgra -s '', w printString, ''x'', h printString, '' -r '', fps printString, '' -i '', fifo, '' -c:v libx264 -preset fast -pix_fmt yuv420p '', outPath, '' > /tmp/mkn_ff.log 2>&1; touch /tmp/mkn_ff.done) &''.
	LibC uniqueInstance system: ''rm -f /tmp/mkn_ff.done''.
	LibC uniqueInstance system: ffCmd.
	nc := MKNCanvas width: w height: h.
	surf := nc surface.
	libc := LibC uniqueInstance.
	ba := ByteArray new: w*h*4.
	stream := (File named: fifo) writeStream binary.
	total := (scenes sum: [:s | s seconds]) * fps.
	i := 0.
	scenes do: [:sc |
		| frames |
		frames := (sc seconds * fps) rounded.
		1 to: frames do: [:f |
			| t |
			t := f / frames.
			nc draw: [:c | sc paint value: c value: nc value: t ].
			libc memCopy: surf getDataPtr to: ba size: w*h*4.
			stream nextPutAll: ba.
			i := i + 1.
			i \\ 300 = 0 ifTrue: [ o nextPutAll: ''frame '', i printString, ''/'', total printString; lf; flush ] ] ].
	stream close.
	[ (File named: ''/tmp/mkn_ff.done'') exists ] whileFalse: [ (Delay forMilliseconds: 500) wait ].
	LibC uniqueInstance system: ''rm -f '', fifo.
	o nextPutAll: ''MKN-RENDER-DONE '', outPath; lf; flush' classified: 'render'.

