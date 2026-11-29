"
Computes per-item start delays (1D and grid) in the style of GSAP stagger from/amount/ease. No GSAP code was used.
"
Class {
	#name : 'MKStagger',
	#superclass : 'Object',
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'building' }
MKStagger class >> delays: n cols: cols from: spec amount: amt ease: rate [
	"grid version: Euclidean distance on the grid from the origin cell (centre or corner)"
	| rows ox oy ds mx |
	rows := (n / cols) ceiling.
	ox := spec = #center ifTrue: [ (cols - 1) / 2 ] ifFalse: [ 0 ]. oy := spec = #center ifTrue: [ (rows - 1) / 2 ] ifFalse: [ 0 ].
	ds := (0 to: n - 1) collect: [:j | | x y | x := (j \\ cols) - ox. y := (j // cols) - oy. ((x * x) + (y * y)) sqrt ].
	mx := (ds inject: 0 into: [:a :b | a max: b ]) max: 0.0001.
	^ ds collect: [:d | amt * (MKRate named: rate value: d / mx) ]
]

{ #category : 'building' }
MKStagger class >> delays: n from: spec amount: amt ease: rate [
	"GSAP stagger distribute() idea (read from gsap-core.js): distance of every item from an origin (start / center / edges / end / random), normalised, eased, times the total amount"
	| ds mx org r |
	r := Random seed: 7. ds := (1 to: n) collect: [:j | | x |
		x := j - 1.
		spec = #start ifTrue: [ x ] ifFalse: [ spec = #end ifTrue: [ n - 1 - x ] ifFalse: [ spec = #center ifTrue: [ (x - ((n - 1) / 2)) abs ] ifFalse: [ spec = #edges ifTrue: [ ((n - 1) / 2) - (x - ((n - 1) / 2)) abs ] ifFalse: [ r next * (n - 1) ] ] ] ] ].
	mx := (ds inject: 0 into: [:a :b | a max: b ]) max: 0.0001.
	^ ds collect: [:d | amt * (MKRate named: rate value: d / mx) ]
]
