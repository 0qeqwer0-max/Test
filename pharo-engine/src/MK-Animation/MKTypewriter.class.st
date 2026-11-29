"
Types text with a caret.
"
Class {
	#name : 'MKTypewriter',
	#superclass : 'MKAnim',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKTypewriter >> apply: a at: t [
	self eachLeaf: [:l :k | l st dop: l st dop * (k > 0 ifTrue: [ 1 ] ifFalse: [ 0 ]) ] alpha: a
]

{ #category : 'drawing hooks' }
MKTypewriter >> overlayOn: c at: t [
	"blinking caret after the last typed glyph"
	| ls n cnt p b |
	t < start ifTrue: [ ^ self ].
	ls := mob leaves. n := ls size. cnt := ((MKRate clip: (t - start) / dur) * n) ceiling min: n.
	cnt < 1 ifTrue: [ ^ self ].
	b := (ls at: cnt) bounds. b := b translateBy: mob pos. p := b right@b center y.
	(((t * 2.2) floor) \\ 2) = 0 ifTrue: [ MKGfx seg: (p x + 6)@(p y - 40) to: (p x + 6)@(p y + 40) w: 5 col: Color white on: c ]
]

{ #category : 'initialization' }
MKTypewriter >> setMob: m [
	super setMob: m. intro := true. rate := #linear:. dur := 2. lag := 0.9 / (m leaves size max: 1)
]
