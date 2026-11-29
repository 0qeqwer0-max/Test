"
Scene transitions and title elements: wipe, iris, push slide (moves both scenes), cross fade, scene stitcher with Remotion-style overlap timing, title card, lower third, token fly.
"
Class {
	#name : 'MKTransitions',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKTransitions class >> crossFade: tl out: mobsA in: mobsB at: t dur: du [
	"Remotion fade presentation: outgoing scene opacity 1 to 0 while the incoming goes 0 to 1 over the same time. B must have no other opacity keys"
	mobsA do: [:m | | k | k := MKKeys on: m. k keys: { { 0. { 1 } }. { t. { 1 } }. { t + du. { 0 } } } kind: #opacity. tl play: k at: 0 ].
	mobsB do: [:m | | k | k := MKKeys on: m. k keys: { { 0. { 0 } }. { t. { 0 } }. { t + du. { 1 } } } kind: #opacity. tl play: k at: 0 ].
	^ t + du
]

{ #category : 'building' }
MKTransitions class >> iris: tl at: t dur: du color: c [
	"circle that grows from the centre to cover the frame (scale 40), then the panel disappears; cut at t + du/2"
	| m |
	m := MKMob circle: 50. m at: 960@540. m stroke: c. m fill: c. m width: 1. tl addFixed: m.
	MKWidgets show: m tl: tl from: t to: t + (du * 0.6).
	tl play: ((MKScaleTo on: m) factor: 40; dur: du * 0.5; rate: #smooth:; yourself) at: t. ^ t + (du * 0.5)
]

{ #category : 'building' }
MKTransitions class >> lowerThird: tl name: nm role: rl at: p start: t dur: du [
	"lower third: accent bar slides in from the left, name and role fit their text, everything leaves after du seconds. p = left-bottom corner"
	| w bar l1 l2 bx |
	l1 := MKDevVisuals label: nm size: 40 color: Color white at: 0@0. l2 := MKDevVisuals label: rl size: 28 color: (Color r: 0.95 g: 0.78 b: 0.3) at: 0@0.
	w := (l1 textWidth max: l2 textWidth) + 80.
	bx := MKDevVisuals box: w h: 110 at: (p x + (w / 2))@(p y - 55) stroke: (Color r: 0.35 g: 0.45 b: 0.7) fill: (Color r: 0.07 g: 0.1 b: 0.18). tl addFixed: bx.
	bar := MKMob rect: 10 h: 110. bar at: (p x + 5)@(p y - 55). bar stroke: (Color r: 0.95 g: 0.78 b: 0.3). bar fill: (Color r: 0.95 g: 0.78 b: 0.3). tl addFixed: bar.
	l1 fitAt: (p x + 40 + (l1 textWidth / 2))@(p y - 78). l2 fitAt: (p x + 40 + (l2 textWidth / 2))@(p y - 36). tl addFixed: l1. tl addFixed: l2.
	{ bx. bar. l1. l2 } do: [:m | MKDevVisuals fade: m tl: tl from: t to: t + du.
		tl play: ((MKShift on: m) by: -200@0; dur: 0.01; yourself) at: 0.001.
		tl play: ((MKShift on: m) by: 200@0; dur: 0.5; rate: #smooth:; yourself) at: t ].
	^ t + du
]

{ #category : 'building' }
MKTransitions class >> pushSlide: tl out: mobsA in: mobsB dir: v at: t dur: du [
	"Remotion slide presentation: the incoming scene starts one frame width away (v = unit direction of travel, e.g. -1@0 moves left), both scenes translate together by one frame width, smooth easing. mobsA and mobsB are the mobs of each scene"
	| d |
	d := v * 1920.
	mobsB do: [:m | tl play: ((MKShift on: m) by: d negated; dur: 0.01; yourself) at: 0.002 ].
	mobsA do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: t ].
	mobsB do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: t ].
	^ t + du
]

{ #category : 'building' }
MKTransitions class >> stitch: tl scenes: ss kinds: ks hold: hs dur: du start: t [
	"scene stitcher with Remotion TransitionSeries timing: each next scene starts when the previous hold ends minus the transition time, so the transition overlaps both. ss = array of mob arrays, ks = transition kinds between them (#push moves both scenes left, #fade cross-fades), hs = hold seconds of each scene. One opacity track per mob, so chained fades work. Returns the end time"
	| starts n |
	n := ss size. starts := OrderedCollection new. starts add: t.
	1 to: n - 1 do: [:i | starts add: (starts at: i) + (hs at: i) - du ].
	ss doWithIndex: [:sc :i | | fin fout tin tout |
		fin := i > 1 and: [ (ks at: i - 1) = #fade ]. fout := i < n and: [ (ks at: i) = #fade ].
		tin := starts at: i. tout := i < n ifTrue: [ starts at: i + 1 ] ifFalse: [ 0 ].
		(fin or: [ fout ]) ifTrue: [ | kk |
			kk := OrderedCollection new.
			fin ifTrue: [ kk add: { 0. { 0 } }. kk add: { tin. { 0 } }. kk add: { tin + du. { 1 } } ] ifFalse: [ kk add: { 0. { 1 } } ].
			fout ifTrue: [ kk add: { tout. { 1 } }. kk add: { tout + du. { 0 } } ].
			sc do: [:m | | k | k := MKKeys on: m. k keys: kk asArray kind: #opacity. tl play: k at: 0 ] ] ].
	1 to: n - 1 do: [:i | (ks at: i) = #push ifTrue: [ | d |
		d := -1920@0.
		(ss at: i + 1) do: [:m | tl play: ((MKShift on: m) by: d negated; dur: 0.01; yourself) at: 0.002 ].
		(ss at: i) do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: (starts at: i + 1) ].
		(ss at: i + 1) do: [:m | tl play: ((MKShift on: m) by: d; dur: du; rate: #smooth:; yourself) at: (starts at: i + 1) ] ] ].
	^ (starts at: n) + (hs at: n)
]

{ #category : 'building' }
MKTransitions class >> titleCard: tl title: ti sub: sb at: p start: t [
	"big title with a growing gold underline and a smaller subtitle"
	| l1 l2 ul |
	l1 := MKDevVisuals label: ti size: 90 color: Color white at: p. tl add: l1. MKDevVisuals fade: l1 tl: tl from: t to: nil.
	ul := MKMob line: (p x - (l1 textWidth / 2))@(p y + 80) to: (p x + (l1 textWidth / 2))@(p y + 80). ul stroke: (Color r: 0.95 g: 0.78 b: 0.3). ul width: 6. tl add: ul. tl play: ((MKCreate on: ul) dur: 0.8; yourself) at: t + 0.3.
	l2 := MKDevVisuals label: sb size: 40 color: (Color r: 0.65 g: 0.7 b: 0.82) at: p x@(p y + 140). tl add: l2. MKDevVisuals fade: l2 tl: tl from: t + 0.6 to: nil. ^ l1
]

{ #category : 'building' }
MKTransitions class >> tokenFly: tl text: s size: px from: p0 to: p1 color: c start: t dur: du [
	"copy of a code token that flies from its place in the code to a diagram box (code to diagram morph feel): label appears at p0, glides to p1 and changes to color c"
	| m |
	m := MKMob text: s size: px. m mono. m stroke: Color white. m fitAt: p0. tl add: m.
	MKDevVisuals fade: m tl: tl from: t - 0.1 to: nil.
	tl play: ((MKShift on: m) by: p1 - p0; dur: du; rate: #smooth:; yourself) at: t.
	tl play: ((MKRecolor on: m) to: c; dur: du; yourself) at: t. ^ m
]

{ #category : 'building' }
MKTransitions class >> wipe: tl dir: d at: t dur: du color: c [
	"Remotion wipe idea (clip polygon swept across the frame), done as a full-frame cover panel with a gold leading edge that crosses the screen in du seconds (smooth). The panel covers everything at t + du/2: cut your scene there. Screen fixed (camera does not matter). d = #left #right #up #down (direction of travel). Returns the cut time"
	| v w h s st ed |
	v := { #left -> (1@0). #right -> (-1@0). #up -> (0@1). #down -> (0@(-1)) } asDictionary at: d.
	w := 1920. h := 1080. s := (v x abs > 0) ifTrue: [ w ] ifFalse: [ h ].
	st := MKMob rect: w h: h. st at: 960@540 - (v * s). st stroke: c. st fill: c. st width: 1. tl addFixed: st.
	ed := MKMob rect: (v x abs > 0 ifTrue: [ 30 ] ifFalse: [ w ]) h: (v x abs > 0 ifTrue: [ h ] ifFalse: [ 30 ]). ed at: (960@540 - (v * s)) + (v * ((s / 2) + 15)). ed stroke: (Color r: 0.95 g: 0.78 b: 0.3). ed fill: (Color r: 0.95 g: 0.78 b: 0.3). ed width: 1. tl addFixed: ed.
	{ st. ed } do: [:m | MKWidgets show: m tl: tl from: t to: t + du + 0.05.
		tl play: ((MKShift on: m) by: v * (s * 2); dur: du; rate: #smooth:; yourself) at: t ].
	^ t + (du / 2)
]
