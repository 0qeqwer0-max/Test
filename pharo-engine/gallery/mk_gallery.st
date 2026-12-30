"MK gallery: one section per tool family (1..54, 99). env MK_SECTION (or MKT_SECTION) = section, MKT_FPS = fps, MKT_OUT = output file. Run with scripts/run_gallery.sh"
[ | showObj tri mk M an tx col sel tl secs out stillAt titleBlock sections n |
[ | repo |
(Smalltalk globals includesKey: #MKMob) ifFalse: [ "a preloaded image (scripts/build_snapshot.sh, fresh_snap.sh) already has the engine: skip the load"
repo := OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ].
((repo, '/scripts/load_repo.st') asFileReference) readStreamDo: [:s | Smalltalk compiler evaluate: s upToEnd ] ] ] value.
sel := (OSEnvironment current at: 'MK_SECTION' ifAbsent: [ '1' ]) asNumber.
M := Smalltalk globals at: #MKMob.
col := Dictionary new.
col at: #blue put: (Color r: 0.35 g: 0.62 b: 1.0); at: #gold put: (Color r: 0.95 g: 0.78 b: 0.3); at: #green put: (Color r: 0.3 g: 0.8 b: 0.5); at: #red put: (Color r: 1.0 g: 0.38 b: 0.35); at: #white put: Color white; at: #grey put: (Color r: 0.6 g: 0.65 b: 0.75).
an := [:cls :m :d | | a | a := (Smalltalk globals at: cls) on: m. a dur: d. a ].
tx := [:s :sz :p :c | | m | m := M text: s size: sz. m at: (p x)@(p y + (sz * 1.15)). m stroke: c. m ].
tl := (Smalltalk globals at: #MKTimeline) new.
titleBlock := [:head :sub | | a b |
	a := tx value: head value: 54 value: 960@80 value: (col at: #gold).
	b := tx value: sub value: 28 value: 960@140 value: (col at: #grey).
	tl add: a. tl add: b. tl play: (an value: #MKFadeIn value: a value: 0.6) at: 0.1. tl play: (an value: #MKFadeIn value: b value: 0.6) at: 0.3 ].
sections := Dictionary new.
"1: creation family"
sections at: 1 put: [ | c s sq ring dots w ar |
	titleBlock value: 'Creation' value: 'Create  DrawBorderThenFill  GrowFromCenter  SpiralIn  Write'.
	c := M circle: 80. c at: 330@480. c stroke: (col at: #blue). c width: 7. tl add: c.
	s := M star: 5 r: 100 inner: 42. s at: 760@480. s stroke: (col at: #gold). s fill: ((col at: #gold) alpha: 0.85). s width: 6. tl add: s.
	sq := M roundRect: 170 h: 170 r: 24. sq at: 1180@480. sq stroke: (col at: #green). sq fill: ((col at: #green) alpha: 0.8). tl add: sq.
	ring := M new. 0 to: 11 do: [:i | | d | d := M dot: 13. d at: ((100 * (i * 0.5236) cos)@(100 * (i * 0.5236) sin)). d fill: (col at: #red). ring add: d ]. ring at: 1590@480. tl add: ring.
	w := tx value: 'Write' value: 90 value: 960@770 value: Color white. tl add: w.
	ar := M arText: 'الكتابة التدريجية' size: 60. ar at: 960@900. ar stroke: (col at: #gold). tl add: ar.
	tl play: (an value: #MKCreate value: c value: 1.6) at: 0.8.
	tl play: (an value: #MKDrawBorderThenFill value: s value: 2.2) at: 1.3.
	tl play: (an value: #MKGrow value: sq value: 1.1) at: 1.8.
	tl play: ((an value: #MKSpiralIn value: ring value: 2.0) lag: 0.12; yourself) at: 2.2.
	tl play: (an value: #MKWrite value: w value: 1.5) at: 4.0.
	tl play: (an value: #MKWrite value: ar value: 2.0) at: 5.4.
	tl play: (an value: #MKFadeOut value: ring value: 0.8) at: 8.2.
	tl play: (an value: #MKUncreate value: c value: 1.0) at: 8.2.
	10 ].
"2: fading and motion"
sections at: 2 put: [ | a b c d e lab |
	titleBlock value: 'Fading and movement' value: 'FadeIn (shift)  FadeOut  Shift  Rotate  ScaleTo  Recolor'.
	a := M roundRect: 150 h: 150 r: 20. a at: 300@420. a stroke: (col at: #blue). a fill: ((col at: #blue) alpha: 0.7). tl add: a.
	b := M regular: 3 r: 95. b at: 700@430. b stroke: (col at: #gold). b fill: ((col at: #gold) alpha: 0.7). tl add: b.
	c := M circle: 70. c at: 1100@430. c stroke: (col at: #green). c fill: ((col at: #green) alpha: 0.7). tl add: c.
	d := M regular: 6 r: 80. d at: 1480@430. d stroke: (col at: #red). d fill: ((col at: #red) alpha: 0.7). tl add: d.
	e := M roundRect: 200 h: 100 r: 16. e at: 900@800. e stroke: Color white. e fill: ((col at: #grey) alpha: 0.6). tl add: e.
	tl play: ((an value: #MKFadeIn value: a value: 1.0) shift: 0@60; yourself) at: 0.6.
	tl play: ((an value: #MKFadeIn value: b value: 1.0) shift: 0@60; yourself) at: 0.9.
	tl play: ((an value: #MKFadeIn value: c value: 1.0) shift: 0@60; yourself) at: 1.2.
	tl play: ((an value: #MKFadeIn value: d value: 1.0) shift: 0@60; yourself) at: 1.5.
	tl play: (an value: #MKFadeIn value: e value: 0.8) at: 1.8.
	tl play: ((an value: #MKShift value: a value: 1.4) to: 300@640; yourself) at: 3.2.
	tl play: ((an value: #MKRotate value: b value: 1.6) angle: Float pi * 2/3; yourself) at: 3.4.
	tl play: ((an value: #MKScaleTo value: c value: 1.2) factor: 1.8; yourself) at: 3.6.
	tl play: ((an value: #MKRecolor value: d value: 1.2) to: (col at: #gold); yourself) at: 3.8.
	tl play: ((an value: #MKShift value: e value: 1.6) to: 1500@800; yourself) at: 4.2.
	tl play: ((an value: #MKRotate value: e value: 1.6) angle: Float pi; yourself) at: 4.2.
	tl play: (an value: #MKFadeOut value: a value: 0.8) at: 6.4.
	tl play: (an value: #MKFadeOut value: b value: 0.8) at: 6.6.
	tl play: (an value: #MKFadeOut value: c value: 0.8) at: 6.8.
	tl play: (an value: #MKFadeOut value: d value: 0.8) at: 7.0.
	tl play: (an value: #MKFadeOut value: e value: 0.8) at: 7.2.
	8.4 ].
"3: transform"
sections at: 3 put: [ | a sq cir star hex t1 t2 t3 lab |
	titleBlock value: 'Transform' value: 'Transform / ReplacementTransform: point-wise shape morph'.
	sq := M roundRect: 200 h: 200 r: 4. sq at: 560@540. sq stroke: (col at: #blue). sq fill: ((col at: #blue) alpha: 0.7). tl add: sq.
	cir := M circle: 105. cir at: 560@540. cir stroke: (col at: #green). cir fill: ((col at: #green) alpha: 0.7). tl add: cir.
	star := M star: 5 r: 125 inner: 52. star at: 560@540. star stroke: (col at: #gold). star fill: ((col at: #gold) alpha: 0.8). tl add: star.
	hex := M regular: 6 r: 115. hex at: 560@540. hex stroke: (col at: #red). hex fill: ((col at: #red) alpha: 0.75). tl add: hex.
	a := M roundRect: 200 h: 200 r: 4. a at: 1360@540. tri := M regular: 3 r: 130. tri at: 1360@540. a stroke: Color white. a fill: ((col at: #grey) alpha: 0.5). tl add: a.
	tl play: (an value: #MKCreate value: sq value: 1.0) at: 0.6.
	t1 := (an value: #MKTransform value: sq value: 1.4) into: cir; replacing; yourself. tl play: t1 at: 2.0.
	t2 := (an value: #MKTransform value: cir value: 1.4) into: star; replacing; yourself. tl play: t2 at: 3.8.
	t3 := (an value: #MKTransform value: star value: 1.4) into: hex; replacing; yourself. tl play: t3 at: 5.6.
	tl play: (an value: #MKCreate value: a value: 1.0) at: 1.0.
	tl play: ((an value: #MKTransform value: a value: 2.4) into: tri; yourself) at: 3.0.
	9 ].

"4: indication"
sections at: 4 put: [ | items names k |
	titleBlock value: 'Indication' value: 'Indicate  Flash  Circumscribe  ShowPassingFlash  Wiggle  ApplyWave  FocusOn'.
	names := #('Indicate' 'Flash' 'Circumscribe' 'ShowPassingFlash' 'Wiggle' 'ApplyWave' 'FocusOn').
	items := (1 to: 7) collect: [:i | | m |
		m := (i = 6) ifTrue: [ tx value: 'WAVE' value: 80 value: 0@0 value: (col at: #blue) ] ifFalse: [ (i odd ifTrue: [ M roundRect: 130 h: 130 r: 22 ] ifFalse: [ M star: 5 r: 85 inner: 36 ]) ].
		(i = 6) ifFalse: [ m stroke: (col at: #blue). m fill: ((col at: #blue) alpha: 0.5). m width: 6 ].
		m at: (170 + ((i - 1) * 265))@(i = 6 ifTrue: [ 500 ] ifFalse: [ 540 ]). tl add: m.
		(i = 6) ifTrue: [ m at: (170 + 1325)@(500 - 92) ].
		tl add: (tx value: (names at: i) value: 24 value: (170 + ((i - 1) * 265))@720 value: (col at: #grey)).
		m ].
	items doWithIndex: [:m :i | tl play: (an value: #MKFadeIn value: m value: 0.5) at: 0.3 ].
	tl play: (an value: #MKIndicate value: items first value: 1.4) at: 1.0.
	tl play: (an value: #MKFlash value: (items at: 2) value: 1.0) at: 1.6.
	tl play: (an value: #MKCircumscribe value: (items at: 3) value: 1.6) at: 2.2.
	tl play: (an value: #MKShowPassingFlash value: (items at: 4) value: 1.6) at: 2.8.
	tl play: (an value: #MKWiggle value: (items at: 5) value: 1.4) at: 3.4.
	tl play: (an value: #MKApplyWave value: (items at: 6) value: 1.8) at: 4.0.
	tl play: (an value: #MKFocusOn value: (items at: 7) value: 1.6) at: 4.6.
	7 ].
"5: composition"
sections at: 5 put: [ | row1 row2 row3 l1 l2 l3 loopA |
	titleBlock value: 'Composition' value: 'LaggedStart  Succession (chain)  AnimationGroup (all)  sequence  loop'.
	mk := [:y :c | (1 to: 8) collect: [:i | | m | m := M circle: 34. m at: (400 + ((i - 1) * 160))@y. m stroke: c. m fill: (c alpha: 0.7). tl add: m. m ] ].
	row1 := mk value: 330 value: (col at: #blue).
	row2 := mk value: 560 value: (col at: #gold).
	row3 := mk value: 790 value: (col at: #green).
	tl add: (tx value: 'LaggedStart' value: 26 value: 170@330 value: Color white).
	tl add: (tx value: 'Succession' value: 26 value: 170@560 value: Color white).
	tl add: (tx value: 'all + loop' value: 26 value: 170@790 value: Color white).
	tl laggedStart: (row1 collect: [:m | (an value: #MKGrow value: m value: 1.0)]) lag: 0.25 at: 0.8.
	tl chain: (row2 collect: [:m | (an value: #MKGrow value: m value: 0.4)]) at: 0.8.
	tl all: (row3 collect: [:m | (an value: #MKGrow value: m value: 1.0)]) at: 0.8.
	tl laggedStart: (row1 collect: [:m | ((an value: #MKShift value: m value: 0.8) by: 0@ -60; yourself)]) lag: 0.2 at: 4.0.
	tl sequence: (row2 collect: [:m | ((an value: #MKShift value: m value: 0.8) by: 0@ -60; yourself)]) gap: 0.15 at: 4.0.
	tl loop: 3 of: [:i | { (an value: #MKScaleTo value: row3 first value: 0.35) factor: 1.15 + (0.15 * i); yourself. (an value: #MKRecolor value: row3 first value: 0.35) to: (col at: #red); yourself } ] at: 4.0.
	tl all: (row3 allButFirst collect: [:m | (an value: #MKShift value: m value: 1.2) by: 0@ -60; yourself]) at: 4.0.
	8 ].
"6: rate functions"
sections at: 6 put: [ | names rows |
	titleBlock value: 'Rate functions' value: 'same motion, different time curves'.
	names := #(#linear: #smooth: #rushInto: #rushFrom: #slowInto: #doubleSmooth: #thereAndBack: #runningStart: #wiggle: #outBounce: #outElastic: #outBack:).
	names doWithIndex: [:nm :i | | d y a |
		y := 240 + ((i - 1) * 62).
		tl add: (tx value: (nm allButLast) value: 22 value: 150@y value: (col at: #grey)).
		tl add: ((M line: 460@y to: 1700@y) stroke: ((col at: #grey) alpha: 0.4); width: 2; yourself).
		d := M dot: 17. d at: 460@y. d fill: (col at: #gold). tl add: d.
		a := (an value: #MKShift value: d value: 3.5) to: 1700@y; yourself. a rate: nm.
		tl play: (an value: #MKFadeIn value: d value: 0.3) at: 0.3.
		tl play: a at: 1.0 ].
	6 ].
"7: mobjects"
sections at: 7 put: [ | ax gr nl br ar tb g vg |
	titleBlock value: 'Mobject library' value: 'Axes+graph  NumberLine  Brace  Arrow  Table  VGroup arrange  Arabic text'.
	ax := M axes: #(-3 3) y: #(-2 2) w: 500 h: 330. ax at: 420@400. ax stroke: Color white. ax width: 3. tl add: ax.
	gr := M graph: [:x | (x * 1.5) sin * 1.4] x: #(-3 3) y: #(-2 2) w: 500 h: 330. gr at: 420@400. gr stroke: (col at: #gold). gr width: 6. tl add: gr.
	nl := M numberLine: 0 to: 10 len: 600. nl at: 1380@330. nl stroke: Color white. nl width: 3. tl add: nl.
	br := M brace: 1080@400 to: 1680@400. br stroke: (col at: #green). br width: 5. tl add: br.
	ar := M arrow: 1100@500 to: 1650@500. ar stroke: (col at: #red). ar width: 6. tl add: ar.
	tb := M table: #(#('x' 'y') #('1' '2') #('2' '4') #('3' '9')) cellW: 130 cellH: 60. tb at: 420@800. tb stroke: (col at: #blue). tb width: 3. tl add: tb.
	vg := M new. 1 to: 4 do: [:i | | s | s := (i odd ifTrue: [ M circle: 36 ] ifFalse: [ M regular: 4 r: 40 ]). s stroke: (col at: #gold). s fill: ((col at: #gold) alpha: 0.6). vg add: s ]. vg arrangeRight: 50. vg at: 1380@700. tl add: vg.
	g := M arText: 'مكتبة الكائنات' size: 56. g at: 1380@880. g stroke: Color white. tl add: g.
	tl play: (an value: #MKCreate value: ax value: 1.2) at: 0.6.
	tl play: (an value: #MKCreate value: gr value: 2.0) at: 1.6.
	tl play: (an value: #MKCreate value: nl value: 1.2) at: 1.0.
	tl play: (an value: #MKCreate value: br value: 1.0) at: 2.0.
	tl play: (an value: #MKCreate value: ar value: 1.0) at: 2.6.
	tl play: (an value: #MKCreate value: tb value: 1.8) at: 2.0.
	tl play: ((an value: #MKGrow value: vg value: 1.2) lag: 0.3; yourself) at: 3.0.
	tl play: (an value: #MKWrite value: g value: 1.6) at: 4.0.
	7 ].

"8: layout and charts"
sections at: 8 put: [ | boxes rowG colG bars pie nl ax cards |
	titleBlock value: 'Layout and charts' value: 'row / column (flex gap + align)  labeled NumberLine + Axes  BarChart  PieChart'.
	boxes := (1 to: 4) collect: [:i | | b | b := M roundRect: 70 + (i * 22) h: 60 + ((i \\ 2) * 50) r: 12. b stroke: (col at: #blue). b fill: ((col at: #blue) alpha: 0.6). b ].
	rowG := M flex: boxes horizontal: true gap: 24 align: #start. rowG at: 480@330. tl add: rowG.
	cards := (1 to: 3) collect: [:i | | b | b := M roundRect: 160 h: 46 r: 10. b stroke: (col at: #gold). b fill: ((col at: #gold) alpha: 0.6). b ].
	colG := M column: cards gap: 18. colG at: 480@600. tl add: colG.
	nl := M labeledNumberLine: 0 to: 10 len: 700 step: 2 size: 24. nl at: 1300@300. nl stroke: Color white. nl width: 3. tl add: nl.
	ax := M labeledAxes: #(-2 2) y: #(-1 1) w: 360 h: 200 size: 20. ax at: 1130@560. ax stroke: Color white. ax width: 3. tl add: ax.
	bars := M barChart: #(3 5 2 6) labels: #('A' 'B' 'C' 'D') w: 300 h: 200 gap: 20. bars at: 1000@830. bars stroke: Color white. tl add: bars.
	pie := M pieChart: #(3 2 4 1) r: 130. pie at: 1550@620. tl add: pie.
	tl play: ((an value: #MKFadeIn value: rowG value: 0.8) lag: 0.25; yourself) at: 0.5.
	tl play: ((an value: #MKFadeIn value: colG value: 0.8) lag: 0.25; shift: 0@40; yourself) at: 0.9.
	tl play: (an value: #MKCreate value: nl value: 1.5) at: 0.8.
	tl play: (an value: #MKCreate value: ax value: 1.5) at: 1.4.
	tl play: (an value: #MKCreate value: bars value: 1.5) at: 2.0.
	tl play: ((an value: #MKCreate value: pie value: 1.6) lag: 0.3; yourself) at: 2.4.
	7 ].
"9: Manim ease set"
sections at: 9 put: [ | names |
	titleBlock value: 'Manim rate_functions (verified against source)' value: 'smoothstep, smootherstep, ease in/out families'.
	names := #(#smoothstep: #smootherstep: #smoothererstep: #easeInSine: #easeOutSine: #easeInOutSine: #easeInQuad: #easeOutQuad: #easeInOutQuad: #easeInCubic: #easeOutCubic: #easeInOutCubic: #easeInExpo: #easeOutExpo: #easeInCirc: #easeOutCirc: #easeInBack: #easeOutBack: #easeOutElastic: #easeOutBounce:).
	names doWithIndex: [:nm :i | | d y x0 a |
		y := 215 + (((i - 1) \\ 10) * 78). x0 := (i > 10) ifTrue: [ 1010 ] ifFalse: [ 330 ].
		tl add: (tx value: (nm allButLast) value: 20 value: (x0 - 120)@y value: (col at: #grey)).
		tl add: ((M line: x0@y to: (x0 + 480)@y) stroke: ((col at: #grey) alpha: 0.4); width: 2; yourself).
		d := M dot: 15. d at: x0@y. d fill: (col at: #gold). tl add: d.
		a := (an value: #MKShift value: d value: 3.0) to: (x0 + 480)@y; yourself. a rate: nm.
		tl play: a at: 0.8 ].
	5 ].

"10: Write per glyph, Fade shift/scale, group Grow"
sections at: 10 put: [ | gl ar fi fo gr |
	titleBlock value: 'Write per glyph, Fade, group Grow' value: 'Write lags glyph by glyph (lag min(4/n, 0.2)); FadeIn shift + scale; GrowFromCenter on a group'.
	gl := M glyphText: 'Hello, Manim toolkit' size: 90. gl at: 960@(330 + 100). tl add: gl.
	tl play: (an value: #MKWrite value: gl value: 1.0) at: 0.8.
	fi := M roundRect: 220 h: 120 r: 20. fi at: 480@700. fi stroke: (col at: #green). fi fill: ((col at: #green) alpha: 0.7). tl add: fi.
	fo := M regular: 5 r: 90. fo at: 960@700. fo stroke: (col at: #gold). fo fill: ((col at: #gold) alpha: 0.7). tl add: fo.
	gr := M new. 0 to: 5 do: [:i | | d | d := M circle: 34. d at: (i * 90)@(i \\ 2 * 40). d stroke: (col at: #red). d fill: ((col at: #red) alpha: 0.7). gr add: d ]. gr at: 1330@690. tl add: gr.
	tl play: ((an value: #MKFadeIn value: fi value: 1.2) shift: 0@80; scale: 0.5; yourself) at: 2.6.
	tl play: (an value: #MKGrow value: fo value: 1.2) at: 3.0.
	tl play: ((an value: #MKGrow value: gr value: 2.0) lag: 0.3; yourself) at: 3.4.
	tl play: ((an value: #MKFadeOut value: fi value: 1.0) shift: 0@80; scale: 1.5; yourself) at: 6.2.
	8 ].
"11: ApplyWave + Wiggle (source-accurate)"
sections at: 11 put: [ | row w wig |
	titleBlock value: 'ApplyWave and Wiggle' value: 'ApplyWave: homotopy with time_width 1 and ripples (1, 2, 3).  Wiggle: scale 1.1, 0.01 TAU, 6 wiggles'.
	row := (1 to: 3) collect: [:r | | m | m := M new. 0 to: 20 do: [:i | | d | d := M dot: 12. d at: (i * 34)@0. d fill: (col at: #blue). m add: d ]. m at: 960@(280 + (r * 130)). tl add: m. m ].
	row doWithIndex: [:m :i | tl play: ((an value: #MKApplyWave value: m value: 2.0) ripples: i; amplitude: 40; yourself) at: 0.6 + ((i - 1) * 0.3) ].
	row doWithIndex: [:m :i | tl play: ((an value: #MKFadeIn value: m value: 0.4)) at: 0.1 ].
	wig := M star: 5 r: 90 inner: 38. wig at: 960@800. wig stroke: (col at: #gold). wig fill: ((col at: #gold) alpha: 0.7). tl add: wig.
	tl play: (an value: #MKFadeIn value: wig value: 0.4) at: 0.1.
	tl play: (an value: #MKWiggle value: wig value: 2.0) at: 3.2.
	6 ].
"12: camera"
sections at: 12 put: [ | pts big small hud ring |
	titleBlock value: 'Camera' value: 'pan and zoom the whole world; HUD stays fixed'.
	tl bg: (Color r: 0.04 g: 0.07 b: 0.14).
	pts := OrderedCollection new.
	0 to: 6 do: [:i | 0 to: 3 do: [:j | | d | d := M dot: 20. d at: (240 + (i * 240))@(240 + (j * 200)). d fill: ((col at: #blue) alpha: 0.9). tl add: d. pts add: d ] ].
	big := M star: 5 r: 70 inner: 30. big at: 1200@440. big stroke: (col at: #gold). big fill: ((col at: #gold) alpha: 0.8). tl add: big.
	small := tx value: 'zoom here' value: 36 value: 1200@580 value: Color white. tl add: small.
	hud := tl addFixed: (tx value: 'HUD: fixed on screen' value: 30 value: 300@70 value: (col at: #grey)).
	tl play: ((an value: #MKShift value: tl camera value: 2.0) to: 1200@440; yourself) at: 1.0.
	tl play: ((an value: #MKScaleTo value: tl camera value: 2.0) factor: 2.5; yourself) at: 1.0.
	tl play: ((an value: #MKShift value: tl camera value: 2.0) to: 500@300; yourself) at: 4.0.
	tl play: ((an value: #MKScaleTo value: tl camera value: 2.0) factor: 0.4; yourself) at: 4.0.
	8 ].
"13: trackers and updaters"
sections at: 13 put: [ | tr dot lab bar orbit trail |
	titleBlock value: 'ValueTracker and updaters' value: 'an angle tracker drives an orbiting dot, a live readout and a bar'.
	tr := tl tracker: ((Smalltalk globals at: #MKTracker) on: 0).
	orbit := M circle: 200. orbit at: 700@600. orbit stroke: ((col at: #grey) alpha: 0.5). orbit width: 2. tl add: orbit.
	dot := M dot: 22. dot fill: (col at: #gold). dot at: 700@600. tl add: dot.
	dot updater: [:m :t | m st dx: (200 * tr value cos). m st dy: (200 * tr value sin) ].
	lab := tx value: '0' value: 60 value: 1350@420 value: Color white. tl add: lab.
	lab updater: [:m :t | m setText: (((tr value * 180 / Float pi) rounded printString), ' deg') size: 60 arabic: false ].
	bar := M rect: 400 h: 40. bar fill: (col at: #green). bar width: 0. bar at: 1150@620. tl add: bar.
	bar updater: [:m :t | m setRect: (400 * (tr value / (2 * Float pi)) max: 1) h: 40 ].
	tl play: (((Smalltalk globals at: #MKTrackTo) tracker: tr from: 0 to: 2 * Float pi) dur: 3; yourself) at: 1.0.
	tl play: (((Smalltalk globals at: #MKTrackTo) tracker: tr from: 2 * Float pi to: Float pi / 2) dur: 2.5; yourself) at: 4.5.
	8 ].
"14: TransformMatchingShapes"
sections at: 14 put: [ | a b mk |
	titleBlock value: 'TransformMatchingShapes' value: 'same-shape parts move to their match; others fade out / in toward the other group'.
	mk := [:kinds :x | | g | g := M new. kinds doWithIndex: [:k :i | | m |
		m := k = 1 ifTrue: [ M circle: 55 ] ifFalse: [ k = 2 ifTrue: [ M roundRect: 110 h: 110 r: 8 ] ifFalse: [ k = 3 ifTrue: [ M regular: 3 r: 65 ] ifFalse: [ M star: 5 r: 65 inner: 28 ] ] ].
		m at: ((i - 1) * 200)@0. m stroke: (col at: #blue). m fill: ((col at: #blue) alpha: 0.7). g add: m ]. g at: x@540. g ].
	a := mk value: #(1 2 3) value: 560. b := mk value: #(3 4 1 2) value: 460.
	b leaves do: [:l | l stroke: (col at: #gold). l fill: ((col at: #gold) alpha: 0.7) ].
	tl add: a. tl add: b.
	tl play: (an value: #MKFadeIn value: a value: 0.8) at: 0.5.
	tl matchShapes: a to: b dur: 2.0 at: 2.0.
	6 ].

"15: transitions (Motion Canvas + MoviePy)"
sections at: 15 put: [ | mkScene specs cols names sh |
	mkScene := [:i :nm | | t bgm lab sh2 |
		t := (Smalltalk globals at: #MKTimeline) new. t bg: (cols at: i).
		bgm := M rect: 1920 h: 1080. bgm at: 960@540. bgm fill: (cols at: i). bgm width: 0. t add: bgm.
		lab := M text: nm size: 96. lab at: 960@(540 + 110). lab stroke: Color white. t add: lab.
		sh2 := (i odd ifTrue: [ M circle: 150 ] ifFalse: [ M regular: 6 r: 160 ]). sh2 at: 960@440. sh2 stroke: Color white. sh2 width: 10. sh2 fill: (Color white alpha: 0.25). t add: sh2.
		t play: ((an value: #MKRotate value: sh2 value: 4) angle: 3; yourself) at: 0.
		t ].
	cols := { Color r: 0.12 g: 0.2 b: 0.45. Color r: 0.45 g: 0.17 b: 0.25. Color r: 0.12 g: 0.4 b: 0.3. Color r: 0.4 g: 0.3 b: 0.1. Color r: 0.25 g: 0.15 b: 0.45. Color r: 0.1 g: 0.35 b: 0.5. Color r: 0.45 g: 0.25 b: 0.12. Color r: 0.15 g: 0.15 b: 0.2 }.
	names := #('start' 'slide top' 'fade' 'zoomIn' 'zoomOut' 'slideIn' 'wipe' 'iris').
	specs := { nil. #(#slide 0.8 #left). #(#fade 0.8). #(#zoomIn 0.9). #(#zoomOut 0.9). #(#slideIn 0.8 #right). #(#wipe 0.8). #(#iris 0.9) }.
	sh := (Smalltalk globals at: #MKShow) new.
	names doWithIndex: [:nm :i | sh add: (mkScene value: i value: nm) secs: 2.0 transition: (specs at: i) ].
	showObj := sh.
	16 ].
"16: particle systems"
sections at: 16 put: [ | ps names |
	titleBlock value: 'Particle systems' value: 'sparks  smoke  confetti  snow  rain  burst (one analytic emitter, deterministic hash, no state)'.
	names := #(#sparks #smoke #confetti #burst #snow #rain).
	names doWithIndex: [:nm :i | | p x y |
		x := 260 + (((i - 1) \\ 3) * 700). y := i > 3 ifTrue: [ 800 ] ifFalse: [ 500 ].
		p := (Smalltalk globals at: #MKParticles) preset: nm. p at: x@y. p spawnFrom: 0.3 + ((i - 1) * 0.1) duration: 8.
		nm = #snow ifTrue: [ p at: x@(y - 230) ]. nm = #rain ifTrue: [ p at: x@(y - 230) ].
		tl add: p.
		tl add: (tx value: nm asString value: 28 value: x@(y + 150) value: (col at: #grey)) ].
	8 ].
"17: code block + matrix"
sections at: 17 put: [ | code mat ar |
	titleBlock value: 'Code and matrix mobjects' value: 'syntax-coloured code (Motion Canvas style), Manim-style matrix with brackets'.
	code := M codeBlock: #('function fib(n) {' '  // recursion' '  if (n < 2) return n;' '  return fib(n - 1) + fib(n - 2);' '}' 'const x = fib(10); // 55') size: 36. code at: 330@330. tl add: code.
	mat := M matrix: #(#(1 0 2) #(3 -1 4) #(0 5 6)) size: 54 gap: 30 by: 20. mat at: 1430@460. mat stroke: Color white. mat width: 5. tl add: mat.
	tl play: ((an value: #MKTypewriter value: code value: 3.0)) at: 0.8.
	tl play: ((an value: #MKWrite value: mat value: 1.5)) at: 1.0.
	tl play: ((an value: #MKIndicate value: mat value: 1.2)) at: 4.5.
	tl play: ((an value: #MKFadeIn value: mat value: 0.5)) at: 0.8.
	7 ].
"18: text effects"
sections at: 18 put: [ | tw bi wv tl2 |
	titleBlock value: 'Text effects' value: 'Typewriter + caret, BounceIn per glyph, WaveText, textLerp (Motion Canvas)'.
	tw := M glyphText: 'Typewriter with a caret' size: 70. tw at: 960@(330 + 80). tl add: tw.
	bi := M glyphText: 'Bounce in letter by letter' size: 70. bi at: 960@(500 + 80). tl add: bi.
	wv := M glyphText: 'Wave text travels along' size: 70. wv at: 960@(670 + 80). wv leaves do: [:l | l stroke: (col at: #gold) ]. tl add: wv.
	tl2 := tx value: 'textLerp: start' value: 60 value: 960@(840 + 70) value: (col at: #green). tl add: tl2.
	tl play: (an value: #MKTypewriter value: tw value: 2.2) at: 0.6.
	tl play: (an value: #MKBounceIn value: bi value: 1.6) at: 1.2.
	tl play: (an value: #MKFadeIn value: wv value: 0.5) at: 1.8.
	tl play: (an value: #MKWaveText value: wv value: 3.6) at: 2.4.
	tl play: (((an value: #MKTextLerp value: tl2 value: 1.8) from: 'textLerp: start' to: 'textLerp: finished text'; yourself)) at: 3.4.
	7 ].

"19: light, rays, lightning (gradient glow after Gizeh ColorGradient)"
sections at: 19 put: [ | l1 l2 b1 b2 b3 |
	titleBlock value: 'Light and lightning' value: 'radial-gradient glow + rotating rays;  recursive jittered lightning with branches and flash'.
	l1 := (Smalltalk globals at: #MKLight) at: 480@560 color: (col at: #gold) radius: 230 rays: 12. tl add: l1.
	l2 := (Smalltalk globals at: #MKLight) at: 1440@560 color: (Color r: 0.4 g: 0.85 b: 1) radius: 200 rays: 18. tl add: l2.
	b1 := (Smalltalk globals at: #MKLightning) from: 900@160 to: 0@700. b1 strike: 1.6 duration: 1.0. tl add: b1.
	b2 := (Smalltalk globals at: #MKLightning) from: 1020@160 to: 0@720. b2 strike: 3.6 duration: 1.0. tl add: b2.
	tl play: (an value: #MKFadeIn value: l1 value: 0.8) at: 0.4.
	tl play: (an value: #MKFadeIn value: l2 value: 0.8) at: 0.8.
	6 ].
"20: water and shadows"
sections at: 20 put: [ | wv rp sh1 sh2 sh3 |
	titleBlock value: 'Water, ripples, shadows' value: 'layered wave surface, multi-ring ripples, drop shadows (offset + blur)'.
	wv := (Smalltalk globals at: #MKWaves) w: 1920 h: 300 color: (Color r: 0.2 g: 0.55 b: 0.9). wv at: 0@780. tl add: wv.
	rp := (Smalltalk globals at: #MKRipples) at: 1400@520 color: (Color r: 0.6 g: 0.85 b: 1) radius: 300. tl add: rp.
	sh1 := M roundRect: 260 h: 160 r: 24. sh1 at: 330@400. sh1 stroke: (col at: #gold). sh1 fill: (col at: #gold). sh1 shadow: 18@22 blur: 26 color: (Color black alpha: 0.7). tl add: sh1.
	sh2 := M circle: 90. sh2 at: 720@420. sh2 stroke: (col at: #green). sh2 fill: (col at: #green). sh2 shadow: 0@28 blur: 40 color: (Color black alpha: 0.8). tl add: sh2.
	sh3 := M star: 5 r: 100 inner: 42. sh3 at: 1030@410. sh3 stroke: (col at: #red). sh3 fill: (col at: #red). sh3 shadow: -16@20 blur: 20 color: (Color black alpha: 0.7). tl add: sh3.
	tl play: (an value: #MKFadeIn value: sh1 value: 0.8) at: 0.4.
	tl play: (an value: #MKFadeIn value: sh2 value: 0.8) at: 0.7.
	tl play: (an value: #MKFadeIn value: sh3 value: 0.8) at: 1.0.
	tl play: (((an value: #MKShift value: sh2 value: 2.0) to: 720@520; yourself)) at: 2.5.
	7 ].
"21: code diff"
sections at: 21 put: [ | oldG addG |
	titleBlock value: 'Code diff / edit' value: 'matched lines glide, removed lines turn red and fade, added lines fade in'.
	oldG := M codeBlock: #('function area(w, h) {' '  const a = w * h;' '  return a;' '}' 'area(3, 4);') size: 42. oldG at: 480@330. tl add: oldG.
	tl play: (an value: #MKFadeIn value: oldG value: 0.6) at: 0.3.
	addG := tl codeDiff: oldG to: #('function area(w, h) {' '  // rectangle' '  if (w < 0) return 0;' '  return w * h;' '}' 'area(3, 4);') size: 42 at: 2.0 dur: 2.0.
	6 ].
"22: text wrapping"
sections at: 22 put: [ | p1 p2 box |
	titleBlock value: 'Text wrapping' value: 'greedy word wrap with measured widths; left / centre / right alignment, Arabic too'.
	p1 := M new wrapped: 'The quick brown fox jumps over the lazy dog while the toolkit measures every word and wraps the paragraph at a fixed width.' width: 700 size: 40 align: #left. p1 at: 480@(330 + 46). tl add: p1. p1 leaves do: [:l | l stroke: Color white ].
	p2 := M new wrapped: 'الأدوات تقيس عرض كل كلمة وتقسم الفقرة تلقائيا الى اسطر بعرض ثابت' width: 700 size: 40 align: #right.
	p2 at: 1440@(330 + 46). tl add: p2. p2 leaves do: [:l | l stroke: (col at: #gold) ].
	box := M rect: 700 h: 460. box at: 480@(330 + 150). box stroke: ((col at: #grey) alpha: 0.4). box width: 2. tl add: box.
	tl play: (((an value: #MKFadeIn value: p1 value: 1.0) lag: 0.3; yourself)) at: 0.6.
	tl play: (((an value: #MKFadeIn value: p2 value: 1.0) lag: 0.3; yourself)) at: 1.2.
	6 ].

"23: blur pass"
sections at: 23 put: [ | shapes lab |
	titleBlock value: 'Real blur pass' value: 'box-blur on a 1/4 copy of every frame (two passes ~ gaussian): focus pull, then tilt-shift band'.
	shapes := M new.
	0 to: 5 do: [:i | | c r | c := (col at: (#(#blue #gold #green #red #blue #gold) at: i + 1)). r := i even ifTrue: [ M circle: 70 ] ifFalse: [ M roundRect: 140 h: 140 r: 20 ]. r at: (260 + (i * 280))@(420 + ((i \\ 2) * 150)). r stroke: c. r fill: (c alpha: 0.85). shapes add: r ].
	tl add: shapes.
	lab := tx value: 'SHARP  ->  BLUR  ->  SHARP  ->  TILT-SHIFT' value: 56 value: 960@800 value: Color white. tl add: lab.
	(Smalltalk globals at: #MKPostFx) install: [:t | | d s |
		d := Dictionary new.
		s := t < 1 ifTrue: [ 0 ] ifFalse: [ t < 3 ifTrue: [ 16 * ((Smalltalk globals at: #MKRate) smooth: (t - 1) / 2) ] ifFalse: [ t < 4.5 ifTrue: [ 16 ] ifFalse: [ t < 6 ifTrue: [ 16 * (1 - ((Smalltalk globals at: #MKRate) smooth: (t - 4.5) / 1.5)) ] ifFalse: [ 0 ] ] ] ].
		t >= 6.5 ifTrue: [ s := 14. d at: #focusY put: 520. d at: #focusH put: 260 ].
		s > 0.5 ifTrue: [ d at: #blur put: s ].
		d ].
	9 ].
"24: colour grading and vignette"
sections at: 24 put: [ | shapes lab |
	titleBlock value: 'Colour grading and vignette' value: 'saturation, contrast, brightness, per-channel gain (tint) and a radial vignette applied to each frame'.
	shapes := M new.
	0 to: 4 do: [:i | | c r | c := (col at: (#(#blue #gold #green #red #blue) at: i + 1)). r := M circle: 80. r at: (320 + (i * 320))@520. r stroke: c. r fill: (c alpha: 0.9). shapes add: r ].
	tl add: shapes.
	lab := tx value: 'neutral  |  warm  |  cold  |  noir  |  vivid' value: 52 value: 960@800 value: Color white. tl add: lab.
	(Smalltalk globals at: #MKPostFx) install: [:t | | d |
		d := Dictionary new.
		t < 1.5 ifTrue: [ d at: #vignette put: 0 ].
		(t >= 1.5 and: [ t < 3.5 ]) ifTrue: [ d at: #gainR put: 1.15. d at: #gainB put: 0.8. d at: #sat put: 0.9. d at: #vignette put: 0.8 ].
		(t >= 3.5 and: [ t < 5.5 ]) ifTrue: [ d at: #gainR put: 0.8. d at: #gainB put: 1.2. d at: #contrast put: 1.1. d at: #vignette put: 0.8 ].
		(t >= 5.5 and: [ t < 7.5 ]) ifTrue: [ d at: #sat put: 0. d at: #contrast put: 1.4. d at: #vignette put: 1.2 ].
		t >= 7.5 ifTrue: [ d at: #sat put: 1.7. d at: #contrast put: 1.15. d at: #vignette put: 0.5 ].
		d ].
	9.5 ].
"25: bloom / glow on text"
sections at: 25 put: [ | a b c |
	titleBlock value: 'Glow on text (bloom)' value: 'bright-pass + blur + add: real glow around any bright text or shape'.
	a := tx value: 'NEON' value: 220 value: 960@330 value: (Color r: 1 g: 0.3 b: 0.8). tl add: a.
	b := tx value: 'GLOW' value: 160 value: 960@600 value: (Color r: 0.3 g: 0.95 b: 1). tl add: b.
	c := M arText: 'توهج النص' size: 120. c at: 960@900. c stroke: (col at: #gold). tl add: c.
	tl play: (an value: #MKFadeIn value: a value: 0.8) at: 0.4.
	tl play: (an value: #MKFadeIn value: b value: 0.8) at: 1.0.
	tl play: (an value: #MKFadeIn value: c value: 0.8) at: 1.6.
	(Smalltalk globals at: #MKPostFx) install: [:t | | d |
		d := Dictionary new.
		t > 0.3 ifTrue: [ d at: #bloom put: (t < 3 ifTrue: [ 0.9 ] ifFalse: [ 0.9 + (0.5 * ((t - 3) * 4) sin) ]). d at: #bloomThr put: 120. d at: #bloomR put: 34 ].
		d ].
	6 ].
"26: springs and easings"
sections at: 26 put: [ | names rates |
	titleBlock value: 'Springs and easings' value: 'anime.js spring + elastic + bounce + cubic-bezier,  Motion Canvas spring(): same move, different rate'.
	names := #('linear' 'smooth (Manim)' 'spring anime (1,100,10)' 'spring bouncy (1,170,6)' 'spring soft (1,40,12)' 'spring MotionCanvas' 'elastic anime' 'bounce anime' 'css ease' 'steps(8)').
	rates := #(#linear: #smooth: #springAnime: #springBouncy: #springSoft: #springMC: #elasticAnime: #bounceAnime: #cssEase: #steps8:).
	names doWithIndex: [:nm :i | | lab d |
		lab := tx value: nm value: 26 value: 300@(205 + (i * 74)) value: (col at: #grey). tl add: lab.
		d := M circle: 22. d at: 560@(205 + (i * 74) + 20). d stroke: (col at: #blue). d fill: (col at: #blue). tl add: d.
		tl play: ((an value: #MKShift value: d value: 2.0) to: 1700@(205 + (i * 74) + 20); rate: (rates at: i); yourself) at: 0.8 ].
	6 ].
"27: path motion, text on a path, phase flow"
sections at: 27 put: [ | ctrl path ship dots txt |
	titleBlock value: 'Path motion, text on a path, flow field' value: 'MoveAlongPath (arc-length table + Catmull-Rom), glyphs placed and rotated on a curve, PhaseFlow vector field'.
	ctrl := { 200@500. 500@300. 800@520. 1100@330. 1400@560. 900@720. 400@700 }.
	path := M polyline: ((Smalltalk globals at: #MKPathUtil) sample: ctrl closed: false per: 24). path stroke: ((col at: #grey) alpha: 0.5). path width: 3. tl add: path.
	ship := M regular: 3 r: 24. ship at: 200@500. ship stroke: (col at: #gold). ship fill: (col at: #gold). tl add: ship.
	tl play: ((((Smalltalk globals at: #MKFollowPath) on: ship) path: ctrl closed: false; orient: true; dur: 4.0; rate: #smooth:; yourself)) at: 0.8.
	txt := M textAlong: 'Text follows any curve' size: 54 points: { 160@900. 600@780. 1000@980. 1400@800. 1760@900 } closed: false from: 0.0 to: 1.0.
	tl add: txt. tl rotateAlong: txt.
	tl play: ((an value: #MKFadeIn value: txt value: 1.2) lag: 0.1; yourself) at: 1.0.
	dots := M new.
	0 to: 7 do: [:i | | d | d := M dot: 9. d at: (1500 + ((i \\ 4) * 80))@(280 + ((i // 4) * 120)). d fill: (col at: #green). d stroke: (col at: #green). dots add: d ].
	tl add: dots.
	dots children do: [:d | tl play: ((((Smalltalk globals at: #MKPhaseFlow) on: d) field: [:p | | q | q := p - (1700@500). ((q y negated) @ q x) * 1.4 / 100 * 60 ] virtual: 0.9; dur: 5.0; rate: #linear:; yourself)) at: 0.5 ].
	7 ].
"28: intra-line code diff"
sections at: 28 put: [ | oldG addG |
	titleBlock value: 'Intra-line code diff' value: 'changed lines are paired by tokens: common tokens glide, removed tokens go red, new tokens appear green'.
	oldG := M codeBlock: #('function area(w, h) {' '  const a = w * h;' '  return a + 1;' '}' 'area(3, 4);') size: 42. oldG at: 480@330. tl add: oldG.
	tl play: (an value: #MKFadeIn value: oldG value: 0.6) at: 0.3.
	addG := tl codeDiffTokens: oldG to: #('function area(width, h) {' '  const a = width * h * 2;' '  return a;' '}' 'area(3, 4);') size: 42 at: 2.0 dur: 2.0.
	7 ].

"29: code explanation walkthrough"
sections at: 29 put: [ | tour end CT |
	CT := Smalltalk globals at: #MKCodeTour.
	[ | h1 h2 | h1 := tx value: 'Code explanation toolkit' value: 54 value: 960@70 value: (col at: #gold). h2 := tx value: 'typing at a readable speed, dim others, highlight, callouts, value badges, zoom, pace from narration length' value: 26 value: 960@130 value: (col at: #grey). tl addFixed: h1. tl addFixed: h2 ] value.
	tour := CT on: tl lines: #('function search(list, target) {' '  let lo = 0, hi = list.length - 1;' '  while (lo <= hi) {' '    const mid = (lo + hi) >> 1;' '    if (list[mid] === target) return mid;' '    if (list[mid] < target) lo = mid + 1;' '    else hi = mid - 1;' '  }' '  return -1;' '}') size: 36 at: 170@330.
	tour yOffset: 8.
	end := tour typeAt: 0.8 cps: 26.
	tour cursorTo: end + 0.6.
	tour step: { #lines -> #(2). #say -> 'We keep two pointers: low starts at zero, high at the last index.'. #marks -> { { 2. 'lo = 0' }. { 2. 'hi = list.length - 1' } }. #values -> { { 2. 'lo=0  hi=6' } } } asDictionary.
	tour step: { #lines -> #(3 4). #say -> 'Each round looks at the middle of the remaining range.'. #note -> 'middle index'. #values -> { { 4. 'mid = 3' } }. #zoom -> 1.25 } asDictionary.
	tour step: { #lines -> #(5). #say -> 'If the middle item is the target, we are done.'. #note -> 'found: return'. #marks -> { { 5. '===' } }. #zoom -> 1.25 } asDictionary.
	tour step: { #lines -> #(6 7). #say -> 'Otherwise we throw away the half that cannot contain it.'. #note -> 'discard half'. #values -> { { 6. 'lo = 4' } } } asDictionary.
	tour step: { #lines -> #(9). #say -> 'When the pointers cross, the item is not in the list.'. #note -> 'not found' } asDictionary.
	tour step: { #say -> 'That is binary search: halve the range every step.' } asDictionary.
	tour finish ].

"30: debugging walkthrough: scrolling view, evaluated values, squiggle, output panel, Arabic caption"
sections at: 30 put: [ | tour end CT total cnt |
	CT := Smalltalk globals at: #MKCodeTour.
	[ | h1 h2 | h1 := tx value: 'Debugging walkthrough' value: 54 value: 960@60 value: (col at: #gold). h2 := tx value: 'scrolling view, values evaluated from a real run, error squiggle, output panel, Arabic caption' value: 26 value: 960@120 value: (col at: #grey). tl addFixed: h1. tl addFixed: h2 ] value.
	total := 0. cnt := 0. #(4 -2 8) do: [:n | cnt := cnt + 1. n < 0 ifFalse: [ total := total + n ] ].
	tour := CT on: tl lines: #('function average(nums) {' '  let total = 0;' '  for (const n of nums) {' '    if (n < 0) continue;' '    total += n;' '  }' '  const count = nums.length;' '  // BUG: counts skipped values too' '  return total / count;' '}' '// run it' 'average([4, -2, 8]);' 'average([]);') size: 28 at: 300@215.
	tour yOffset: 6. tour view: 8.
	end := tour typeAt: 0.8 cps: 40.
	tour cursorTo: end + 0.5.
	tour step: { #lines -> #(2 3 4 5). #say -> 'We loop over every number and add it to the total, skipping negatives.'. #values -> { { 5. [ 'total = ', total printString ] } }. #note -> 'skip negatives' } asDictionary.
	tour step: { #lines -> #(7 8 9). #say -> 'But the divisor counts every item, including the skipped one.'. #values -> { { 7. [ 'count = ', cnt printString ] } }. #note -> 'wrong divisor' } asDictionary.
	tour squiggle: 9 token: 'count' from: tour cursorValue - 4 to: tour cursorValue + 3 message: 'expected 2, got 3'.
	tour step: { #lines -> #(9). #say -> 'العداد يحسب القيم المتجاوزة ايضا، فالنتيجة خاطئة.'. #note -> 'المقسوم عليه خاطئ' } asDictionary.
	tour panel: { '$ node average.js'. 'FAIL  average([4,-2,8]) = 4, expected 6'. 'PASS  average([]) = NaN handled' } from: tour cursorValue - 1.5 gap: 0.8.
	tour step: { #lines -> #(12 13). #say -> 'Running it confirms the bug.' } asDictionary.
	tour finish ].
"31: before / after panes"
sections at: 31 put: [ | l r CT e1 e2 chip1 chip2 |
	CT := Smalltalk globals at: #MKCodeTour.
	titleBlock value: 'Before / after panes' value: 'two tours side by side with the same step timing; chips label each pane'.
	l := CT on: tl lines: #('for (i = 0; i < list.length; i++) {' '  total += list[i];' '}' 'console.log(total);') size: 26 at: 110@330.
	r := CT on: tl lines: #('const total = list.reduce(' '  (a, b) => a + b, 0' ');' 'console.log(total);') size: 26 at: 1060@330.
	l yOffset: 5. r yOffset: 5.
	chip1 := tx value: 'BEFORE' value: 36 value: 480@200 value: (col at: #red). tl add: chip1.
	chip2 := tx value: 'AFTER' value: 36 value: 1430@200 value: (col at: #green). tl add: chip2.
	e1 := l typeAt: 0.6 cps: 30. e2 := r typeAt: 0.6 cps: 30.
	l cursorTo: (e1 max: e2) + 0.4. r cursorTo: (e1 max: e2) + 0.4.
	l step: { #lines -> #(1 2 3). #say -> 'The old version manages the index by hand.'. #hold -> 4.5. } asDictionary.
	r step: { #lines -> #(1 2 3). #hold -> 4.5. } asDictionary.
	l step: { #lines -> #(4). #hold -> 3.0 } asDictionary.
	r step: { #lines -> #(4). #hold -> 3.0 } asDictionary.
	l finish. r finish ].
"32: tabs"
sections at: 32 put: [ | a b CT t1 t2 ul ca cb |
	CT := Smalltalk globals at: #MKCodeTour.
	titleBlock value: 'Multi-file tabs' value: 'tab chips, the active tab switches and the other file fades in'.
	a := CT on: tl lines: #('import { square } from "./util";' 'console.log(square(7));') size: 34 at: 380@400.
	b := CT on: tl lines: #('export function square(x) {' '  return x * x;' '}') size: 34 at: 380@400.
	ca := tx value: 'main.js' value: 30 value: 520@260 value: Color white. tl add: ca.
	cb := tx value: 'util.js' value: 30 value: 760@260 value: (col at: #grey). tl add: cb.
	ul := M rect: 150 h: 5. ul at: 520@(300). ul stroke: (col at: #gold). ul fill: (col at: #gold). tl add: ul.
	a visibleFrom: 0.1 to: 8. b visibleFrom: 8.2 to: nil.
	t1 := a typeAt: 0.6 cps: 22. a cursorTo: t1 + 0.3.
	a step: { #lines -> #(2). #say -> 'main calls square from the util file.'. #hold -> 4.5. #marks -> { { 2. 'square' } } } asDictionary.
	a finish.
	tl play: (((an value: #MKShift value: ul value: 0.5) to: 760@300; yourself)) at: 7.8.
	tl play: (((an value: #MKRecolor value: ca value: 0.5) to: (col at: #grey); yourself)) at: 7.8.
	tl play: (((an value: #MKRecolor value: cb value: 0.5) to: Color white; yourself)) at: 7.8.
	t2 := b typeAt: 8.4 cps: 22. b cursorTo: t2 + 0.3.
	b step: { #lines -> #(2). #say -> 'Here is the function: it multiplies x by itself.'. #hold -> 4.5. #values -> { { 2. [ 7 * 7 ] } } } asDictionary.
	b finish ].
"33: stagger and filter masks"
sections at: 33 put: [ | dots dl card cl |
	titleBlock value: 'Stagger and filter masks' value: 'GSAP-style stagger from the centre (grid);  blur outside a rectangle, then grade only inside it'.
	dots := OrderedCollection new.
	0 to: 39 do: [:i | | d | d := M circle: 26. d at: (360 + ((i \\ 8) * 170))@(300 + ((i // 8) * 140)). d stroke: (col at: #blue). d fill: ((col at: #blue) alpha: 0.9). tl add: d. dots add: d ].
	dl := (Smalltalk globals at: #MKStagger) delays: 40 cols: 8 from: #center amount: 1.6 ease: #smooth:.
	dots doWithIndex: [:d :i | tl play: (((an value: #MKFadeIn value: d value: 0.5) scale: 0.3; yourself)) at: 0.5 + (dl at: i) ].
	card := M roundRect: 400 h: 240 r: 30. card at: 960@540. card stroke: (col at: #gold). card fill: (col at: #gold). tl add: card.
	cl := tx value: 'FOCUS' value: 90 value: 960@520 value: (Color r: 0.1 g: 0.1 b: 0.2). tl add: cl.
	tl play: (an value: #MKFadeIn value: card value: 0.6) at: 3.0. tl play: (an value: #MKFadeIn value: cl value: 0.6) at: 3.0.
	(Smalltalk globals at: #MKPostFx) install: [:t | | d |
		d := Dictionary new.
		t >= 3.4 ifTrue: [ d at: #rx0 put: 760. d at: #rx1 put: 1160. d at: #ry0 put: 420. d at: #ry1 put: 660. t < 6.0 ifTrue: [ d at: #blur put: 12. d at: #outside put: true ] ifFalse: [ d at: #sat put: 0. d at: #contrast put: 1.3 ] ].
		d ].
	8 ].

"34: terminal + file tree"
sections at: 34 put: [ | T ys end |
	T := Smalltalk globals at: #MKDevVisuals.
	titleBlock value: 'Terminal and file tree' value: 'typed commands at a readable speed, coloured output, file tree with a highlighted row'.
	end := T terminal: tl lines: { '$ npm test'. 'running 3 suites...'. 'PASS  src/math.test.js'. 'FAIL  src/list.test.js'. '$ git status'. 'modified: src/list.js' } at: 90@230 size: 36 start: 0.6 cps: 24 gap: 0.5.
	ys := T fileTree: tl entries: { {0. 'project'. #dir}. {1. 'src'. #dir}. {2. 'math.js'. #file}. {2. 'list.js'. #file}. {1. 'test'. #dir}. {2. 'list.test.js'. #file}. {1. 'package.json'. #file} } at: 1250@300 size: 34 start: 1.0 gap: 0.35.
	T rowBar: tl at: 1480@((ys at: 'list.js') + 8) width: 560 height: 52 from: 6.5 to: nil color: (col at: #gold).
	10 ].
"35: call stack, array, linked list"
sections at: 35 put: [ | T cells ptr |
	T := Smalltalk globals at: #MKDevVisuals.
	titleBlock value: 'Call stack and memory' value: 'frames push and pop, array cells with indices and a moving pointer, linked list'.
	T stack: tl frames: #('main()' 'fib(3)' 'fib(2)' 'fib(1)') at: 330@900 width: 360 size: 30 push: #(0.6 1.4 2.2 3.0) pop: { nil. 7.0. 6.2. 5.2 }.
	cells := T cells: tl values: #(5 12 7 3 9) at: 800@360 cell: 110 start: 1.0 gap: 0.3.
	ptr := T pointer: tl label: 'i' at: 800@470 color: (col at: #green).
	tl play: (((an value: #MKShift value: ptr value: 0.5) by: 110@0; yourself)) at: 3.0.
	tl play: (((an value: #MKShift value: ptr value: 0.5) by: 110@0; yourself)) at: 4.0.
	tl play: (((an value: #MKShift value: ptr value: 0.5) by: 110@0; yourself)) at: 5.0.
	T linked: tl values: #(3 8 1) at: 800@760 cell: 110 start: 2.5 gap: 0.6.
	8 ].
"36: sequence and request/response + JSON viewer"
sections at: 36 put: [ | T js |
	T := Smalltalk globals at: #MKDevVisuals.
	titleBlock value: 'Request / response flow' value: 'sequence diagram with travelling packets, and a JSON response viewer'.
	T sequence: tl actors: #('Browser' 'API' 'Database') messages: { {1. 2. 'GET /users/7'}. {2. 3. 'SELECT user'}. {3. 2. 'row 7'}. {2. 1. '200 OK'} } at: 60@230 width: 1100 height: 640 start: 0.4 gap: 1.3.
	js := M codeBlock: #('{' '  "id": 7,' '  "name": "Ali",' '  "roles": ["admin"],' '  "active": true' '}') size: 34. js at: 1250@420. tl add: js.
	tl play: (an value: #MKFadeIn value: js value: 0.8) at: 5.8.
	9 ].
"37: git graph + diff view"
sections at: 37 put: [ | T pts |
	T := Smalltalk globals at: #MKDevVisuals.
	titleBlock value: 'Git graph and diff view' value: 'branches and a merge drawn commit by commit; unified line diff with + / - rows'.
	pts := T git: tl commits: { {'a1'. 0. 0. #()}. {'b2'. 0. 1. #('a1')}. {'c3'. 1. 2. #('b2')}. {'d4'. 0. 2. #('b2')}. {'e5'. 1. 3. #('c3')}. {'f6'. 0. 4. #('d4' 'e5')} } at: 130@440 dx: 150 dy: 130 start: 0.6 gap: 0.7.
	T diff: tl old: #('function sum(a, b) {' '  return a + b;' '}') new: #('function sum(a, b, c) {' '  return a + b + c;' '}' '// tested') at: 1050@380 size: 28 start: 2.0 gap: 0.5.
	8 ].
"38: tree layout + sorting bars"
sections at: 38 put: [ | T ch bars arr vals tt |
	T := Smalltalk globals at: #MKDevVisuals.
	titleBlock value: 'Tree layout and algorithm step-through' value: 'Manim/Sage tidy-tree layout for a search tree; bubble sort swaps animated from a real run'.
	ch := Dictionary new. ch at: 8 put: #(3 10); at: 3 put: #(1 6); at: 10 put: #(14); at: 6 put: #(4 7); at: 14 put: #(13).
	T tree: tl children: ch root: 8 at: 250@280 dx: 95 dy: 120 start: 0.5 gap: 0.4.
	bars := T bars: tl values: #(5 3 8 1 9 2) at: 1050@880 width: 110 maxH: 400.
	arr := bars asOrderedCollection. vals := #(5 3 8 1 9 2) asOrderedCollection. tt := 1.5.
	1 to: 5 do: [:pass | 1 to: 6 - pass do: [:j | (vals at: j) > (vals at: j + 1) ifTrue: [ | a b va |
		a := arr at: j. b := arr at: j + 1.
		tl play: (((an value: #MKShift value: a value: 0.4) by: 110@0; yourself)) at: tt.
		tl play: (((an value: #MKShift value: b value: 0.4) by: -110@0; yourself)) at: tt.
		tl play: (((an value: #MKRecolor value: a value: 0.3) to: (col at: #gold); yourself)) at: tt.
		arr at: j put: b. arr at: j + 1 put: a. va := vals at: j. vals at: j put: (vals at: j + 1). vals at: j + 1 put: va. tt := tt + 0.55 ] ] ].
	tt + 1.5 ].
"39: flowchart + state machine (dagre-style layout)"
sections at: 39 put: [ | T info |
	T := Smalltalk globals at: #MKDiagrams.
	titleBlock value: 'Flowchart and state machine' value: 'dagre ranks + barycenter order, orthogonal rounded edges; gold ring walks the states'.
	info := T flow: tl nodes: { {'s'. 'Start'. #round}. {'a'. 'Read input'. #box}. {'b'. 'Valid?'. #diamond}. {'c'. 'Save'. #box}. {'d'. 'Show error'. #box}. {'e'. 'Done'. #round} } edges: { {'s'. 'a'}. {'a'. 'b'}. {'b'. 'c'. 'yes'}. {'b'. 'd'. 'no'}. {'c'. 'e'}. {'d'. 'e'}. {'d'. 'a'. 'retry'} } at: 520@250 size: 30 start: 0.4 gap: 0.5.
	T walk: tl nodes: #('s' 'a' 'b' 'd' 'a' 'b' 'c' 'e') info: info from: 3.6 gap: 0.6.
	info := T flow: tl nodes: { {'i'. 'Idle'. #round}. {'r'. 'Running'. #round}. {'p'. 'Paused'. #round}. {'x'. 'Stopped'. #round} } edges: { {'i'. 'r'. 'start'}. {'r'. 'p'. 'pause'}. {'r'. 'x'. 'stop'}. {'p'. 'x'. 'stop'}. {'p'. 'r'. 'resume'} } at: 1400@330 size: 30 start: 0.8 gap: 0.5.
	T walk: tl nodes: #('i' 'r' 'p' 'r' 'x') info: info from: 3.6 gap: 0.7.
	9 ].
"40: sequence v2 + auto git graph"
sections at: 40 put: [ | T |
	T := Smalltalk globals at: #MKDiagrams.
	titleBlock value: 'Sequence with activations, auto git graph' value: 'self call + nested activation bars; git layout from branch names; rounded branch and merge curves'.
	T sequence: tl actors: #('Browser' 'Server' 'Database') messages: { {1. 2. 'GET /user'. #call}. {2. 2. 'check token'. #self}. {2. 3. 'SELECT'. #call}. {3. 2. 'row'. #return}. {2. 1. '200 JSON'. #return} } at: 60@240 width: 900 height: 620 start: 0.4 gap: 0.9.
	T gitAuto: tl commits: { {'c1'. 'main'. #()}. {'c2'. 'main'. #('c1')}. {'f1'. 'feature'. #('c2')}. {'c3'. 'main'. #('c2')}. {'f2'. 'feature'. #('f1')}. {'h1'. 'hotfix'. #('c3')}. {'m1'. 'main'. #('c3' 'f2')}. {'m2'. 'main'. #('m1' 'h1')} } at: 1130@420 dx: 88 dy: 120 start: 0.8 gap: 0.55.
	8 ].
"41: table viewer + network layers"
sections at: 41 put: [ | T |
	T := Smalltalk globals at: #MKDiagrams.
	titleBlock value: 'Table viewer and network layers' value: 'CSV-style table with flashed cells; packet travels down the layer stack'.
	T table: tl rows: { #('id' 'name' 'score'). #(1 'Ali' 92). #(2 'Sara' 78). #(3 'Omar' 85). #(4 'Mona' 99) } at: 90@330 colW: 190 size: 32 start: 0.4 gap: 0.35 highlight: { {4. 3}. {2. 2} }.
	T layers: tl names: #('Application' 'Transport' 'Network' 'Link') notes: #('HTTP request' '+ TCP header (ports)' '+ IP header (addresses)' '+ Ethernet frame (MAC)') at: 900@330 width: 360 size: 30 start: 0.5 gap: 0.6.
	8 ].
"42: timeline"
sections at: 42 put: [ | T |
	T := Smalltalk globals at: #MKDiagrams.
	titleBlock value: 'Timeline with milestones' value: 'line, markers and alternating labels'.
	T timeline: tl milestones: { {0. '2019'. 'Idea'}. {0.22. '2020'. 'Prototype'}. {0.45. '2021'. 'Beta'}. {0.7. '2023'. 'Launch'}. {1. '2025'. 'v2'} } at: 220@560 width: 1480 start: 0.4 gap: 0.7.
	6 ].
"99: metrics test"
sections at: 99 put: [ | a b c d e |
	a := M text: 'HEx' size: 100. a at: 300@540. a stroke: Color white. tl add: a.
	b := M text: 'HEx' size: 100. b mono. b at: 800@540. b stroke: Color white. tl add: b.
	c := M arText: 'مكتبة' size: 100. c at: 1300@540. c stroke: Color white. tl add: c.
	d := M text: 'HEx' size: 50. d at: 300@840. d stroke: Color white. tl add: d.
	e := M text: 'HEx' size: 50. e mono. e at: 800@840. e stroke: Color white. tl add: e.
	tl add: ((M arText: 'مكتبة' size: 50) at: 1300@840; stroke: Color white; yourself).
	1 ].
"43: axes + function plot + brace + badges"
sections at: 43 put: [ | T map |
	T := Smalltalk globals at: #MKCharts.
	titleBlock value: 'Axes, function plot and annotations' value: 'd3 nice ticks, drawn-on curves, braces, underline and step badges'.
	map := T axes: tl x: #(0 6.3) y: #(-1 1) at: 200@820 size: #(1000 520) count: 6 start: 0.3.
	T plot: tl map: map fn: [:x | x sin] x: #(0 6.3) color: (col at: #blue) start: 1.0 dur: 2.0.
	T plot: tl map: map fn: [:x | (x * 1.5) cos * 0.6] x: #(0 6.3) color: (col at: #gold) start: 3.2 dur: 2.0.
	T brace: tl from: 1320@330 to: 1320@730 depth: 40 side: -1 color: (col at: #green) label: 'one period' size: 32 start: 5.4.
	T badge: tl number: 1 at: 1380@870 color: (col at: #blue) start: 5.8.
	T badge: tl number: 2 at: 1380@960 color: (col at: #gold) start: 6.2.
	T underline: tl from: 1440@900 to: 1760@900 color: (col at: #blue) start: 6.0.
	T underline: tl from: 1440@990 to: 1760@990 color: (col at: #gold) start: 6.4.
	8.5 ].
"44: bar chart + bullets + network"
sections at: 44 put: [ | T e |
	T := Smalltalk globals at: #MKCharts.
	titleBlock value: 'Bar chart, bullet list and force network' value: 'axes with nice ticks, bars grow in turn; slide bullets (Arabic right aligned); d3-force style layout'.
	e := T barChart: tl values: #(12 30 22 41 35) labels: #('Mon' 'Tue' 'Wed' 'Thu' 'Fri') at: 140@620 size: #(620 330) start: 0.3.
	T bullets: tl items: #('Fast to read' 'Pace set by narration' 'مرتبة وواضحة') at: 140@770 width: 700 size: 42 start: 2.5 gap: 0.8.
	T network: tl labels: #('A' 'B' 'C' 'D' 'E' 'F' 'G') edges: #(#(1 2) #(1 3) #(2 4) #(3 4) #(4 5) #(5 6) #(5 7)) at: 1360@560 radius: 240 start: 0.5 gap: 0.18.
	9 ].
"45: flow long-edge routing + bar chart without index ticks"
sections at: 45 put: [ | T T3 info |
	T := Smalltalk globals at: #MKDiagrams. T3 := Smalltalk globals at: #MKCharts.
	titleBlock value: 'Long edges route around nodes, clean bar chart' value: 'skip-rank edges use a side lane; bar chart x axis shows only category names'.
	info := T flow: tl nodes: { {'i'. 'Idle'. #round}. {'r'. 'Running'. #round}. {'p'. 'Paused'. #round}. {'x'. 'Stopped'. #round} } edges: { {'i'. 'r'. 'start'}. {'r'. 'p'. 'pause'}. {'r'. 'x'. 'stop'}. {'p'. 'x'. 'stop'} } at: 480@290 size: 30 start: 0.4 gap: 0.5.
	T3 barChart: tl values: #(8 14 9 21) labels: #('Q1' 'Q2' 'Q3' 'Q4') at: 1050@820 size: #(640 420) start: 0.5.
	7 ].
"46: network with following edges + grid / flex / cards"
sections at: 46 put: [ | T3 T4 pts xs |
	T3 := Smalltalk globals at: #MKCharts. T4 := Smalltalk globals at: #MKWidgets.
	titleBlock value: 'Moving network, grid and flex layout' value: 'edges follow nodes; Manim-style grid points; CSS flex justify (between)'.
	T3 network: tl labels: #('A' 'B' 'C' 'D' 'E' 'F') edges: #(#(1 2) #(2 3) #(3 4) #(4 1) #(4 5) #(5 6)) at: 480@480 radius: 220 start: 0.4 gap: 0.06.
	pts := T4 gridPoints: 4 cols: 2 cell: #(300 130) gap: #(30 30) at: 1400@400.
	#(#('Fast' 'pace by narration') #('Clear' 'one idea per card') #('Exact' 'real glyph centring') #('Free' 'MIT sources')) doWithIndex: [:cd :i | T4 card: tl title: cd first body: cd last at: (pts at: i) size: #(300 130) start: 1.0 + (i * 0.3)].
	xs := T4 flexXs: #(160 160 160) in: 920 gap: 20 justify: #between at: 880.
	xs doWithIndex: [:x :i | | b | b := (Smalltalk globals at: #MKDevVisuals) box: 160 h: 90 at: x@830 stroke: (col at: #gold) fill: ((col at: #gold) alpha: 0.2). tl add: b. (Smalltalk globals at: #MKDevVisuals) fade: b tl: tl from: 2.5 + (i * 0.2) to: nil].
	8 ].
"47: donut, counter, progress, tracker"
sections at: 47 put: [ | T3 T4 map |
	T3 := Smalltalk globals at: #MKCharts. T4 := Smalltalk globals at: #MKWidgets.
	titleBlock value: 'Donut, counter, progress and tracker' value: 'd3 pie angles; counting number; progress bar; dot riding a curve'.
	T4 donut: tl values: #(45 25 20 10) labels: #('Code' 'Docs' 'Tests' 'Other') at: 480@520 outer: 220 inner: 120 start: 0.4 gap: 0.5.
	T4 counter: tl to: 1280 at: 480@520 size: 60 color: Color white start: 0.6 dur: 2.0 suffix: ''.
	T4 progress: tl at: 1250@330 width: 520 value: 0.72 start: 1.0 dur: 2.5.
	map := T3 axes: tl x: #(0 6.3) y: #(-1 1) at: 1000@900 size: #(800 300) count: 6 start: 0.5.
	T3 plot: tl map: map fn: [:x | x sin] x: #(0 6.3) color: (col at: #blue) start: 1.0 dur: 0.01.
	T4 lineTracker: tl map: map fn: [:x | x sin] x: #(0 6.3) color: (col at: #gold) start: 1.2 dur: 4.0.
	7 ].
"48: transitions"
sections at: 48 put: [ | T4 T5 a b c |
	T4 := Smalltalk globals at: #MKWidgets. T5 := Smalltalk globals at: #MKTransitions.
	a := M text: 'Scene A' size: 110. a at: 960@(540 + 126). a stroke: (col at: #blue). tl add: a. T4 show: a tl: tl from: 0.01 to: 1.8.
	T5 wipe: tl dir: #left at: 1.0 dur: 1.6 color: (Color r: 0.1 g: 0.16 b: 0.3).
	b := M text: 'Scene B' size: 110. b at: 960@(540 + 126). b stroke: (col at: #gold). tl add: b. T4 show: b tl: tl from: 1.8 to: 4.6.
	T5 iris: tl at: 3.8 dur: 1.6 color: (Color r: 0.1 g: 0.16 b: 0.3).
	c := M text: 'Scene C' size: 110. c at: 960@(540 + 126). c stroke: (col at: #green). tl add: c. T4 show: c tl: tl from: 4.6 to: nil.
	T5 wipe: tl dir: #up at: 6.2 dur: 1.4 color: (Color r: 0.1 g: 0.16 b: 0.3).
	8.5 ].
"49: title card, lower third, token fly, equation"
sections at: 49 put: [ | T5 xs bx |
	T5 := Smalltalk globals at: #MKTransitions.
	T5 titleCard: tl title: 'How a Stack Works' sub: 'push, pop and the call stack' at: 960@250 start: 0.3.
	T5 lowerThird: tl name: 'Dr. Sara Ahmed' role: 'Computer Science' at: 80@1000 start: 1.5 dur: 3.5.
	T5 tokenFly: tl text: 'square' size: 40 from: 400@480 to: 1100@480 color: (col at: #gold) start: 2.0 dur: 1.2.
	bx := (Smalltalk globals at: #MKDevVisuals) box: 220 h: 80 at: 1100@480 stroke: (col at: #gold) fill: ((col at: #gold) alpha: 0.15). tl add: bx. (Smalltalk globals at: #MKDevVisuals) fade: bx tl: tl from: 2.0 to: nil.
	xs := (Smalltalk globals at: #MKMathVisuals) equation: tl parts: { 'E'. '='. 'm'. 'c2'. '+'. {'a'. 'b+1'} } at: 960@800 size: 90 start: 3.5 gap: 0.5.
	8 ].
"50: push slide + cross fade between scenes"
sections at: 50 put: [ | T5 mk sa sb sc |
	T5 := Smalltalk globals at: #MKTransitions.
	mk := [:txt :c :sub | | g a b | g := OrderedCollection new.
		a := M text: txt size: 110. a at: 960@(450 + 126). a stroke: c. tl add: a. g add: a.
		b := M text: sub size: 44. b at: 960@(640 + 50). b stroke: Color white. tl add: b. g add: b. g ].
	sa := mk value: 'Scene A' value: (col at: #blue) value: 'slides out to the left'.
	sb := mk value: 'Scene B' value: (col at: #gold) value: 'cross-fades into the next'.
	sc := mk value: 'Scene C' value: (col at: #green) value: 'done'.
	T5 pushSlide: tl out: sa in: sb dir: -1@0 at: 1.5 dur: 1.0.
	T5 crossFade: tl out: sb in: sc at: 4.5 dur: 1.2.
	8 ].
"51: equation sup/sub + matrix + probability tree"
sections at: 51 put: [ | T5 |
	T5 := Smalltalk globals at: #MKTransitions.
	titleBlock value: 'Superscripts, matrix and probability tree' value: 'equation script parts; matrix with brackets and a ringed cell; tree with path probabilities'.
	(Smalltalk globals at: #MKMathVisuals) equation: tl parts: { 'E'. '='. 'm'. {'c'. #sup. '2'}. '+'. {'x'. #sub. 'i'} } at: 480@330 size: 80 start: 0.4 gap: 0.4.
	(Smalltalk globals at: #MKMathVisuals) matrix: tl rows: #(#(1 2 3) #(4 5 6) #(7 8 9)) at: 480@720 cell: #(110 80) size: 44 start: 1.0 gap: 0.08 hl: #(2 3).
	(Smalltalk globals at: #MKMathVisuals) probTree: tl root: 'Start' branches: { {'Rain'. 0.3. { {'Late'. 0.6}. {'On time'. 0.4} }}. {'Dry'. 0.7. { {'Late'. 0.1}. {'On time'. 0.9} }} } at: 900@560 dx: 290 dy: 150 start: 0.8 gap: 0.5.
	9 ].
"52: number line + intervals, Venn, matrix-vector step-through"
sections at: 52 put: [ | T6 nl nl2 blue gold green red |
	T6 := Smalltalk globals at: #MKMathVisuals.
	blue := Color r: 0.4 g: 0.7 b: 1. gold := Color r: 0.95 g: 0.78 b: 0.3. green := Color r: 0.5 g: 0.9 b: 0.6. red := Color r: 1 g: 0.45 b: 0.45.
	titleBlock value: 'Number line, Venn and matrix times vector' value: 'ticks with labels, open and closed intervals, overlapping sets, a step-by-step product'.
	nl := T6 numberLine: tl lo: -4 hi: 6 at: 480@330 len: 760 step: 0.5 major: 1 start: 0.3.
	T6 interval: tl on: nl from: -3 to: 2 openLo: false openHi: true y: 330 color: blue label: '[-3, 2)' start: 1.0.
	T6 interval: tl on: nl from: 1 to: 5 openLo: true openHi: false y: 270 color: gold label: '(1, 5]' start: 1.8.
	T6 venn: tl sets: { {'Even'. blue. 1250@330. 130}. {'Prime'. green. 1420@330. 130} } notes: { {'2'. 1335@330. Color white}. {'4 6 8'. 1180@330. blue}. {'3 5 7'. 1490@330. green} } start: 0.8 gap: 0.6.
	T6 matVec: tl rows: #(#(1 2) #(3 4) #(5 6)) vec: #(7 8) at: 960@760 start: 1.0 gap: 1.4.
	10 ].
"53: spreadsheet formulas + algebra chain"
sections at: 53 put: [ | T7 sh gold blue green |
	T7 := Smalltalk globals at: #MKSheets.
	gold := Color r: 0.95 g: 0.78 b: 0.3. blue := Color r: 0.4 g: 0.8 b: 1. green := Color r: 0.5 g: 0.9 b: 0.6.
	titleBlock value: 'Spreadsheet formulas and an algebra chain' value: 'formula bar, range boxes, filled results; solving step by step with notes'.
	sh := T7 sheet: tl data: { #(3 12 nil). #(5 8 nil). #(2 15 nil). #(nil nil nil) } at: 80@300 cell: #(150 70) size: 32 start: 0.3.
	1 to: 3 do: [:i | | t0 vals |
		t0 := 1 + ((i - 1) * 1.6). vals := #(#(3 12) #(5 8) #(2 15)) at: i.
		T7 formulaBar: tl text: '=A', i printString, '*B', i printString at: 480@210 w: 700 start: t0 until: t0 + 1.6.
		T7 rangeBox: tl sheet: sh from: {i. 1} to: {i. 1} color: gold start: t0 until: t0 + 1.6.
		T7 rangeBox: tl sheet: sh from: {i. 2} to: {i. 2} color: blue start: t0 until: t0 + 1.6.
		T7 cellAt: tl sheet: sh row: i col: 3 text: (vals first * vals last) printString color: green start: t0 + 1 ].
	T7 formulaBar: tl text: '=SUM(C1:C3)' at: 480@210 w: 700 start: 5.8 until: 8.5.
	T7 rangeBox: tl sheet: sh from: {1. 3} to: {3. 3} color: green start: 5.8 until: 8.5.
	T7 cellAt: tl sheet: sh row: 4 col: 3 text: '106' color: gold start: 6.8.
	(Smalltalk globals at: #MKMathVisuals) solveChain: tl steps: { {'2x + 3 = 11'. nil}. {'2x = 8'. 'subtract 3'}. {'x = 4'. 'divide by 2'} } at: 1320@360 size: 56 start: 1.0 gap: 1.6.
	10 ].
"54: scene stitcher, 3 scenes, push then fade"
sections at: 54 put: [ | T7 mk sa sb sc |
	T7 := Smalltalk globals at: #MKSheets.
	mk := [:txt :c :sub | | g a b | g := OrderedCollection new.
		a := M text: txt size: 110. a at: 960@(450 + 126). a stroke: c. tl add: a. g add: a.
		b := M text: sub size: 44. b at: 960@(640 + 50). b stroke: Color white. tl add: b. g add: b. g ].
	sa := mk value: 'Intro' value: (col at: #blue) value: 'push to the left'.
	sb := mk value: 'Demo' value: (col at: #gold) value: 'then cross-fade'.
	sc := mk value: 'Outro' value: (col at: #green) value: 'stitched in one call'.
	((Smalltalk globals at: #MKTransitions) stitch: tl scenes: { sa. sb. sc } kinds: #(#push #fade) hold: #(2.5 2.5 2) dur: 1 start: 0) + 1 ].
secs := (sections at: sel) value.
out := (OSEnvironment current at: 'MK_REPO' ifAbsent: [ FileSystem workingDirectory fullName ]), '/out/gallery_s', sel printString, '.mp4'.
stillAt := OSEnvironment current at: 'MK_STILL_AT' ifAbsent: [ nil ].
stillAt isNil ifTrue: [
	(Smalltalk globals at: #MKNRenderTool) new render: { showObj isNil ifTrue: [ tl sceneSeconds: secs ] ifFalse: [ showObj sceneSeconds ] } w: 1920 h: 1080 fps: ((OSEnvironment current at: 'MKT_FPS' ifAbsent: [ '20' ]) asNumber) to: ((OSEnvironment current at: 'MKT_OUT' ifAbsent: [ out ])).
	Stdio stdout nextPutAll: 'DONE ', out; lf; flush ]
ifFalse: [
	"frame gate: draw the section at each fraction in MK_STILL_AT and write the canvas bytes, no encoder,
	so a change in the 2D path shows as a different digest and not as a build error (scripts/frame_gate.sh 2d)"
	| scene nc base |
	scene := showObj isNil ifTrue: [ tl sceneSeconds: secs ] ifFalse: [ showObj sceneSeconds ].
	nc := (Smalltalk globals at: #MKNCanvas) width: 1920 height: 1080.
	base := OSEnvironment current at: 'MKT_OUT' ifAbsent: [ out ].
	(stillAt substrings: ',') do: [:u | | ba f |
		ba := ByteArray new: 1920 * 1080 * 4.
		nc draw: [ :c | scene paint value: c value: nc value: u asNumber ].
		LibC uniqueInstance memCopy: nc surface getDataPtr to: ba size: ba size.
		f := base, '-', u, '.bgra'.
		f asFileReference binaryWriteStreamDo: [:s2 | s2 nextPutAll: ba ].
		Stdio stdout nextPutAll: 'STILL ', sel printString, ' ', u, ' ', f; lf; flush ] ]
] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString, ' ', e class name; lf; nextPutAll: (e signalerContext shortStack); flush ].
Smalltalk snapshot: false andQuit: true.
