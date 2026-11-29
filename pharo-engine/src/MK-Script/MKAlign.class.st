"
Aligns script words to recognised words and spreads times over scenes.
"
Class {
	#name : 'MKAlign',
	#superclass : 'Object',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'building' }
MKAlign class >> match: a with: b [
	| n m w sc tr res i j |
	n := a size. m := b size. w := m + 1.
	sc := Array new: (n + 1) * w withAll: 0. tr := ByteArray new: (n + 1) * w.
	1 to: n do: [:r | sc at: (r * w) + 1 put: 0 - r. tr at: (r * w) + 1 put: 2 ].
	1 to: m do: [:q | sc at: q + 1 put: 0 - q. tr at: q + 1 put: 3 ].
	1 to: n do: [:r | 1 to: m do: [:q | | d u l best t |
		d := (sc at: ((r - 1) * w) + q) + (self sim: (a at: r) with: (b at: q)).
		u := (sc at: ((r - 1) * w) + q + 1) - 1.
		l := (sc at: (r * w) + q) - 1.
		best := d. t := 1.
		u > best ifTrue: [ best := u. t := 2 ].
		l > best ifTrue: [ best := l. t := 3 ].
		sc at: (r * w) + q + 1 put: best. tr at: (r * w) + q + 1 put: t ] ].
	res := Array new: n withAll: 0.
	i := n. j := m.
	[ i > 0 or: [ j > 0 ] ] whileTrue: [ | t |
		t := tr at: (i * w) + j + 1.
		t = 1 ifTrue: [ (self sim: (a at: i) with: (b at: j)) > 0 ifTrue: [ res at: i put: j ]. i := i - 1. j := j - 1 ]
			ifFalse: [ t = 2 ifTrue: [ i := i - 1 ] ifFalse: [ j := j - 1 ] ] ].
	^ res
]

{ #category : 'building' }
MKAlign class >> sim: a with: b [
	a = b ifTrue: [ ^ 3 ].
	(a size >= 3 and: [ b size >= 3 ]) ifTrue: [
		(a first: 3) = (b first: 3) ifTrue: [ ^ 1 ].
		((a includesSubstring: b) or: [ b includesSubstring: a ]) ifTrue: [ ^ 1 ] ].
	^ -2
]

{ #category : 'building' }
MKAlign class >> times: a words: ww total: total [
	| res n times |
	res := self match: a with: ww norms.
	n := a size.
	times := Array new: n withAll: nil.
	1 to: n do: [:i | (res at: i) > 0 ifTrue: [ times at: i put: (ww starts at: (res at: i)) ] ].
	1 to: n do: [:i | (times at: i) isNil ifTrue: [ | p q tp tq |
		p := i - 1. [ p > 0 and: [ (times at: p) isNil ] ] whileTrue: [ p := p - 1 ].
		q := i + 1. [ q <= n and: [ (times at: q) isNil ] ] whileTrue: [ q := q + 1 ].
		tp := p = 0 ifTrue: [ 0.0 ] ifFalse: [ times at: p ].
		tq := q > n ifTrue: [ total ] ifFalse: [ times at: q ].
		times at: i put: tp + ((tq - tp) * (i - p) / (q - p)) ] ].
	^ times
]
