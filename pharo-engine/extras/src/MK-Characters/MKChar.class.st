"
Character skeleton: bones with parents, shapes (rounded rects, ellipses), rim outline and glow. Built from Lottie data or procedurally (robo, narrator, skeptic, narratorF, doubterF, stubborn). Faceless by design: no mouth or face animation.
"
Class {
	#name : 'MKChar',
	#superclass : 'MKLottie',
	#instVars : [
		'bones',
		'rimColor',
		'rimWidth',
		'stride',
		'hipY0',
		'groundY'
	],
	#category : 'MK-Characters',
	#package : 'MK-Characters'
}

{ #category : 'building' }
MKChar class >> doubterF [
	"faceless modern young man: hoodie, jeans, sneakers, red headphones (not listening)"
	| ch skin skinD hood hoodD jeans jeansD shoe sole hair red |
	ch := self personF.
	skin := Color r: 0.78 g: 0.58 b: 0.43. skinD := Color r: 0.66 g: 0.47 b: 0.34.
	hood := Color r: 0.33 g: 0.42 b: 0.6. hoodD := Color r: 0.23 g: 0.3 b: 0.45.
	jeans := Color r: 0.2 g: 0.27 b: 0.46. jeansD := Color r: 0.14 g: 0.19 b: 0.33.
	shoe := Color r: 0.96 g: 0.96 b: 0.96. sole := Color r: 0.68 g: 0.68 b: 0.72.
	hair := Color r: 0.1 g: 0.08 b: 0.09. red := Color r: 0.88 g: 0.22 b: 0.27.
	ch bone: 'hip' parent: nil at: { 0. 780 } shapes: { }.
	ch bone: 'leg.far.thigh' parent: 'hip' at: { -17. 0 } shapes: { MKChar rc: 0 y: 28 w: 28 h: 60 r: 13 fill: jeansD }.
	ch bone: 'leg.far.shin' parent: 'leg.far.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 24 h: 56 r: 11 fill: jeansD }.
	ch bone: 'leg.far.foot' parent: 'leg.far.shin' at: { 0. 52 } shapes: { MKChar el: 0 y: 9 w: 38 h: 20 fill: sole. MKChar el: 0 y: 6 w: 36 h: 17 fill: shoe }.
	ch bone: 'leg.near.thigh' parent: 'hip' at: { 17. 0 } shapes: { MKChar rc: 0 y: 28 w: 30 h: 60 r: 14 fill: jeans }.
	ch bone: 'leg.near.shin' parent: 'leg.near.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 12 fill: jeans }.
	ch bone: 'leg.near.foot' parent: 'leg.near.shin' at: { 0. 52 } shapes: { MKChar el: 0 y: 9 w: 38 h: 20 fill: sole. MKChar el: 0 y: 6 w: 36 h: 17 fill: shoe }.
	ch bone: 'torso' parent: 'hip' at: { 0. 0 } shapes: {
		MKChar rc: 0 y: -40 w: 100 h: 150 r: 30 fill: hood.
		MKChar rc: 0 y: 12 w: 104 h: 14 r: 6 fill: hoodD.
		MKChar rc: 0 y: -4 w: 62 h: 30 r: 12 fill: hoodD.
		MKChar el: 0 y: -104 w: 74 h: 34 fill: hoodD.
		MKChar rc: -12 y: -60 w: 4 h: 38 r: 2 fill: (Color r: 0.9 g: 0.9 b: 0.92).
		MKChar rc: 12 y: -60 w: 4 h: 38 r: 2 fill: (Color r: 0.9 g: 0.9 b: 0.92) }.
	ch bone: 'head' parent: 'torso' at: { 0. -104 } shapes: {
		MKChar rc: 0 y: -6 w: 28 h: 26 r: 12 fill: skinD.
		MKChar rc: 0 y: -46 w: 68 h: 82 r: 33 fill: skin.
		MKChar rc: 0 y: -80 w: 72 h: 30 r: 15 fill: hair.
		MKChar rc: 0 y: -92 w: 82 h: 9 r: 4 fill: red.
		MKChar rc: -37 y: -50 w: 20 h: 36 r: 10 fill: red.
		MKChar rc: 37 y: -50 w: 20 h: 36 r: 10 fill: red.
		MKChar rc: -37 y: -50 w: 11 h: 22 r: 5 fill: (Color r: 0.55 g: 0.12 b: 0.16).
		MKChar rc: 37 y: -50 w: 11 h: 22 r: 5 fill: (Color r: 0.55 g: 0.12 b: 0.16) }.
	ch bone: 'eye' parent: 'head' at: { 0. -52 } shapes: { }.
	ch bone: 'arm.far.upper' parent: 'torso' at: { -48. -92 } shapes: { MKChar rc: 0 y: 26 w: 24 h: 56 r: 12 fill: hoodD }.
	ch bone: 'arm.far.fore' parent: 'arm.far.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 22 h: 48 r: 11 fill: hoodD. MKChar el: 0 y: 54 w: 25 h: 27 fill: skinD }.
	ch bone: 'arm.near.upper' parent: 'torso' at: { 48. -92 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 13 fill: hood }.
	ch bone: 'arm.near.fore' parent: 'arm.near.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 24 h: 48 r: 12 fill: hood. MKChar el: 0 y: 54 w: 27 h: 29 fill: skin }.
	^ ch
]

{ #category : 'building' }
MKChar class >> el: cx y: cy w: w h: h fill: col [
	| d |
	d := Dictionary new.
	d at: 'k' put: 'el'. d at: 'cx' put: cx. d at: 'cy' put: cy. d at: 'w' put: w. d at: 'h' put: h. d at: 'r' put: 0. d at: 'fill' put: col. d at: 'stroke' put: nil. d at: 'sw' put: 0.
	^ d
]

{ #category : 'instance creation' }
MKChar class >> fromLottie: path [
	^ self new loadLottie: path
]

{ #category : 'building' }
MKChar class >> narrator [
	"the narrator: a man in an off-white thobe, beard and white cap (the voice of the video, 'أنا المسلم')"
	| ch skin skinD cream creamD brown dark white |
	ch := self personBase: nil.
	skin := Color r: 0.86 g: 0.66 b: 0.5. skinD := Color r: 0.74 g: 0.54 b: 0.4.
	cream := Color r: 0.95 g: 0.93 b: 0.85. creamD := Color r: 0.8 g: 0.77 b: 0.68.
	brown := Color r: 0.42 g: 0.27 b: 0.15. dark := Color r: 0.16 g: 0.11 b: 0.08. white := Color r: 0.99 g: 0.99 b: 0.97.
	ch bone: 'arm.far.upper' parent: 'torso' at: { -8. -96 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: creamD }.
	ch bone: 'arm.far.fore' parent: 'arm.far.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 20 h: 48 r: 10 fill: creamD. MKChar el: 0 y: 52 w: 22 h: 24 fill: skinD }.
	ch bone: 'hip' parent: nil at: { 0. 780 } shapes: { }.
	ch bone: 'leg.far.thigh' parent: 'hip' at: { -8. 0 } shapes: { MKChar rc: 0 y: 28 w: 24 h: 60 r: 12 fill: creamD }.
	ch bone: 'leg.far.shin' parent: 'leg.far.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 20 h: 56 r: 10 fill: creamD }.
	ch bone: 'leg.far.foot' parent: 'leg.far.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 4 w: 46 h: 16 r: 8 fill: brown }.
	ch bone: 'leg.near.thigh' parent: 'hip' at: { 6. 0 } shapes: { MKChar rc: 0 y: 28 w: 26 h: 60 r: 13 fill: cream }.
	ch bone: 'leg.near.shin' parent: 'leg.near.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: cream }.
	ch bone: 'leg.near.foot' parent: 'leg.near.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 4 w: 48 h: 16 r: 8 fill: brown }.
	ch bone: 'torso' parent: 'hip' at: { 0. 0 } shapes: { MKChar rc: 0 y: -38 w: 88 h: 150 r: 28 fill: cream. MKChar rc: 22 y: -58 w: 5 h: 70 r: 2 fill: creamD. MKChar el: 20 y: -80 w: 8 h: 8 fill: creamD. MKChar el: 20 y: -60 w: 8 h: 8 fill: creamD }.
	ch bone: 'head' parent: 'torso' at: { 2. -104 } shapes: {
		MKChar rc: 0 y: -6 w: 28 h: 26 r: 12 fill: skinD.
		MKChar el: -22 y: -42 w: 14 h: 24 fill: skinD.
		MKChar rc: 0 y: -44 w: 70 h: 82 r: 34 fill: skin.
		MKChar rc: 4 y: -22 w: 64 h: 44 r: 22 fill: dark.
		MKChar rc: 26 y: -36 w: 20 h: 7 r: 3 fill: skin.
		MKChar el: 38 y: -46 w: 12 h: 15 fill: skinD.
		MKChar rc: 22 y: -64 w: 24 h: 5 r: 2 fill: dark.
		MKChar rc: 0 y: -82 w: 68 h: 24 r: 12 fill: white.
		MKChar rc: 0 y: -76 w: 68 h: 6 r: 2 fill: (Color r: 0.82 g: 0.8 b: 0.72) }.
	ch bone: 'eye' parent: 'head' at: { 22. -52 } shapes: { MKChar el: 0 y: 0 w: 15 h: 15 fill: white. MKChar el: 2 y: 0 w: 8 h: 9 fill: dark }.
	ch bone: 'arm.near.upper' parent: 'torso' at: { 4. -92 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 13 fill: cream }.
	ch bone: 'arm.near.fore' parent: 'arm.near.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 24 h: 48 r: 12 fill: cream. MKChar el: 0 y: 52 w: 26 h: 28 fill: skin }.
	^ ch
]

{ #category : 'building' }
MKChar class >> narratorF [
	"faceless front-facing narrator: white thobe, white cap, full beard, bare feet"
	| ch skin skinD cream creamD dark white beard |
	ch := self personF.
	skin := Color r: 0.86 g: 0.64 b: 0.46. skinD := Color r: 0.74 g: 0.53 b: 0.37.
	cream := Color r: 0.96 g: 0.95 b: 0.9. creamD := Color r: 0.82 g: 0.8 b: 0.73.
	dark := Color r: 0.16 g: 0.11 b: 0.08. white := Color r: 0.99 g: 0.99 b: 0.97. beard := Color r: 0.2 g: 0.14 b: 0.1.
	ch bone: 'hip' parent: nil at: { 0. 780 } shapes: { }.
	ch bone: 'leg.far.thigh' parent: 'hip' at: { -18. 0 } shapes: { MKChar rc: 0 y: 28 w: 24 h: 60 r: 12 fill: creamD }.
	ch bone: 'leg.far.shin' parent: 'leg.far.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 20 h: 56 r: 10 fill: creamD }.
	ch bone: 'leg.far.foot' parent: 'leg.far.shin' at: { 0. 52 } shapes: { MKChar el: 0 y: 9 w: 32 h: 17 fill: skinD }.
	ch bone: 'leg.near.thigh' parent: 'hip' at: { 18. 0 } shapes: { MKChar rc: 0 y: 28 w: 26 h: 60 r: 13 fill: cream }.
	ch bone: 'leg.near.shin' parent: 'leg.near.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: cream }.
	ch bone: 'leg.near.foot' parent: 'leg.near.shin' at: { 0. 52 } shapes: { MKChar el: 0 y: 9 w: 32 h: 17 fill: skin }.
	ch bone: 'torso' parent: 'hip' at: { 0. 0 } shapes: {
		MKChar rc: 0 y: 58 w: 112 h: 104 r: 16 fill: cream.
		MKChar rc: 0 y: -40 w: 98 h: 150 r: 32 fill: cream.
		MKChar rc: 0 y: -48 w: 5 h: 80 r: 2 fill: creamD.
		MKChar el: 8 y: -80 w: 7 h: 7 fill: creamD. MKChar el: 8 y: -58 w: 7 h: 7 fill: creamD. MKChar el: 8 y: -36 w: 7 h: 7 fill: creamD.
		MKChar rc: 0 y: 108 w: 112 h: 6 r: 3 fill: creamD }.
	ch bone: 'head' parent: 'torso' at: { 0. -104 } shapes: {
		MKChar rc: 0 y: -6 w: 28 h: 26 r: 12 fill: skinD.
		MKChar rc: 0 y: -46 w: 68 h: 80 r: 33 fill: skin.
		MKChar rc: 0 y: -20 w: 66 h: 46 r: 22 fill: beard.
		MKChar rc: 0 y: -34 w: 40 h: 10 r: 5 fill: beard.
		MKChar rc: 0 y: -82 w: 70 h: 26 r: 13 fill: white.
		MKChar rc: 0 y: -72 w: 70 h: 6 r: 3 fill: (Color r: 0.84 g: 0.82 b: 0.75) }.
	ch bone: 'eye' parent: 'head' at: { 0. -52 } shapes: { }.
	ch bone: 'arm.far.upper' parent: 'torso' at: { -48. -92 } shapes: { MKChar rc: 0 y: 26 w: 24 h: 56 r: 12 fill: creamD }.
	ch bone: 'arm.far.fore' parent: 'arm.far.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 22 h: 48 r: 11 fill: creamD. MKChar el: 0 y: 54 w: 25 h: 27 fill: skinD }.
	ch bone: 'arm.near.upper' parent: 'torso' at: { 48. -92 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 13 fill: cream }.
	ch bone: 'arm.near.fore' parent: 'arm.near.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 24 h: 48 r: 12 fill: cream. MKChar el: 0 y: 54 w: 27 h: 29 fill: skin }.
	^ ch
]

{ #category : 'instance creation' }
MKChar class >> personBase: skinCol [
	| ch |
	ch := self new. ch initBlank. ch stride: 125 hipY0: 780 groundY: 906.
	ch bone: 'shadow' parent: nil at: { 0. 906 } shapes: { MKChar el: 0 y: 0 w: 150 h: 18 fill: (Color r: 0 g: 0 b: 0 alpha: 0.35) }.
	^ ch
]

{ #category : 'instance creation' }
MKChar class >> personF [
	| ch |
	ch := self new. ch initBlank. ch stride: 125 hipY0: 780 groundY: 906.
	ch bone: 'shadow' parent: nil at: { 0. 906 } shapes: { MKChar el: 0 y: 0 w: 170 h: 18 fill: (Color r: 0 g: 0 b: 0 alpha: 0.35) }.
	^ ch
]

{ #category : 'building' }
MKChar class >> rc: cx y: cy w: w h: h r: r fill: col [
	| d |
	d := Dictionary new.
	d at: 'k' put: 'rc'. d at: 'cx' put: cx. d at: 'cy' put: cy. d at: 'w' put: w. d at: 'h' put: h. d at: 'r' put: r. d at: 'fill' put: col. d at: 'stroke' put: nil. d at: 'sw' put: 0.
	^ d
]

{ #category : 'instance creation' }
MKChar class >> robo [
	| ch body bodyD head orange grey cream |
	ch := self new. ch initBlank. ch stride: 125 hipY0: 780 groundY: 906.
	body := Color r: 0.2 g: 0.62 b: 0.68. bodyD := Color r: 0.11 g: 0.36 b: 0.42.
	head := Color r: 0.3 g: 0.78 b: 0.82. orange := Color r: 0.96 g: 0.58 b: 0.2. grey := Color r: 0.55 g: 0.6 b: 0.66.
	cream := Color r: 0.99 g: 0.95 b: 0.75.
	ch bone: 'shadow' parent: nil at: { 0. 906 } shapes: { MKChar el: 0 y: 0 w: 150 h: 18 fill: (Color r: 0 g: 0 b: 0 alpha: 0.35) }.
	ch bone: 'arm.far.upper' parent: 'torso' at: { -8. -96 } shapes: { MKChar rc: 0 y: 26 w: 24 h: 56 r: 12 fill: bodyD }.
	ch bone: 'arm.far.fore' parent: 'arm.far.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 24 w: 22 h: 50 r: 11 fill: bodyD. MKChar el: 0 y: 50 w: 26 h: 26 fill: (Color r: 0.7 g: 0.42 b: 0.15) }.
	ch bone: 'hip' parent: nil at: { 0. 780 } shapes: { }.
	ch bone: 'leg.far.thigh' parent: 'hip' at: { -8. 0 } shapes: { MKChar rc: 0 y: 28 w: 26 h: 60 r: 13 fill: bodyD }.
	ch bone: 'leg.far.shin' parent: 'leg.far.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: bodyD }.
	ch bone: 'leg.far.foot' parent: 'leg.far.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 0 w: 46 h: 20 r: 10 fill: (Color r: 0.7 g: 0.42 b: 0.15) }.
	ch bone: 'leg.near.thigh' parent: 'hip' at: { 6. 0 } shapes: { MKChar rc: 0 y: 28 w: 28 h: 60 r: 14 fill: body }.
	ch bone: 'leg.near.shin' parent: 'leg.near.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 24 h: 56 r: 12 fill: body }.
	ch bone: 'leg.near.foot' parent: 'leg.near.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 0 w: 48 h: 22 r: 11 fill: orange }.
	ch bone: 'torso' parent: 'hip' at: { 0. 0 } shapes: { MKChar rc: 0 y: -52 w: 104 h: 112 r: 26 fill: body. MKChar el: 14 y: -58 w: 28 h: 28 fill: orange. MKChar el: 14 y: -58 w: 12 h: 12 fill: cream }.
	ch bone: 'head' parent: 'torso' at: { 2. -104 } shapes: { MKChar rc: 0 y: -44 w: 124 h: 90 r: 32 fill: head }.
	ch bone: 'antenna' parent: 'head' at: { -14. -86 } shapes: { MKChar rc: 0 y: -14 w: 6 h: 30 r: 3 fill: grey. MKChar el: 0 y: -32 w: 16 h: 16 fill: orange }.
	ch bone: 'eye' parent: 'head' at: { 26. -48 } shapes: { MKChar el: 0 y: 0 w: 34 h: 38 fill: (Color r: 0.1 g: 0.14 b: 0.2). MKChar el: 4 y: -2 w: 14 h: 16 fill: cream }.
	ch bone: 'arm.near.upper' parent: 'torso' at: { 4. -92 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 13 fill: head }.
	ch bone: 'arm.near.fore' parent: 'arm.near.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 24 w: 24 h: 50 r: 12 fill: head. MKChar el: 0 y: 50 w: 30 h: 30 fill: orange }.
	^ ch
]

{ #category : 'building' }
MKChar class >> skeptic [
	"the sceptic: a young man in a hoodie with headphones (not listening, not caring)"
	| ch skin skinD hood hoodD jeans jeansD shoe sole hair red |
	ch := self personBase: nil.
	skin := Color r: 0.77 g: 0.57 b: 0.43. skinD := Color r: 0.65 g: 0.46 b: 0.34.
	hood := Color r: 0.36 g: 0.45 b: 0.62. hoodD := Color r: 0.25 g: 0.32 b: 0.46.
	jeans := Color r: 0.22 g: 0.3 b: 0.5. jeansD := Color r: 0.15 g: 0.21 b: 0.36.
	shoe := Color r: 0.96 g: 0.96 b: 0.96. sole := Color r: 0.7 g: 0.7 b: 0.72.
	hair := Color r: 0.1 g: 0.08 b: 0.09. red := Color r: 0.85 g: 0.22 b: 0.27.
	ch bone: 'arm.far.upper' parent: 'torso' at: { -8. -96 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: hoodD }.
	ch bone: 'arm.far.fore' parent: 'arm.far.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 20 h: 48 r: 10 fill: hoodD. MKChar el: 0 y: 52 w: 22 h: 24 fill: skinD }.
	ch bone: 'hip' parent: nil at: { 0. 780 } shapes: { }.
	ch bone: 'leg.far.thigh' parent: 'hip' at: { -8. 0 } shapes: { MKChar rc: 0 y: 28 w: 24 h: 60 r: 12 fill: jeansD }.
	ch bone: 'leg.far.shin' parent: 'leg.far.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 20 h: 56 r: 10 fill: jeansD }.
	ch bone: 'leg.far.foot' parent: 'leg.far.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 2 w: 48 h: 20 r: 10 fill: sole. MKChar rc: 12 y: -1 w: 48 h: 15 r: 8 fill: shoe }.
	ch bone: 'leg.near.thigh' parent: 'hip' at: { 6. 0 } shapes: { MKChar rc: 0 y: 28 w: 26 h: 60 r: 13 fill: jeans }.
	ch bone: 'leg.near.shin' parent: 'leg.near.thigh' at: { 0. 56 } shapes: { MKChar rc: 0 y: 26 w: 22 h: 56 r: 11 fill: jeans }.
	ch bone: 'leg.near.foot' parent: 'leg.near.shin' at: { 0. 52 } shapes: { MKChar rc: 12 y: 2 w: 50 h: 20 r: 10 fill: sole. MKChar rc: 12 y: -1 w: 50 h: 15 r: 8 fill: shoe }.
	ch bone: 'torso' parent: 'hip' at: { 0. 0 } shapes: { MKChar el: -8 y: -104 w: 56 h: 38 fill: hoodD. MKChar rc: 0 y: -52 w: 90 h: 112 r: 26 fill: hood. MKChar rc: 6 y: -16 w: 56 h: 28 r: 10 fill: hoodD. MKChar rc: 4 y: 4 w: 94 h: 14 r: 6 fill: hoodD }.
	ch bone: 'head' parent: 'torso' at: { 2. -104 } shapes: {
		MKChar rc: 0 y: -6 w: 28 h: 26 r: 12 fill: skinD.
		MKChar rc: 0 y: -46 w: 70 h: 84 r: 34 fill: skin.
		MKChar el: 38 y: -44 w: 12 h: 15 fill: skinD.
		MKChar rc: 0 y: -84 w: 74 h: 30 r: 15 fill: hair.
		MKChar rc: -22 y: -62 w: 28 h: 30 r: 12 fill: hair.
		MKChar rc: 22 y: -66 w: 24 h: 5 r: 2 fill: hair.
		MKChar rc: -4 y: -86 w: 78 h: 9 r: 4 fill: red.
		MKChar rc: -14 y: -48 w: 20 h: 32 r: 10 fill: red.
		MKChar rc: -14 y: -48 w: 11 h: 20 r: 5 fill: (Color r: 0.55 g: 0.12 b: 0.16) }.
	ch bone: 'eye' parent: 'head' at: { 22. -52 } shapes: { MKChar el: 0 y: 0 w: 15 h: 15 fill: Color white. MKChar el: 2 y: 0 w: 8 h: 9 fill: hair }.
	ch bone: 'arm.near.upper' parent: 'torso' at: { 4. -92 } shapes: { MKChar rc: 0 y: 26 w: 26 h: 56 r: 13 fill: hood }.
	ch bone: 'arm.near.fore' parent: 'arm.near.upper' at: { 0. 50 } shapes: { MKChar rc: 0 y: 22 w: 24 h: 48 r: 12 fill: hood. MKChar el: 0 y: 52 w: 26 h: 28 fill: skin }.
	^ ch
]

{ #category : 'building' }
MKChar class >> stubborn [
	"the 'mu'anid' character: the robot skeleton in warm, closed-off colours"
	| ch |
	ch := self robo.
	ch recolor: (Color r: 0.2 g: 0.62 b: 0.68) to: (Color r: 0.62 g: 0.3 b: 0.26).
	ch recolor: (Color r: 0.11 g: 0.36 b: 0.42) to: (Color r: 0.4 g: 0.17 b: 0.16).
	ch recolor: (Color r: 0.3 g: 0.78 b: 0.82) to: (Color r: 0.82 g: 0.5 b: 0.4).
	ch recolor: (Color r: 0.96 g: 0.58 b: 0.2) to: (Color r: 0.92 g: 0.78 b: 0.3).
	ch recolor: (Color r: 0.7 g: 0.42 b: 0.15) to: (Color r: 0.6 g: 0.5 b: 0.2).
	^ ch
]

{ #category : 'operations' }
MKChar >> bone: nm parent: par at: xy shapes: shs [
	| b |
	b := Dictionary new.
	b at: 'nm' put: nm. b at: 'parent' put: par. b at: 'p' put: xy. b at: 'r' put: 0. b at: 'o' put: 1.0. b at: 'shapes' put: shs.
	bones add: b
]

{ #category : 'accessing' }
MKChar >> boneNamed: nm [
	^ bones detect: [:b | (b at: 'nm') = nm ] ifNone: [ nil ]
]

{ #category : 'drawing' }
MKChar >> drawOn: c base: g pose: pose [
	| cc |
	cc := Dictionary new.
	rimColor notNil ifTrue: [
		bones do: [:b |
			(b at: 'nm') = 'shadow' ifFalse: [ | m |
				m := self worldOfBone: (b at: 'nm') pose: pose base: g cache: cc.
				(b at: 'shapes') do: [:s | self drawShape: s m: m alpha: 1.0 inflate: rimWidth * 2 rim: rimColor on: c ] ] ] ].
	bones do: [:b | | m |
		m := self worldOfBone: (b at: 'nm') pose: pose base: g cache: cc.
		(b at: 'shapes') do: [:s | self drawShape: s m: m alpha: (b at: 'o') inflate: 0 rim: nil on: c ] ]
]

{ #category : 'drawing' }
MKChar >> drawShape: s m: m alpha: a inflate: inf rim: rim on: c [
	| sw w h r |
	sw := s at: 'sw'. w := s at: 'w'. h := s at: 'h'. r := s at: 'r'.
	rim notNil ifTrue: [
		c setPaint: (rim alpha: a).
		self fillShape: s w: w + sw + inf h: h + sw + inf r: r + ((sw + inf) / 2) m: m on: c.
		^ self ].
	(sw > 0 and: [ (s at: 'stroke') notNil ]) ifTrue: [
		c setPaint: ((s at: 'stroke') alpha: a).
		self fillShape: s w: w + sw h: h + sw r: r + (sw / 2) m: m on: c ].
	(s at: 'fill') notNil ifTrue: [
		c setPaint: ((s at: 'fill') alpha: a).
		self fillShape: s w: w - sw h: h - sw r: r - (sw / 2) m: m on: c ]
]

{ #category : 'operations' }
MKChar >> fillShape: s w: w h: h r: r m: m on: c [
	(s at: 'k') = 'rc'
		ifTrue: [ c drawShape: (self rectPath: (s at: 'cx') y: (s at: 'cy') w: w h: h r: r m: m on: c) ]
		ifFalse: [ c drawShape: (self ellPath: (s at: 'cx') y: (s at: 'cy') w: w h: h m: m on: c) ]
]

{ #category : 'accessing' }
MKChar >> groundY [
	^ groundY
]

{ #category : 'accessing' }
MKChar >> hasBone: nm [
	^ (self boneNamed: nm) notNil
]

{ #category : 'accessing' }
MKChar >> hipY0 [
	^ hipY0
]

{ #category : 'initialization' }
MKChar >> initBlank [
	bones := OrderedCollection new. stride := 213. hipY0 := 730. groundY := 906
]

{ #category : 'operations' }
MKChar >> loadLottie: path [
	self load: path.
	bones := OrderedCollection new.
	layers reversed do: [:l | | b par |
		b := Dictionary new.
		b at: 'nm' put: (l at: 'nm').
		par := l at: 'parent' ifAbsent: [ nil ].
		b at: 'parent' put: (par isNil ifTrue: [ nil ] ifFalse: [ (byInd at: par) at: 'nm' ]).
		b at: 'p' put: (self posOf: (l at: 'ks') at: 0).
		b at: 'r' put: (self num: ((l at: 'ks') at: 'r') at: 0).
		b at: 'o' put: (self num: ((l at: 'ks') at: 'o') at: 0) / 100.0.
		b at: 'shapes' put: (self shapesOf: l).
		bones add: b ].
	(self boneNamed: 'shadow') at: 'p' put: { 0. 906 }.
	stride := 213. hipY0 := 730.15. groundY := 906
]

{ #category : 'operations' }
MKChar >> recolor: old to: new [
	bones do: [:b | (b at: 'shapes') do: [:s | ((s at: 'fill') notNil and: [ (s at: 'fill') = old ]) ifTrue: [ s at: 'fill' put: new ] ] ]
]

{ #category : 'operations' }
MKChar >> rim: col width: w [
	rimColor := col. rimWidth := w
]

{ #category : 'operations' }
MKChar >> shapesOf: l [
	| out |
	out := OrderedCollection new.
	(l at: 'shapes' ifAbsent: [ #() ]) do: [:grp |
		(grp at: 'ty') = 'gr' ifTrue: [ | items fill stroke |
			items := grp at: 'it'.
			fill := items detect: [:i | (i at: 'ty') = 'fl' ] ifNone: [ nil ].
			stroke := items detect: [:i | (i at: 'ty') = 'st' ] ifNone: [ nil ].
			(items select: [:i | #('rc' 'el') includes: (i at: 'ty') ]) do: [:g | | p s d |
				p := self interp: (g at: 'p') at: 0. s := self interp: (g at: 's') at: 0.
				d := Dictionary new.
				d at: 'k' put: (g at: 'ty'). d at: 'cx' put: p first. d at: 'cy' put: (p at: 2).
				d at: 'w' put: s first. d at: 'h' put: (s at: 2).
				d at: 'r' put: ((g at: 'r' ifAbsent: [ nil ]) isNil ifTrue: [ 0 ] ifFalse: [ self num: (g at: 'r') at: 0 ]).
				d at: 'fill' put: (fill isNil ifTrue: [ nil ] ifFalse: [ self colorOf: fill alpha: 1.0 at: 0 ]).
				d at: 'stroke' put: (stroke isNil ifTrue: [ nil ] ifFalse: [ self colorOf: stroke alpha: 1.0 at: 0 ]).
				d at: 'sw' put: (stroke isNil ifTrue: [ 0 ] ifFalse: [ self num: (stroke at: 'w') at: 0 ]).
				out add: d ] ] ].
	^ out
]

{ #category : 'accessing' }
MKChar >> stride [
	^ stride
]

{ #category : 'operations' }
MKChar >> stride: s hipY0: h groundY: g [
	stride := s. hipY0 := h. groundY := g
]

{ #category : 'operations' }
MKChar >> worldOfBone: nm pose: pose base: g cache: cc [
	| b px py r sx sy rad co si loc par m |
	cc at: nm ifPresent: [:mm | ^ mm ].
	b := self boneNamed: nm.
	px := pose at: 'x:', nm ifAbsent: [ (b at: 'p') first ].
	py := pose at: 'y:', nm ifAbsent: [ (b at: 'p') at: 2 ].
	r := pose at: nm ifAbsent: [ b at: 'r' ].
	sx := pose at: 'sx:', nm ifAbsent: [ 1 ].
	sy := pose at: 'sy:', nm ifAbsent: [ 1 ].
	rad := r degreesToRadians. co := rad cos. si := rad sin.
	loc := { co * sx. si * sx. si negated * sy. co * sy. px. py }.
	par := b at: 'parent'.
	m := par isNil
		ifTrue: [ self mul: g by: loc ]
		ifFalse: [ self mul: (self worldOfBone: par pose: pose base: g cache: cc) by: loc ].
	cc at: nm put: m.
	^ m
]
