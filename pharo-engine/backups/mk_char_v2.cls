@class MKChar MKLottie bones rimColor rimWidth stride hipY0 groundY
@c MKChar
fromLottie: path
	^ self new loadLottie: path
@m MKChar
loadLottie: path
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
@m MKChar
shapesOf: l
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
@m MKChar
boneNamed: nm
	^ bones detect: [:b | (b at: 'nm') = nm ] ifNone: [ nil ]
@m MKChar
hasBone: nm
	^ (self boneNamed: nm) notNil
@m MKChar
stride
	^ stride
@m MKChar
hipY0
	^ hipY0
@m MKChar
groundY
	^ groundY
@m MKChar
rim: col width: w
	rimColor := col. rimWidth := w
@m MKChar
initBlank
	bones := OrderedCollection new. stride := 213. hipY0 := 730. groundY := 906
@m MKChar
stride: s hipY0: h groundY: g
	stride := s. hipY0 := h. groundY := g
@m MKChar
bone: nm parent: par at: xy shapes: shs
	| b |
	b := Dictionary new.
	b at: 'nm' put: nm. b at: 'parent' put: par. b at: 'p' put: xy. b at: 'r' put: 0. b at: 'o' put: 1.0. b at: 'shapes' put: shs.
	bones add: b
@c MKChar
rc: cx y: cy w: w h: h r: r fill: col
	| d |
	d := Dictionary new.
	d at: 'k' put: 'rc'. d at: 'cx' put: cx. d at: 'cy' put: cy. d at: 'w' put: w. d at: 'h' put: h. d at: 'r' put: r. d at: 'fill' put: col. d at: 'stroke' put: nil. d at: 'sw' put: 0.
	^ d
@c MKChar
el: cx y: cy w: w h: h fill: col
	| d |
	d := Dictionary new.
	d at: 'k' put: 'el'. d at: 'cx' put: cx. d at: 'cy' put: cy. d at: 'w' put: w. d at: 'h' put: h. d at: 'r' put: 0. d at: 'fill' put: col. d at: 'stroke' put: nil. d at: 'sw' put: 0.
	^ d
@m MKChar
worldOfBone: nm pose: pose base: g cache: cc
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
@m MKChar
drawShape: s m: m alpha: a inflate: inf rim: rim on: c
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
@m MKChar
fillShape: s w: w h: h r: r m: m on: c
	(s at: 'k') = 'rc'
		ifTrue: [ c drawShape: (self rectPath: (s at: 'cx') y: (s at: 'cy') w: w h: h r: r m: m on: c) ]
		ifFalse: [ c drawShape: (self ellPath: (s at: 'cx') y: (s at: 'cy') w: w h: h m: m on: c) ]
@m MKChar
drawOn: c base: g pose: pose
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
@c MKChar
robo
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
