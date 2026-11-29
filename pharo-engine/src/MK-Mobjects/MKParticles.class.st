"
Particle system mobject with presets: sparks, smoke, confetti, snow, rain, burst. Deterministic from a seed.
"
Class {
	#name : 'MKParticles',
	#superclass : 'MKMob',
	#instVars : [
		'preset',
		'n',
		'life',
		'rate',
		'sp',
		'spread',
		'dir',
		'grav',
		'size0',
		'grow',
		'cols',
		'w0',
		'seed',
		't0',
		'dur'
	],
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'instance creation' }
MKParticles class >> preset: sym [
	^ self new initPreset: sym
]

{ #category : 'accessing' }
MKParticles >> count: v [
	n := v
]

{ #category : 'drawing' }
MKParticles >> drawOn: c at: t ctx: x [
	| lt |
	(self visibleAt: t) ifFalse: [ ^ self ].
	lt := t - t0. lt < 0 ifTrue: [ ^ self ].
	1 to: n do: [:i | | off age ph ang spd pos0 xx yy a r col oneShot wx wy |
		oneShot := preset = #burst.
		off := (i / n) * life.
		age := oneShot ifTrue: [ lt ] ifFalse: [ (lt + off) \\ life ].
		ph := age / life.
		(oneShot and: [ lt > life ]) ifFalse: [
			(lt > dur and: [ (lt - dur) > age ]) ifFalse: [
			ang := dir + (spread * ((self rnd: i salt: 1) - 0.5)). spd := sp * (0.45 + (0.55 * (self rnd: i salt: 2))).
			pos0 := w0 * ((self rnd: i salt: 3) - 0.5).
			xx := pos0 + (ang cos * spd * age) + (preset = #snow ifTrue: [ 30 * ((age * 1.5) + i) sin ] ifFalse: [ 0 ]).
			yy := (ang sin * spd * age) + (0.5 * grav * age * age).
			(preset = #burst) ifTrue: [ | e | e := 1 - ((1 - ph) squared). xx := ang cos * sp * e * 0.6. yy := ang sin * sp * e * 0.6 ].
			wx := px + st dx + xx. wy := py + st dy + yy.
			a := (1 - ph) min: 1. preset = #smoke ifTrue: [ a := a * 0.28 * (ph * 6 min: 1) ].
			preset = #snow ifTrue: [ a := (ph * 6 min: 1) * (1 - ph) * 2 min: 1 ].
			r := size0 * (1 + (grow * ph)).
			col := (cols at: ((i - 1) \\ cols size) + 1) alpha: ((a * (x at: 6) * op) max: 0).
			((x at: 5) * 1) > 0 ifTrue: [ | sx sy |
				sx := (x at: 1) + ((x at: 5) * wx). sy := (x at: 2) + ((x at: 5) * wy).
				(preset = #rain)
					ifTrue: [ MKGfx seg: sx@sy to: (sx + (ang cos * 26 * (x at: 5)))@(sy + (ang sin * 26 * (x at: 5))) w: 2 col: col on: c ]
					ifFalse: [ preset = #confetti
						ifTrue: [ | rr | rr := r * (x at: 5). MKGfx seg: (sx - rr)@(sy - (rr * ((age * 9) + i) sin)) to: (sx + rr)@(sy + (rr * ((age * 9) + i) sin)) w: rr * 0.8 col: col on: c ]
						ifFalse: [ MKGfx disc: sx@sy r: r * (x at: 5) col: col on: c ] ] ] ] ] ]
]

{ #category : 'initialization' }
MKParticles >> initPreset: sym [
	super initMob. preset := sym. t0 := 0. dur := 1000. seed := 3. w0 := 0. dir := -1.5708. spread := 6.28. grow := 0. size0 := 6. cols := { Color white }. n := 60. life := 1.2. sp := 220. grav := 0.
	sym = #sparks ifTrue: [ n := 90. life := 1.0. sp := 420. grav := 900. spread := 1.6. size0 := 5. cols := { Color r: 1 g: 0.85 b: 0.3. Color r: 1 g: 0.5 b: 0.2 } ].
	sym = #smoke ifTrue: [ n := 36. life := 3.2. sp := 50. grav := -50. spread := 0.7. size0 := 40. grow := 2.2. cols := { Color r: 0.7 g: 0.72 b: 0.78 } ].
	sym = #confetti ifTrue: [ n := 120. life := 2.6. sp := 700. grav := 900. spread := 1.9. size0 := 11. cols := { Color r: 1 g: 0.4 b: 0.4. Color r: 0.4 g: 0.8 b: 1. Color r: 1 g: 0.85 b: 0.3. Color r: 0.5 g: 1 b: 0.6 } ].
	sym = #snow ifTrue: [ n := 70. life := 6. sp := 40. grav := 20. dir := 1.5708. spread := 0.6. size0 := 5. w0 := 520. cols := { Color white } ].
	sym = #rain ifTrue: [ n := 90. life := 0.45. sp := 900. grav := 0. dir := 1.75. spread := 0.05. size0 := 2. w0 := 520. cols := { Color r: 0.6 g: 0.75 b: 1 } ].
	sym = #burst ifTrue: [ n := 36. life := 0.9. sp := 520. grav := 0. spread := 6.28. size0 := 8. cols := { Color r: 1 g: 0.9 b: 0.3. Color white } ]
]

{ #category : 'operations' }
MKParticles >> rnd: i salt: k [
	| x |
	x := ((i * 12.9898) + (k * 78.233) + (seed * 37.719)) sin * 43758.5453.
	^ x - x floor
]

{ #category : 'operations' }
MKParticles >> spawnFrom: a duration: d [
	t0 := a. dur := d
]
