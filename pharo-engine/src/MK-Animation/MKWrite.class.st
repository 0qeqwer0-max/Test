"
Writes text glyph by glyph (Manim Write).
"
Class {
	#name : 'MKWrite',
	#superclass : 'MKAnim',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKWrite >> apply: a at: t [
	self eachLeaf: [:l :k |
		(l isText and: [ l textString size = 1 ]) ifTrue: [ l st dop: l st dop * k ]
		ifFalse: [ l isText ifTrue: [ l st reveal: k ] ifFalse: [ l st draw: (MKRate smooth: (k * 2 min: 1)). l st fillK: (MKRate smooth: ((k * 2) - 1 max: 0)) ] ] ] alpha: a
]

{ #category : 'initialization' }
MKWrite >> setMob: m [
	| n |
	super setMob: m. intro := true. rate := #linear:.
	n := m leaves size.
	"Manim Write: run_time 1 (2 if length >= 15), lag_ratio min(4/length, 0.2)"
	dur := n < 15 ifTrue: [ 1 ] ifFalse: [ 2 ]. lag := (4 / (n max: 1)) min: 0.2
]
