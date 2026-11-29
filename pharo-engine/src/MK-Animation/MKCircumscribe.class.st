"
Draws a passing outline around a mobject (Manim Circumscribe).
"
Class {
	#name : 'MKCircumscribe',
	#superclass : 'MKAnim',
	#instVars : [
		'pad',
		'tw'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'drawing hooks' }
MKCircumscribe >> overlayOn: c at: t [
	"Manim Circumscribe: SurroundingRectangle (buff SMALL_BUFF 0.1u), ShowPassingFlash time_width 0.3, run_time 1, yellow"
	| a b pts tot up lo col |
	t < start ifTrue: [ ^ self ].
	a := MKRate clip: (t - start) / dur.
	a >= 1 ifTrue: [ ^ self ].
	b := mob bounds expandBy: pad.
	pts := { b topLeft. b topRight. b bottomRight. b bottomLeft. b topLeft }.
	tot := 2 * (b width + b height).
	up := a * (1 + tw). lo := (up - tw) max: 0. up := up min: 1.
	col := Color r: 1 g: 1 b: 0.
	1 to: 4 do: [:i | | p q acc l0 l1 f0 f1 |
		p := pts at: i. q := pts at: i + 1.
		acc := (1 to: i - 1) inject: 0 into: [:sum :j | sum + ((pts at: j) distanceTo: (pts at: j + 1)) ].
		l0 := acc / tot. l1 := (acc + (p distanceTo: q)) / tot.
		f0 := ((lo - l0) / (l1 - l0)) max: 0. f1 := ((up - l0) / (l1 - l0)) min: 1.
		f1 > f0 ifTrue: [ MKGfx seg: p + ((q - p) * f0) to: p + ((q - p) * f1) w: 6 col: col on: c ] ]
]

{ #category : 'initialization' }
MKCircumscribe >> setMob: m [
	super setMob: m. rate := #linear:. dur := 1. pad := 13.5. tw := 0.3
]

{ #category : 'accessing' }
MKCircumscribe >> timeWidth: w [
	tw := w
]
