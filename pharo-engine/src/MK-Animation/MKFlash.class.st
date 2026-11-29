"
Radial flash lines (Manim Flash).
"
Class {
	#name : 'MKFlash',
	#superclass : 'MKAnim',
	#instVars : [
		'unit',
		'n',
		'lineLen',
		'flashR',
		'tw'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'drawing hooks' }
MKFlash >> overlayOn: c at: t [
	"Manim Flash: 12 lines, length 0.2, start radius 0.1, each a ShowPassingFlash time_width 1, run_time 1, yellow (units scaled by 'unit' px)"
	| a p col up lo |
	t < start ifTrue: [ ^ self ].
	a := MKRate clip: (t - start) / dur.
	a >= 1 ifTrue: [ ^ self ].
	p := mob center. col := Color r: 1 g: 1 b: 0.
	up := a * (1 + tw). lo := (up - tw) max: 0. up := up min: 1.
	0 to: n - 1 do: [:i | | ang d e0 e1 |
		ang := i * 2 * Float pi / n. d := ang cos @ ang sin.
		e0 := (flashR + (lineLen * lo)) * unit. e1 := (flashR + (lineLen * up)) * unit.
		up > lo ifTrue: [ MKGfx seg: p + (d * e0) to: p + (d * e1) w: 4 col: col on: c ] ]
]

{ #category : 'initialization' }
MKFlash >> setMob: m [
	super setMob: m. rate := #linear:. dur := 1. unit := 135 * 3. n := 12. lineLen := 0.2. flashR := 0.1. tw := 1
]

{ #category : 'accessing' }
MKFlash >> size: u [
	unit := u
]
