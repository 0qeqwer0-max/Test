"
Rate functions (Manim set, CSS, spring and ease families). Class side only: each selector maps progress 0..1 to eased progress. Use MKRate named: #smooth value: 0.3 to look one up by name.
"
Class {
	#name : 'MKRate',
	#superclass : 'Object',
	#category : 'MK-Core',
	#package : 'MK-Core'
}

{ #category : 'rate functions' }
MKRate class >> allNames [
	^ #( #linear: #smooth: #rushInto: #rushFrom: #slowInto: #doubleSmooth: #thereAndBack: #thereAndBackWithPause: #runningStart: #notQuiteThere: #wiggle: #exponentialDecay: #lingering: #inSine: #outSine: #outQuad: #outCubic: #inOutCubic: #outExpo: #outBack: #inBack: #outElastic: #outBounce: )
]

{ #category : 'rate functions' }
MKRate class >> bounceAnime: t [
	"anime Bounce easeOut: 1 - bounceIn(1 - t), bounceIn from the while loop pow2 formula"
	| u pow2 b |
	u := 1 - t. b := 4.
	[ pow2 := 2 raisedTo: (b := b - 1). u < ((pow2 - 1) / 11) ] whileTrue.
	^ 1 - ((1 / (4 raisedTo: 3 - b)) - (7.5625 * ((((pow2 * 3) - 2) / 22 - u) squared)))
]

{ #category : 'rate functions' }
MKRate class >> clip: x [
	^ (x max: 0) min: 1
]

{ #category : 'rate functions' }
MKRate class >> cssEase: t [
	^ self cubicX1: 0.25 y1: 0.1 x2: 0.25 y2: 1 t: t
]

{ #category : 'rate functions' }
MKRate class >> cssEaseInOut: t [
	^ self cubicX1: 0.42 y1: 0 x2: 0.58 y2: 1 t: t
]

{ #category : 'rate functions' }
MKRate class >> cubicX1: x1 y1: y1 x2: x2 y2: y2 t: x [
	"bezier-easing (used by anime cubicBezier): solve x(t) = x by bisection, return y(t)"
	| lo hi mid cx cy |
	(x <= 0 or: [ x >= 1 ]) ifTrue: [ ^ x max: 0 min: 1 ].
	lo := 0.0. hi := 1.0.
	30 timesRepeat: [ mid := (lo + hi) / 2. cx := ((((1 - (3 * x2) + (3 * x1)) * mid) + ((3 * x2) - (6 * x1))) * mid + (3 * x1)) * mid. cx < x ifTrue: [ lo := mid ] ifFalse: [ hi := mid ] ].
	mid := (lo + hi) / 2.
	^ ((((1 - (3 * y2) + (3 * y1)) * mid) + ((3 * y2) - (6 * y1))) * mid + (3 * y1)) * mid
]

{ #category : 'rate functions' }
MKRate class >> doubleSmooth: t [
	^ t < 0.5 ifTrue: [ 0.5 * (self smooth: 2 * t) ] ifFalse: [ 0.5 * (1 + (self smooth: (2 * t) - 1)) ]
]

{ #category : 'rate functions' }
MKRate class >> easeInBack: t [
	| c1 c3 |
	c1 := 1.70158. c3 := c1 + 1.
	^ (c3 * t * t * t) - (c1 * t * t)
]

{ #category : 'rate functions' }
MKRate class >> easeInBounce: t [
	^ 1 - (self easeOutBounce: 1 - t)
]

{ #category : 'rate functions' }
MKRate class >> easeInCirc: t [
	^ 1 - (1 - (t * t)) sqrt
]

{ #category : 'rate functions' }
MKRate class >> easeInCubic: t [
	^ t * t * t
]

{ #category : 'rate functions' }
MKRate class >> easeInElastic: t [
	| c4 |
	c4 := 2 * Float pi / 3.
	^ (t = 0 or: [ t = 1 ]) ifTrue: [ t ] ifFalse: [ ((2 raisedTo: (10 * t) - 10) * ((t * 10 - 10.75) * c4) sin) negated ]
]

{ #category : 'rate functions' }
MKRate class >> easeInExpo: t [
	^ t = 0 ifTrue: [ 0 ] ifFalse: [ 2 raisedTo: (10 * t) - 10 ]
]

{ #category : 'rate functions' }
MKRate class >> easeInOutCubic: t [
	^ t < 0.5 ifTrue: [ 4 * t * t * t ] ifFalse: [ 1 - ((((-2 * t) + 2)) raisedTo: 3) / 2 ]
]

{ #category : 'rate functions' }
MKRate class >> easeInOutQuad: t [
	^ t < 0.5 ifTrue: [ 2 * t * t ] ifFalse: [ 1 - (((-2 * t) + 2) squared / 2) ]
]

{ #category : 'rate functions' }
MKRate class >> easeInOutSine: t [
	^ (1 - (t * Float pi) cos) / 2
]

{ #category : 'rate functions' }
MKRate class >> easeInQuad: t [
	^ t * t
]

{ #category : 'rate functions' }
MKRate class >> easeInQuart: t [
	^ t raisedTo: 4
]

{ #category : 'rate functions' }
MKRate class >> easeInQuint: t [
	^ t raisedTo: 5
]

{ #category : 'rate functions' }
MKRate class >> easeInSine: t [
	^ 1 - ((t * Float pi / 2) cos)
]

{ #category : 'rate functions' }
MKRate class >> easeOutBack: t [
	| c1 c3 |
	c1 := 1.70158. c3 := c1 + 1.
	^ 1 + (c3 * ((t - 1) raisedTo: 3)) + (c1 * ((t - 1) raisedTo: 2))
]

{ #category : 'rate functions' }
MKRate class >> easeOutBounce: t [
	| n1 d1 |
	n1 := 7.5625. d1 := 2.75.
	t < (1 / d1) ifTrue: [ ^ n1 * t * t ].
	t < (2 / d1) ifTrue: [ | u | u := t - (1.5 / d1). ^ (n1 * u * u) + 0.75 ].
	t < (2.5 / d1) ifTrue: [ | u | u := t - (2.25 / d1). ^ (n1 * u * u) + 0.9375 ].
	d1 := t - (2.625 / d1). ^ (n1 * d1 * d1) + 0.984375
]

{ #category : 'rate functions' }
MKRate class >> easeOutCirc: t [
	^ (1 - ((t - 1) * (t - 1))) sqrt
]

{ #category : 'rate functions' }
MKRate class >> easeOutCubic: t [
	^ 1 - ((1 - t) raisedTo: 3)
]

{ #category : 'rate functions' }
MKRate class >> easeOutElastic: t [
	| c4 |
	c4 := 2 * Float pi / 3.
	^ (t = 0 or: [ t = 1 ]) ifTrue: [ t ] ifFalse: [ ((2 raisedTo: -10 * t) * ((t * 10 - 0.75) * c4) sin) + 1 ]
]

{ #category : 'rate functions' }
MKRate class >> easeOutExpo: t [
	^ t = 1 ifTrue: [ 1 ] ifFalse: [ 1 - (2 raisedTo: -10 * t) ]
]

{ #category : 'rate functions' }
MKRate class >> easeOutQuad: t [
	^ 1 - ((1 - t) * (1 - t))
]

{ #category : 'rate functions' }
MKRate class >> easeOutQuart: t [
	^ 1 - ((1 - t) raisedTo: 4)
]

{ #category : 'rate functions' }
MKRate class >> easeOutQuint: t [
	^ 1 - ((1 - t) raisedTo: 5)
]

{ #category : 'rate functions' }
MKRate class >> easeOutSine: t [
	^ (t * Float pi / 2) sin
]

{ #category : 'rate functions' }
MKRate class >> elasticAnime: t [
	"anime Elastic easeOut(amplitude 1, period .5): 1 - easeIn(1 - t)"
	| u |
	(t <= 0 or: [ t >= 1 ]) ifTrue: [ ^ t max: 0 min: 1 ].
	u := 1 - t.
	^ 1 + (1 * (2 raisedTo: 10 * (u - 1)) * ((((u - 1) - (0.5 / (2 * Float pi) * 1 arcSin)) * (2 * Float pi)) / 0.5) sin)
]

{ #category : 'rate functions' }
MKRate class >> exponentialDecay: t [
	^ 1 - (t / 0.1) negated exp
]

{ #category : 'rate functions' }
MKRate class >> linear: t [
	^ t
]

{ #category : 'rate functions' }
MKRate class >> lingering: t [
	^ t / 0.8 min: 1
]

{ #category : 'rate functions' }
MKRate class >> named: sym value: t [
	"sym is a selector symbol like #smooth: or an MKRateFunction"
	^ (MKRateFunction from: sym) value: t
]

{ #category : 'rate functions' }
MKRate class >> notQuiteThere: t [
	^ 0.7 * (self smooth: t)
]

{ #category : 'rate functions' }
MKRate class >> runningStart: t [
	"degree-6 bezier through [0,0,pull,pull,1,1,1], pull = -0.5"
	| pts |
	pts := OrderedCollection withAll: #( 0 0 -0.5 -0.5 1 1 1 ).
	[ pts size > 1 ] whileTrue: [ | nx | nx := OrderedCollection new. 1 to: pts size - 1 do: [:i | nx add: (((1 - t) * (pts at: i)) + (t * (pts at: i + 1))) ]. pts := nx ].
	^ pts first
]

{ #category : 'rate functions' }
MKRate class >> rushFrom: t [
	^ (2 * (self smooth: (t / 2) + 0.5)) - 1
]

{ #category : 'rate functions' }
MKRate class >> rushInto: t [
	^ 2 * (self smooth: t / 2)
]

{ #category : 'rate functions' }
MKRate class >> sigmoid: x [
	^ 1 / (1 + x negated exp)
]

{ #category : 'rate functions' }
MKRate class >> slowInto: t [
	^ (1 - ((1 - t) * (1 - t))) sqrt
]

{ #category : 'rate functions' }
MKRate class >> smooth: t [
	| e |
	e := self sigmoid: -5.
	^ self clip: ((self sigmoid: 10 * (t - 0.5)) - e) / (1 - (2 * e))
]

{ #category : 'rate functions' }
MKRate class >> smoothererstep: t [
	^ (35 * (t raisedTo: 4)) - (84 * (t raisedTo: 5)) + (70 * (t raisedTo: 6)) - (20 * (t raisedTo: 7))
]

{ #category : 'rate functions' }
MKRate class >> smootherstep: t [
	^ (6 * (t raisedTo: 5)) - (15 * (t raisedTo: 4)) + (10 * (t raisedTo: 3))
]

{ #category : 'rate functions' }
MKRate class >> smoothstep: t [
	^ (3 * t * t) - (2 * t * t * t)
]

{ #category : 'rate functions' }
MKRate class >> springAnime: t [
	^ self springT: t mass: 1 stiff: 100 damp: 10
]

{ #category : 'rate functions' }
MKRate class >> springBouncy: t [
	^ self springT: t mass: 1 stiff: 170 damp: 6
]

{ #category : 'rate functions' }
MKRate class >> springMC: t [
	"Motion Canvas spring(): Hooke F = -k x - c v, v += F/m dt, x += v dt, simulated at 120 steps/s from 0 to 1, defaults mass .05 stiffness 10 damping .5; normalised so it settles (tolerance .001) at t = 1"
	| pos vel settle n |
	t <= 0 ifTrue: [ ^ 0 ]. t >= 1 ifTrue: [ ^ 1 ].
	pos := 0.0. vel := 0.0. settle := 0.
	1 to: 1200 do: [:i | vel := vel + (((-10 * (pos - 1)) - (0.5 * vel)) / 0.05 / 120). pos := pos + (vel / 120). (pos - 1) abs > 0.001 ifTrue: [ settle := i ] ].
	settle := settle max: 12.
	n := (t * settle) rounded.
	pos := 0.0. vel := 0.0.
	1 to: n do: [:i | vel := vel + (((-10 * (pos - 1)) - (0.5 * vel)) / 0.05 / 120). pos := pos + (vel / 120) ].
	^ pos
]

{ #category : 'rate functions' }
MKRate class >> springSoft: t [
	^ self springT: t mass: 1 stiff: 40 damp: 12
]

{ #category : 'rate functions' }
MKRate class >> springStiff: t [
	^ self springT: t mass: 1 stiff: 100 damp: 18
]

{ #category : 'rate functions' }
MKRate class >> springT: t mass: m stiff: k damp: c [
	"anime.js spring solver (read from anime v3.2.2 src): w0 = sqrt(k/m), zeta = c/(2 sqrt(k m)); underdamped: e^(-s zeta w0)(cos(wd s) + b sin(wd s)). Time axis stretched so the spring settles at t = 1."
	| w0 zeta wd b s settle step x |
	t <= 0 ifTrue: [ ^ 0 ]. t >= 1 ifTrue: [ ^ 1 ].
	w0 := (k / m) sqrt. zeta := c / (2 * (k * m) sqrt). wd := zeta < 1 ifTrue: [ w0 * (1 - (zeta * zeta)) sqrt ] ifFalse: [ 0 ].
	b := zeta < 1 ifTrue: [ (zeta * w0) / wd ] ifFalse: [ w0 ].
	settle := 0.
	1 to: 600 do: [:i | s := i / 60.0. x := zeta < 1 ifTrue: [ (s * zeta * w0) negated exp * ((wd * s) cos + (b * (wd * s) sin)) ] ifFalse: [ (1 + (b * s)) * (s * w0) negated exp ]. x abs > 0.001 ifTrue: [ settle := s ] ].
	settle := settle max: 0.2.
	s := t * settle.
	x := zeta < 1 ifTrue: [ (s * zeta * w0) negated exp * ((wd * s) cos + (b * (wd * s) sin)) ] ifFalse: [ (1 + (b * s)) * (s * w0) negated exp ].
	^ 1 - x
]

{ #category : 'rate functions' }
MKRate class >> squish: aSymbol a: a b: b t: t [
	"Manim squish_rate_func"
	a = b ifTrue: [ ^ a ].
	^ self named: aSymbol value: (t < a ifTrue: [ 0 ] ifFalse: [ t > b ifTrue: [ 1 ] ifFalse: [ (t - a) / (b - a) ] ])
]

{ #category : 'rate functions' }
MKRate class >> steps8: t [
	"anime steps(n): ceil(clamp(t) * n) / n"
	^ (((t max: 0.000001) min: 1) * 8) ceiling / 8
]

{ #category : 'rate functions' }
MKRate class >> thereAndBack: t [
	^ self smooth: (t < 0.5 ifTrue: [ 2 * t ] ifFalse: [ 2 * (1 - t) ])
]

{ #category : 'rate functions' }
MKRate class >> thereAndBackWithPause: t [
	| p a |
	p := 1 / 3. a := 2 / (1 - p).
	^ t < (0.5 - (p / 2)) ifTrue: [ self smooth: a * t ] ifFalse: [ t < (0.5 + (p / 2)) ifTrue: [ 1 ] ifFalse: [ self smooth: a * (1 - t) ] ]
]

{ #category : 'rate functions' }
MKRate class >> wave: tt ripples: n [
	"Manim ApplyWave wave(t) with wave_func smooth"
	| t phases phase |
	t := 1 - tt.
	(t >= 1 or: [ t <= 0 ]) ifTrue: [ ^ 0 ].
	phases := n * 2. phase := (t * phases) truncated.
	phase = 0 ifTrue: [ ^ self smooth: t * phases ].
	phase = (phases - 1) ifTrue: [ | r | r := t - (phase / phases). ^ (1 - (self smooth: r * phases)) * ((2 * (n \\ 2)) - 1) ].
	phase := ((phase - 1) / 2) truncated.
	t := t - (((2 * phase) + 1) / phases).
	^ (1 - (2 * (self smooth: t * n))) * (1 - (2 * (phase \\ 2)))
]

{ #category : 'rate functions' }
MKRate class >> wiggle: t [
	^ (self thereAndBack: t) * (2 * Float pi * t) sin
]

{ #category : 'noise' }
MKRate class >> hash: i [
	"cheap deterministic 0..1 noise for per-particle variation"
	^ ((i * 12.9898) sin * 43758.5453) fractionPart abs
]

{ #category : 'rate functions' }
MKRate class >> inBack: v [
	| s |
	s := 1.70158.
	^ ((s + 1) * v * v * v) - (s * v * v)
]

{ #category : 'rate functions' }
MKRate class >> inOutCubic: v [
	^ v < 0.5 ifTrue: [ 4 * v * v * v ] ifFalse: [ 1 - ((-2 * v + 2) raisedTo: 3) / 2 ]
]

{ #category : 'rate functions' }
MKRate class >> inSine: v [
	^ 1 - ((v * Float pi / 2) cos)
]

{ #category : 'rate functions' }
MKRate class >> outBack: v [
	| s w |
	s := 1.70158. w := v - 1.
	^ 1 + ((s + 1) * (w raisedTo: 3)) + (s * w * w)
]

{ #category : 'rate functions' }
MKRate class >> outBounce: v [
	| n d x |
	n := 7.5625. d := 2.75. x := v min: 1.
	x < (1 / d) ifTrue: [ ^ n * x * x ].
	x < (2 / d) ifTrue: [ x := x - (1.5 / d). ^ (n * x * x) + 0.75 ].
	x < (2.5 / d) ifTrue: [ x := x - (2.25 / d). ^ (n * x * x) + 0.9375 ].
	x := x - (2.625 / d). ^ (n * x * x) + 0.984375
]

{ #category : 'rate functions' }
MKRate class >> outCubic: v [
	^ 1 - ((1 - v) raisedTo: 3)
]

{ #category : 'rate functions' }
MKRate class >> outElastic: v [
	v <= 0 ifTrue: [ ^ 0 ]. v >= 1 ifTrue: [ ^ 1 ].
	^ ((2 raisedTo: -10 * v) * (((v * 10) - 0.75) * 2.094395) sin) + 1
]

{ #category : 'rate functions' }
MKRate class >> outExpo: v [
	^ v >= 1 ifTrue: [ 1 ] ifFalse: [ 1 - (2 raisedTo: -10 * v) ]
]

{ #category : 'rate functions' }
MKRate class >> outQuad: v [
	^ 1 - ((1 - v) * (1 - v))
]

{ #category : 'rate functions' }
MKRate class >> outSine: v [
	^ (v * Float pi / 2) sin
]

{ #category : 'rate functions' }
MKRate class >> smoothClamped: x [
	"smoothstep 3c^2 - 2c^3 on x clamped to 0..1"
	| c |
	c := (x max: 0) min: 1.
	^ c * c * (3 - (2 * c))
]

{ #category : 'rate functions' }
MKRate class >> dampedSpring: x [
	"exp(-6c) * cos(12c) overshoot curve on x clamped to 0..1"
	| c |
	c := (x max: 0) min: 1.
	^ 1 - ((2.718281828 raisedTo: -6 * c) * (c * 12) cos)
]
