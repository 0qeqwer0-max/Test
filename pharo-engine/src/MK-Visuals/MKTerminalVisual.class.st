"
terminal window; lines starting with '$ ' are typed word by word at cps chars/s, the others (output) appear one by one. pos = top-left. Returns the end time.
Fluent builder for the terminal visual (the former class-side method MKDevVisuals class>>terminal:). Setters: lines, at, size, start, cps, gap. start: defaults to 0.
"
Class {
	#name : 'MKTerminalVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKTerminalVisual class >> home [
	^ MKDevVisuals
]

{ #category : 'parameters' }
MKTerminalVisual >> lines: aValue [
	args at: #lines put: aValue
]

{ #category : 'parameters' }
MKTerminalVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKTerminalVisual >> size: aValue [
	args at: #size put: aValue
]

{ #category : 'parameters' }
MKTerminalVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'parameters' }
MKTerminalVisual >> cps: aValue [
	args at: #cps put: aValue
]

{ #category : 'parameters' }
MKTerminalVisual >> gap: aValue [
	args at: #gap put: aValue
]

{ #category : 'operations' }
MKTerminalVisual >> build [
	^ self terminal: (self param: #tl) lines: (self param: #lines) at: (self param: #at) size: (self param: #size) start: (self param: #start default: 0) cps: (self param: #cps) gap: (self param: #gap)
]

{ #category : 'private' }
MKTerminalVisual >> terminal: tl lines: ls at: pos size: px start: t cps: cps gap: gp [
	"terminal window; lines starting with '$ ' are typed word by word at cps chars/s, the others (output) appear one by one. pos = top-left. Returns the end time."
	| cw w h bx now |
	cw := px * 0.602. w := ((ls inject: 0 into: [:a :l | a max: l size ]) * cw) + 90. h := (ls size * px * 1.5) + 100.
	bx := self box: w h: h at: (pos x + (w / 2))@(pos y + (h / 2)) stroke: (Color r: 0.3 g: 0.35 b: 0.5) fill: (Color r: 0.03 g: 0.04 b: 0.07). tl add: bx. self fade: bx tl: tl from: t to: nil.
	{ Color r: 1 g: 0.38 b: 0.35. Color r: 1 g: 0.78 b: 0.2. Color r: 0.3 g: 0.8 b: 0.5 } doWithIndex: [:cc :i | | d | d := MKMob dot: 8. d at: (pos x + 22 + (i * 24))@(pos y + 24). d fill: cc. d stroke: cc. tl add: d. self fade: d tl: tl from: t to: nil ].
	now := t + 0.4.
	ls doWithIndex: [:ln :i | | y |
		y := pos y + 62 + ((i - 1) * px * 1.5).
		(ln beginsWith: '$ ')
			ifTrue: [ | pm col |
				pm := self mono: '$' size: px color: (Color r: 0.4 g: 0.9 b: 0.55) at: (pos x + 30)@y. tl add: pm. self fade: pm tl: tl from: now to: nil.
				col := 2.
				(ln allButFirst: 2) substrings do: [:wd | | m |
					m := self mono: wd size: px color: Color white at: (pos x + 30 + (col * cw))@y. tl add: m. self fade: m tl: tl from: now to: nil.
					now := now + ((wd size + 1) / cps). col := col + wd size + 1 ].
				now := now + 0.3 ]
			ifFalse: [ | m c |
				c := (ln beginsWith: 'FAIL') ifTrue: [ Color r: 1 g: 0.4 b: 0.4 ] ifFalse: [ (ln beginsWith: 'PASS') ifTrue: [ Color r: 0.4 g: 0.9 b: 0.55 ] ifFalse: [ Color r: 0.72 g: 0.76 b: 0.85 ] ].
				m := self mono: ln size: px color: c at: (pos x + 30)@y. tl add: m. self fade: m tl: tl from: now to: nil. now := now + gp ] ].
	^ now
]
