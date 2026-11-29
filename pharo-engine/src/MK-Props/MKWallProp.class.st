"
Brick wall prop (stubbornness), bricks bounce in.
"
Class {
	#name : 'MKWallProp',
	#superclass : 'MKProp',
	#category : 'MK-Props',
	#package : 'MK-Props'
}

{ #category : 'drawing' }
MKWallProp >> drawOn: c t: t [
	| lt a |
	(t < t0 or: [ t > t1 ]) ifTrue: [ ^ self ].
	lt := t - t0. a := (((t1 - t) / 0.6) min: 1) max: 0.
	0 to: 5 do: [:r | 0 to: 2 do: [:cl | | k tb u bx by col |
		k := (r * 3) + cl. tb := 0.06 * k. u := (((lt - tb) / 0.5) min: 1) max: 0.
		u > 0 ifTrue: [
			bx := ((cl - 1) * 62) + ((r \\ 2) * 33 - 16). by := ((r + 1) * -42) + (-140 * (1 - (MKRate outBounce: u))).
			col := ((Color r: 0.55 + (0.05 * ((k * 7) \\ 3)) g: 0.28 b: 0.22) alpha: a * u).
			self poly: { { bx - 29. by }. { bx + 29. by }. { bx + 29. by + 36 }. { bx - 29. by + 36 } } col: col on: c.
			self poly: { { bx - 29. by }. { bx + 29. by }. { bx + 29. by + 5 }. { bx - 29. by + 5 } } col: ((Color r: 0.75 g: 0.45 b: 0.35) alpha: a * u) on: c ] ] ]
]
