"
Container and scheduler: add mobjects, play animations at times (play:at:, chain:at:, all:at:, sequence:gap:at:, laggedStart:lag:at:, delay:anim:at:, loop:of:at:), camera, fixed overlay layer and painting of one frame at time t.
"
Class {
	#name : 'MKTimeline',
	#superclass : 'Object',
	#instVars : [
		'mobs',
		'anims',
		'bg',
		'w',
		'h',
		'prepared',
		'cam',
		'hud',
		'trackers'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'instance creation' }
MKTimeline class >> new [
	^ super new initTl
]

{ #category : 'accessing' }
MKTimeline >> add: m [
	mobs add: m. ^ m
]

{ #category : 'accessing' }
MKTimeline >> mobs [
	"every mobject in the scene, in drawing order (the HUD is separate)"
	^ mobs
]

{ #category : 'accessing' }
MKTimeline >> addAll: arr [
	arr do: [:m | self add: m ]
]

{ #category : 'accessing' }
MKTimeline >> addFixed: m [
	"HUD mobject: not affected by the camera"
	hud add: m. ^ m
]

{ #category : 'operations' }
MKTimeline >> all: list at: t [
	"Motion Canvas all / Manim AnimationGroup: start together"
	list do: [:a | a start: t. anims add: a ].
	^ (list collect: [:a | a end ]) max
]

{ #category : 'accessing' }
MKTimeline >> bg: c [
	bg := c
]

{ #category : 'accessing' }
MKTimeline >> bgColor [
	^ bg
]

{ #category : 'accessing' }
MKTimeline >> bgColor: x [
	bg := x
]

{ #category : 'accessing' }
MKTimeline >> camera [
	^ cam
]

{ #category : 'operations' }
MKTimeline >> chain: list at: t [
	"Motion Canvas chain / Manim Succession: each starts when the previous ends"
	| now |
	now := t.
	list do: [:a | a start: now. anims add: a. now := a end ].
	^ now
]

{ #category : 'operations' }
MKTimeline >> codeDiff: oldG to: newLines size: px at: t dur: dd [
	"Motion Canvas Code edit/diff: matched lines glide to their new row, removed lines turn red and fade, added lines fade in green. Line match = LCS on line text."
	| oldLines n m dp match newG addG lineH |
	oldLines := (self codeLinesOf: oldG) asArray. n := oldLines size. m := newLines size. lineH := px * 1.5.
	dp := (0 to: n) collect: [:i | Array new: m + 1 withAll: 0 ].
	n to: 1 by: -1 do: [:i | m to: 1 by: -1 do: [:j | (dp at: i) at: j put: ((oldLines at: i) = (newLines at: j) ifTrue: [ ((dp at: i + 1) at: j + 1) + 1 ] ifFalse: [ (((dp at: i + 1) at: j) max: ((dp at: i) at: j + 1)) ]) ] ].
	match := Dictionary new. 
	[ | i j |
	i := 1. j := 1.
	[ i <= n and: [ j <= m ] ] whileTrue: [
		(oldLines at: i) = (newLines at: j) ifTrue: [ match at: i put: j. i := i + 1. j := j + 1 ]
		ifFalse: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ifTrue: [ i := i + 1 ] ifFalse: [ j := j + 1 ] ] ] ] value.
	oldG children do: [:tok | | j |
		j := match at: tok lineNo ifAbsent: [ nil ].
		j isNil
			ifTrue: [ self play: ((MKRecolor on: tok) to: (Color r: 1 g: 0.35 b: 0.35); dur: dd * 0.4; yourself) at: t. self play: ((MKFadeOut on: tok) dur: dd * 0.5; yourself) at: t + (dd * 0.4) ]
			ifFalse: [ j ~= tok lineNo ifTrue: [ self play: ((MKShift on: tok) by: 0@((j - tok lineNo) * lineH); dur: dd * 0.6; yourself) at: t + (dd * 0.3) ] ] ].
	newG := MKMob codeBlock: newLines size: px. addG := MKMob new. addG at: oldG pos. 
	newG children do: [:tok | (match values includes: tok lineNo) ifFalse: [ tok stroke: (MKGfx mix: tok strokeCol with: (Color r: 0.4 g: 1 b: 0.5) k: 0.0). addG add: tok ] ].
	self add: addG.
	self play: ((MKFadeIn on: addG) dur: dd * 0.5; yourself) at: t + (dd * 0.5).
	^ addG
]

{ #category : 'operations' }
MKTimeline >> codeDiffTokens: oldG to: newLines size: px at: t dur: dd [
	"Intra-line code diff: unchanged lines glide; changed lines are paired by token similarity; inside a pair common tokens glide to their new column, removed tokens turn red and fade, new tokens fade in green and settle to their syntax colour."
	| oldLines n m dp match newG addG lineH paired usedNew oldTok newTok |
	oldLines := (self codeLinesOf: oldG) asArray. n := oldLines size. m := newLines size. lineH := px * 1.5.
	dp := (0 to: n) collect: [:i | Array new: m + 1 withAll: 0 ].
	n to: 1 by: -1 do: [:i | m to: 1 by: -1 do: [:j | (dp at: i) at: j put: ((oldLines at: i) = (newLines at: j) ifTrue: [ ((dp at: i + 1) at: j + 1) + 1 ] ifFalse: [ (((dp at: i + 1) at: j) max: ((dp at: i) at: j + 1)) ]) ] ].
	match := Dictionary new.
	[ | i j |
	i := 1. j := 1.
	[ i <= n and: [ j <= m ] ] whileTrue: [
		(oldLines at: i) = (newLines at: j) ifTrue: [ match at: i put: j. i := i + 1. j := j + 1 ]
		ifFalse: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ifTrue: [ i := i + 1 ] ifFalse: [ j := j + 1 ] ] ] ] value.
	newG := MKMob codeBlock: newLines size: px. newG at: oldG pos. addG := MKMob new. addG at: oldG pos.
	paired := Dictionary new. usedNew := Set new.
	1 to: n do: [:i | (match includesKey: i) ifFalse: [
		1 to: m do: [:j | (paired includesKey: i) ifFalse: [ ((match values includes: j) or: [ usedNew includes: j ]) ifFalse: [ | a b sim |
			a := oldG children select: [:k | k lineNo = i ]. b := newG children select: [:k | k lineNo = j ].
			sim := self tokenLcs: (a collect: [:k | k textString ]) with: (b collect: [:k | k textString ]).
			(sim at: 1) * 2 >= ((a size + b size) * 0.5) ifTrue: [ paired at: i put: j. usedNew add: j ] ] ] ] ] ].
	oldG children do: [:tok | | j |
		j := match at: tok lineNo ifAbsent: [ nil ].
		j notNil
			ifTrue: [ j ~= tok lineNo ifTrue: [ self play: ((MKShift on: tok) by: 0@((j - tok lineNo) * lineH); dur: dd * 0.6; yourself) at: t + (dd * 0.3) ] ]
			ifFalse: [ (paired includesKey: tok lineNo) ifFalse: [ self play: ((MKRecolor on: tok) to: (Color r: 1 g: 0.35 b: 0.35); dur: dd * 0.4; yourself) at: t. self play: ((MKFadeOut on: tok) dur: dd * 0.5; yourself) at: t + (dd * 0.4) ] ] ].
	paired keysAndValuesDo: [:i :j | | sim a b |
		a := oldG children select: [:k | k lineNo = i ]. b := newG children select: [:k | k lineNo = j ].
		sim := self tokenLcs: (a collect: [:k | k textString ]) with: (b collect: [:k | k textString ]).
		a doWithIndex: [:tok :ia | | jb |
			jb := (sim at: 2) at: ia ifAbsent: [ nil ].
			jb isNil
				ifTrue: [ self play: ((MKRecolor on: tok) to: (Color r: 1 g: 0.35 b: 0.35); dur: dd * 0.35; yourself) at: t. self play: ((MKFadeOut on: tok) dur: dd * 0.4; yourself) at: t + (dd * 0.35) ]
				ifFalse: [ | nt | nt := b at: jb. self play: ((MKShift on: tok) by: (nt x - tok x)@(nt y - tok y); dur: dd * 0.6; yourself) at: t + (dd * 0.3) ] ].
		b doWithIndex: [:tok :ib | ((sim at: 3) includes: ib) ifFalse: [ | orig | orig := tok strokeCol. tok stroke: (Color r: 0.4 g: 1 b: 0.5). addG add: tok. self play: ((MKRecolor on: tok) to: orig; dur: dd * 0.6; yourself) at: t + (dd * 1.3) ] ] ].
	newG children do: [:tok | ((match values includes: tok lineNo) or: [ usedNew includes: tok lineNo ]) ifFalse: [ addG add: tok ] ].
	self add: addG.
	self play: ((MKFadeIn on: addG) dur: dd * 0.5; yourself) at: t + (dd * 0.5).
	^ addG
]

{ #category : 'operations' }
MKTimeline >> codeLinesOf: g [
	| d |
	d := Dictionary new.
	g children do: [:m | d at: m lineNo put: ((d at: m lineNo ifAbsent: [ '' ]), m textString) ].
	^ (d keys asSortedCollection) collect: [:k | d at: k ]
]

{ #category : 'operations' }
MKTimeline >> delay: d anim: a at: t [
	a start: t + d. anims add: a. ^ a end
]

{ #category : 'accessing' }
MKTimeline >> endTime [
	^ anims isEmpty ifTrue: [ 0 ] ifFalse: [ (anims collect: [:a | a end ]) max ]
]

{ #category : 'initialization' }
MKTimeline >> initTl [
	mobs := OrderedCollection new. anims := OrderedCollection new. bg := Color r: 0.04 g: 0.07 b: 0.14. w := 1920. h := 1080. prepared := false. cam := MKMob new. cam at: 960@540. hud := OrderedCollection new. trackers := OrderedCollection new
]

{ #category : 'operations' }
MKTimeline >> laggedStart: list lag: lag at: t [
	"Manim LaggedStart: lag is a fraction of each child's duration"
	list doWithIndex: [:a :i | a start: t + ((i - 1) * lag * a dur). anims add: a ].
	^ (list collect: [:a | a end ]) max
]

{ #category : 'operations' }
MKTimeline >> loop: n of: aBlock at: t [
	"Motion Canvas loop (0-based index): aBlock value: index returns a list of animations for one cycle"
	| now |
	now := t.
	0 to: n - 1 do: [:i | now := self chain: (aBlock value: i) at: now ].
	^ now
]

{ #category : 'operations' }
MKTimeline >> matchShapes: src to: dst dur: d at: t [
	"Manim TransformMatchingShapes: same-shape parts Transform, others FadeOut toward / FadeIn from the other group's centre"
	| sm dm anims off sc dc |
	sm := Dictionary new. dm := Dictionary new. anims := OrderedCollection new.
	src leaves do: [:l | sm at: l shapeKey put: l ]. dst leaves do: [:l | dm at: l shapeKey put: l ].
	off := dst pos - src pos. sc := src center. dc := dst center.
	(src leaves) do: [:l | | k |
		k := l shapeKey.
		(dm includesKey: k)
			ifTrue: [ anims add: (((MKTransform on: l) dur: d; into: (dm at: k); offset: off; replacing; yourself)) ]
			ifFalse: [ | f | f := MKFadeOut on: l. f dur: d. f shift: (dc - sc) + (dst pos - src pos) * 0 + (dc - l center). anims add: f ] ].
	dst leaves do: [:l | | k |
		k := l shapeKey.
		(sm includesKey: k) ifFalse: [ | f | f := MKFadeIn on: l. f dur: d. f shift: (l center - sc). anims add: f ] ].
	^ self all: anims at: t
]

{ #category : 'drawing' }
MKTimeline >> paintLayer: c at: t ctx: L [
	"stateless: reset every mobject, re-apply every animation for time t, run updaters, draw through the camera and the layer transform L (used by transitions)"
	| zoom fx fy cox coy ls |
	prepared ifFalse: [ self prepare ].
	mobs do: [:m | m resetTree ]. hud do: [:m | m resetTree ]. cam resetTree. trackers do: [:x | x reset ].
	(anims asSortedCollection: [:a :b | a start <= b start ]) do: [:a | a applyAt: t ].
	mobs do: [:m | m runUpdatersAt: t ]. hud do: [:m | m runUpdatersAt: t ].
	zoom := cam st ds. fx := 960 + cam st dx. fy := 540 + cam st dy.
	cox := 960 - (zoom * fx). coy := 540 - (zoom * fy). ls := L at: 5.
	mobs do: [:m | m drawOn: c at: t ctx: { (L at: 1) + (ls * cox). (L at: 2) + (ls * coy). 1. 0. ls * zoom. L at: 6. 0 } ].
	hud do: [:m | m drawOn: c at: t ctx: L ].
	anims do: [:a | a overlayOn: c at: t ]
]

{ #category : 'drawing' }
MKTimeline >> paintOn: c at: t [
	c setPaint: bg. c drawShape: (0@0 corner: w@h).
	self paintLayer: c at: t ctx: { 0. 0. 1. 0. 1. 1. 0 }
]

{ #category : 'operations' }
MKTimeline >> play: anim at: t [
	"schedule one animation (or a collection) starting at t; returns its end time"
	| list |
	list := anim isCollection ifTrue: [ anim ] ifFalse: [ { anim } ].
	list do: [:a | a start: t. anims add: a ].
	^ (list collect: [:a | a end ]) max
]

{ #category : 'operations' }
MKTimeline >> prepare [
	mobs do: [:m | m allMobs do: [:x | x introAt: nil. x removeAt: nil ] ].
	(anims asSortedCollection: [:a :b | a start <= b start ]) do: [:a |
		(a isIntro and: [ a mob introAt isNil ]) ifTrue: [ a mob allMobs do: [:x | x introAt isNil ifTrue: [ x introAt: a start ] ] ].
		a isRemove ifTrue: [ a mob allMobs do: [:x | x removeAt: a end ] ].
		(a isKindOf: MKTransform) ifTrue: [ a target ifNotNil: [:tg | tg allMobs do: [:x | x introAt: a end ] ]. a replace ifTrue: [ a mob allMobs do: [:x | x removeAt: a end ] ] ] ].
	prepared := true
]

{ #category : 'operations' }
MKTimeline >> rotateAlong: g [
	"apply tangent rotations (from textAlong:) as instant rotation anims"
	| angs |
	angs := g lineNo.
	g children doWithIndex: [:m :i | self play: ((MKRotate on: m) angle: (angs at: i); dur: 0.01; yourself) at: 0 ]
]

{ #category : 'accessing' }
MKTimeline >> sceneSeconds: secs [
	^ (Smalltalk globals at: #MKNScene) seconds: secs paint: [:c :nc :u | self paintOn: c at: u * secs ]
]

{ #category : 'operations' }
MKTimeline >> sequence: list gap: g at: t [
	"Motion Canvas sequence: start one after another with a fixed gap"
	list doWithIndex: [:a :i | a start: t + ((i - 1) * g). anims add: a ].
	^ (list collect: [:a | a end ]) max
]

{ #category : 'operations' }
MKTimeline >> tokenLcs: a with: b [
	"returns { lcs length. Dictionary oldIndex -> newIndex. Set of matched new indexes }"
	| na nb dp map used i j |
	na := a size. nb := b size.
	dp := (0 to: na) collect: [:k | Array new: nb + 1 withAll: 0 ].
	na to: 1 by: -1 do: [:x | nb to: 1 by: -1 do: [:y | (dp at: x) at: y put: ((a at: x) = (b at: y) ifTrue: [ ((dp at: x + 1) at: y + 1) + 1 ] ifFalse: [ (((dp at: x + 1) at: y) max: ((dp at: x) at: y + 1)) ]) ] ].
	map := Dictionary new. used := Set new. i := 1. j := 1.
	[ i <= na and: [ j <= nb ] ] whileTrue: [
		(a at: i) = (b at: j) ifTrue: [ map at: i put: j. used add: j. i := i + 1. j := j + 1 ]
		ifFalse: [ ((dp at: i + 1) at: j) >= ((dp at: i) at: j + 1) ifTrue: [ i := i + 1 ] ifFalse: [ j := j + 1 ] ] ].
	^ { (dp at: 1) at: 1. map. used }
]

{ #category : 'accessing' }
MKTimeline >> tracker: tr [
	trackers add: tr. ^ tr
]
