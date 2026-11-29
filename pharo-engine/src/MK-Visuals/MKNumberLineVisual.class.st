"
number line (Manim NumberLine idea: ticks every st, longer ticks plus a label on multiples of mj, arrow tip at the right end). p = centre. Returns {x of lo. px per unit. lo}
Fluent builder for the numberLine visual (the former class-side method MKMathVisuals class>>numberLine:). Setters: lo, hi, at, len, step, major, start. start: defaults to 0.
"
Class {
	#name : 'MKNumberLineVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKNumberLineVisual class >> home [
	^ Smalltalk at: #MKMathVisuals
]

{ #category : 'parameters' }
MKNumberLineVisual >> lo: aValue [
	args at: #lo put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> hi: aValue [
	args at: #hi put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> len: aValue [
	args at: #len put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> step: aValue [
	args at: #step put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> major: aValue [
	args at: #major put: aValue
]

{ #category : 'parameters' }
MKNumberLineVisual >> start: aValue [
	args at: #start put: aValue
]

{ #category : 'operations' }
MKNumberLineVisual >> build [
	^ self numberLine: (self param: #tl) lo: (self param: #lo) hi: (self param: #hi) at: (self param: #at) len: (self param: #len) step: (self param: #step) major: (self param: #major) start: (self param: #start default: 0)
]

{ #category : 'private' }
MKNumberLineVisual >> numberLine: tl lo: lo hi: hi at: p len: len step: st major: mj start: t [
	"number line (Manim NumberLine idea: ticks every st, longer ticks plus a label on multiples of mj, arrow tip at the right end). p = centre. Returns {x of lo. px per unit. lo}"
	| x0 u ln v |
	u := len / (hi - lo). x0 := p x - (len / 2).
	ln := MKMob line: (x0 - 20)@p y to: (x0 + len + 24)@p y. ln stroke: Color white. ln width: 4. tl add: ln. (Smalltalk at: #MKDevVisuals) fade: ln tl: tl from: t to: nil.
	{ MKMob line: (x0 + len + 24)@p y to: (x0 + len + 4)@(p y - 10). MKMob line: (x0 + len + 24)@p y to: (x0 + len + 4)@(p y + 10) } do: [:h | h stroke: Color white. h width: 4. tl add: h. (Smalltalk at: #MKDevVisuals) fade: h tl: tl from: t to: nil ].
	v := lo.
	[ v <= (hi + 0.0001) ] whileTrue: [ | r big x tk hh |
		r := (v - lo) / mj. big := (r - r rounded) abs < 0.0001. hh := big ifTrue: [ 18 ] ifFalse: [ 9 ].
		x := x0 + ((v - lo) * u).
		tk := MKMob line: x@(p y - hh) to: x@(p y + hh). tk stroke: Color white. tk width: 3. tl add: tk. (Smalltalk at: #MKDevVisuals) fade: tk tl: tl from: t to: nil.
		big ifTrue: [ | l | l := (Smalltalk at: #MKDevVisuals) label: (self numberText: v) size: 30 color: Color white at: x@(p y + 52). tl add: l. (Smalltalk at: #MKDevVisuals) fade: l tl: tl from: t to: nil ].
		v := v + st ].
	^ { x0. u. lo }
]
