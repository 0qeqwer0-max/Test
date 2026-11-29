"
Scene sequencer with built-in transitions (slide, fade, zoom, wipe, iris).
"
Class {
	#name : 'MKShow',
	#superclass : 'Object',
	#instVars : [
		'scenes',
		'secs',
		'trans'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'instance creation' }
MKShow class >> new [
	^ super new initShow
]

{ #category : 'operations' }
MKShow >> add: tl secs: s transition: spec [
	"spec = nil or { kind. duration. arg } played over the start of this scene (Motion Canvas useTransition semantics: previous scene frozen on its last frame)"
	scenes add: tl. secs add: s. trans add: spec
]

{ #category : 'operations' }
MKShow >> ctxX: x y: y s: s op: o [
	"translate(x,y) then scale(s) about the frame centre"
	^ { 960 + x - (s * 960). 540 + y - (s * 540). 1. 0. s. o. 0 }
]

{ #category : 'accessing' }
MKShow >> easeCubic: v [
	^ v < 0.5 ifTrue: [ 4 * v * v * v ] ifFalse: [ 1 - (((-2 * v) + 2) raisedTo: 3) / 2 ]
]

{ #category : 'initialization' }
MKShow >> initShow [
	scenes := OrderedCollection new. secs := OrderedCollection new. trans := OrderedCollection new
]

{ #category : 'drawing' }
MKShow >> paintOn: c at: t [
	| i acc u tl spec d v kind arg prev |
	i := 1. acc := 0.
	[ i < scenes size and: [ t >= (acc + (secs at: i)) ] ] whileTrue: [ acc := acc + (secs at: i). i := i + 1 ].
	u := t - acc. tl := scenes at: i. spec := trans at: i.
	(spec isNil or: [ i = 1 or: [ u >= spec second ] ]) ifTrue: [ ^ tl paintOn: c at: u ].
	kind := spec first. d := spec second. arg := spec size > 2 ifTrue: [ spec at: 3 ] ifFalse: [ nil ].
	v := u / d. prev := scenes at: i - 1.
	c setPaint: tl bgColor. c drawShape: (0@0 corner: 1920@1080).
	self paintTransition: kind v: v prev: prev prevT: (secs at: i - 1) cur: tl curT: u arg: arg on: c
]

{ #category : 'drawing' }
MKShow >> paintTransition: kind v: v prev: prev prevT: pt cur: cur curT: ct arg: arg on: c [
	| e w h L P fw dir area sc |
	w := 1920. h := 1080. e := self easeCubic: v. P := { 0. 0. 1. 0. 1. 1. 0 }.
	kind = #slide ifTrue: [
		"Motion Canvas slideTransition: current from origin offset*2 to 0, previous from 0 to -offset*2"
		dir := arg ifNil: [ #top ]. fw := dir = #top ifTrue: [ 0@ (0 - h) ] ifFalse: [ dir = #bottom ifTrue: [ 0@h ] ifFalse: [ dir = #left ifTrue: [ (0 - w)@0 ] ifFalse: [ w@0 ] ] ].
		prev paintLayer: c at: pt ctx: (self ctxX: (fw x negated * e) y: (fw y negated * e) s: 1 op: 1).
		^ cur paintLayer: c at: ct ctx: (self ctxX: (fw x * (1 - e)) y: (fw y * (1 - e)) s: 1 op: 1) ].
	kind = #slideIn ifTrue: [
		"MoviePy SlideIn: the clip enters from a side over the previous frame"
		dir := arg ifNil: [ #left ]. fw := dir = #top ifTrue: [ 0@ (0 - h) ] ifFalse: [ dir = #bottom ifTrue: [ 0@h ] ifFalse: [ dir = #left ifTrue: [ (0 - w)@0 ] ifFalse: [ w@0 ] ] ].
		prev paintLayer: c at: pt ctx: P.
		^ cur paintLayer: c at: ct ctx: (self ctxX: (fw x * (1 - v)) y: (fw y * (1 - v)) s: 1 op: 1) ].
	kind = #fade ifTrue: [
		"Motion Canvas fadeTransition: current drawn with globalAlpha = progress over the previous frame"
		prev paintLayer: c at: pt ctx: P.
		^ cur paintLayer: c at: ct ctx: (self ctxX: 0 y: 0 s: 1 op: e) ].
	kind = #crossFade ifTrue: [
		"MoviePy CrossFadeIn: linear alpha ramp on the incoming clip"
		prev paintLayer: c at: pt ctx: P.
		^ cur paintLayer: c at: ct ctx: (self ctxX: 0 y: 0 s: 1 op: v) ].
	(kind = #zoomIn or: [ kind = #zoomOut ]) ifTrue: [ | tm pa ca ps cs an |
		"Motion Canvas zoomIn/zoomOutTransition (area = { cx. cy. w. h } relative to the frame centre)"
		area := arg ifNil: [ { 300. 150. 480. 270 } ].
		sc := w / (area at: 3).
		tm := kind = #zoomIn ifTrue: [ self easeCubic: v * v ] ifFalse: [ self easeCubic: v sqrt ].
		pa := self remap: 0.5 b: 0.9 to: v. ca := self remap: 0.1 b: 0.5 to: v.
		kind = #zoomIn
			ifTrue: [ prev paintLayer: c at: pt ctx: (self ctxX: ((area at: 1) negated * sc * tm) y: ((area at: 2) negated * sc * tm) s: 1 + ((sc - 1) * tm) op: 1 - pa).
				cur paintLayer: c at: ct ctx: (self ctxX: ((area at: 1) * (1 - tm)) y: ((area at: 2) * (1 - tm)) s: (1 / sc) + ((1 - (1 / sc)) * tm) op: ca) ]
			ifFalse: [ prev paintLayer: c at: pt ctx: (self ctxX: ((area at: 1) * tm) y: ((area at: 2) * tm) s: 1 + (((1 / sc) - 1) * tm) op: 1 - pa).
				cur paintLayer: c at: ct ctx: (self ctxX: ((area at: 1) negated * sc * (1 - tm)) y: ((area at: 2) negated * sc * (1 - tm)) s: 1 + ((sc - 1) * (1 - tm)) op: ca) ].
		^ self ].
	kind = #wipe ifTrue: [
		prev paintLayer: c at: pt ctx: P.
		c clipBy: (0@0 corner: (w * e)@h) during: [ cur paintLayer: c at: ct ctx: P ].
		^ self ].
	kind = #iris ifTrue: [ | r |
		prev paintLayer: c at: pt ctx: P.
		r := 1250 * e.
		c clipBy: ((960 - r)@(540 - r) corner: (960 + r)@(540 + r)) during: [ cur paintLayer: c at: ct ctx: P ].
		^ self ].
	^ cur paintLayer: c at: ct ctx: P
]

{ #category : 'operations' }
MKShow >> remap: a b: b to: v [
	^ (((v - a) / (b - a)) max: 0) min: 1
]

{ #category : 'accessing' }
MKShow >> sceneSeconds [
	^ (Smalltalk globals at: #MKNScene) seconds: self total paint: [:c :nc :u | self paintOn: c at: u * self total ]
]

{ #category : 'accessing' }
MKShow >> total [
	^ secs sum
]
