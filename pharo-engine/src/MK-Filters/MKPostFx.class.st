"
Whole-frame filters applied by the renderer: blur, bloom, colour grade and vignette, each optionally masked to a rectangle.
"
Class {
	#name : 'MKPostFx',
	#superclass : 'Object',
	#instVars : [
		'script',
		'small',
		'sw',
		'sh',
		'fac'
	],
	#category : 'MK-Filters',
	#package : 'MK-Filters'
}

{ #category : 'instance creation' }
MKPostFx class >> install: blk [
	"script: [:t | Dictionary] evaluated per frame (t in seconds). keys: blur (sigma px), focusY / focusH (tilt-shift band), bloom (gain), bloomThr (0-255), bloomR, sat, contrast, bright, gainR, gainG, gainB, vignette (0-1)"
	| p |
	p := self new. p setScript: blk. Smalltalk globals at: #MKPostActive put: p. ^ p
]

{ #category : 'building' }
MKPostFx class >> remove [
	Smalltalk globals removeKey: #MKPostActive ifAbsent: [ nil ]
]

{ #category : 'animation' }
MKPostFx >> apply: ba w: w h: h t: t [
	| d |
	d := script value: t. d isNil ifTrue: [ ^ self ].
	((d includesKey: #blur) or: [ d includesKey: #bloom ]) ifTrue: [ self downsample: ba w: w h: h ].
	(d includesKey: #bloom) ifTrue: [ self bloom: d ba: ba w: w h: h ].
	(d includesKey: #blur) ifTrue: [ self blur: d ba: ba w: w h: h ].
	((d includesKey: #sat) or: [ (d includesKey: #contrast) or: [ (d includesKey: #bright) or: [ (d includesKey: #gainR) or: [ d includesKey: #vignette ] ] ] ]) ifTrue: [ self grade: d ba: ba w: w h: h ]
]

{ #category : 'operations' }
MKPostFx >> bloom: d ba: ba w: w h: h [
	"bright-pass on the small copy (v - threshold)*2, blur, add back: glow around bright text and shapes"
	| thr gain rho bl n f |
	thr := d at: #bloomThr ifAbsent: [ 150 ]. gain := d at: #bloom. rho := ((d at: #bloomR ifAbsent: [ 30 ]) / (0.82 * fac)) rounded max: 1.
	n := small size. bl := Array new: n. 1 to: n do: [:i | bl at: i put: (((small at: i) - thr) * 2 max: 0 min: 255) ].
	"swap buffers: blur the bright copy, keep the original small for a later blur pass"
	[ | keep | keep := small. small := bl. self boxBlur: small rho: rho. self boxBlur: small rho: rho. bl := small. small := keep ] value.
	f := fac. gain := (gain * 256) rounded.
	0 to: h - 1 do: [:y | | base |
		base := ((y // f) min: sh - 1) * sw * 3.
		0 to: w - 1 do: [:x | | q p |
			q := base + (((x // f) min: sw - 1) * 3) + 1. p := ((y * w) + x) * 4.
			ba at: p + 1 put: ((ba at: p + 1) + (((bl at: q) * gain) bitShift: -8) min: 255).
			ba at: p + 2 put: ((ba at: p + 2) + (((bl at: q + 1) * gain) bitShift: -8) min: 255).
			ba at: p + 3 put: ((ba at: p + 3) + (((bl at: q + 2) * gain) bitShift: -8) min: 255) ] ]
]

{ #category : 'operations' }
MKPostFx >> blur: d ba: ba w: w h: h [
	"real box-blur pass on a 1/4 resolution copy (two passes ~ gaussian, sigma ~ 0.82 * rho * 4 px), blended per row by an optional tilt-shift focus band"
	| sigma rho fy fh f |
	sigma := d at: #blur. sigma < 1 ifTrue: [ ^ self ].
	rho := (sigma / (0.82 * fac)) rounded max: 1.
	self boxBlur: small rho: rho. self boxBlur: small rho: rho.
	fy := d at: #focusY ifAbsent: [ nil ]. fh := d at: #focusH ifAbsent: [ 200 ]. f := fac.
	0 to: h - 1 do: [:y | | m sy base |
		m := fy isNil ifTrue: [ 1.0 ] ifFalse: [ (((y - fy) abs - (fh / 2)) / (fh / 2)) max: 0 min: 1 ].
		m > 0.01 ifTrue: [ | m256 |
			m256 := (m * 256) rounded. sy := (y // f) min: sh - 1. base := sy * sw * 3.
			0 to: w - 1 do: [:x | | sx q p |
				(self maskOk: x y: y d: d) ifTrue: [ sx := (x // f) min: sw - 1. q := base + (sx * 3) + 1. p := ((y * w) + x) * 4.
				ba at: p + 1 put: (((ba at: p + 1) * (256 - m256)) + ((small at: q) * m256)) // 256.
				ba at: p + 2 put: (((ba at: p + 2) * (256 - m256)) + ((small at: q + 1) * m256)) // 256.
				ba at: p + 3 put: (((ba at: p + 3) * (256 - m256)) + ((small at: q + 2) * m256)) // 256 ] ] ] ]
]

{ #category : 'operations' }
MKPostFx >> boxBlur: arr rho: rho [
	"two passes (H then V) of running-sum box blur = triangle kernel; call twice for a gaussian-like result"
	| tmp n |
	n := sw * sh * 3. tmp := Array new: n.
	0 to: sh - 1 do: [:y | 0 to: 2 do: [:ch | | sum cnt base |
		base := y * sw * 3 + ch + 1. sum := 0. cnt := 0.
		0 to: (rho min: sw - 1) do: [:k | sum := sum + (arr at: base + (k * 3)). cnt := cnt + 1 ].
		0 to: sw - 1 do: [:x | | add sub |
			tmp at: base + (x * 3) put: sum // cnt.
			add := x + rho + 1. sub := x - rho.
			add < sw ifTrue: [ sum := sum + (arr at: base + (add * 3)). cnt := cnt + 1 ].
			sub >= 0 ifTrue: [ sum := sum - (arr at: base + (sub * 3)). cnt := cnt - 1 ] ] ] ].
	0 to: sw - 1 do: [:x | 0 to: 2 do: [:ch | | sum cnt base |
		base := x * 3 + ch + 1. sum := 0. cnt := 0.
		0 to: (rho min: sh - 1) do: [:k | sum := sum + (tmp at: base + (k * sw * 3)). cnt := cnt + 1 ].
		0 to: sh - 1 do: [:y | | add sub |
			arr at: base + (y * sw * 3) put: sum // cnt.
			add := y + rho + 1. sub := y - rho.
			add < sh ifTrue: [ sum := sum + (tmp at: base + (add * sw * 3)). cnt := cnt + 1 ].
			sub >= 0 ifTrue: [ sum := sum - (tmp at: base + (sub * sw * 3)). cnt := cnt - 1 ] ] ] ]
]

{ #category : 'operations' }
MKPostFx >> downsample: ba w: w h: h [
	"4x4 grid, sampling 4 pixels per cell"
	| i f |
	f := fac. sw := w // f. sh := h // f. small := Array new: sw * sh * 3. i := 1.
	0 to: sh - 1 do: [:y | | r0 r1 |
		r0 := ((y * f) + 1) * w. r1 := ((y * f) + 3) * w.
		0 to: sw - 1 do: [:x | | p0 p1 p2 p3 x0 |
			x0 := x * f. p0 := (r0 + x0) * 4. p1 := (r0 + x0 + 2) * 4. p2 := (r1 + x0) * 4. p3 := (r1 + x0 + 2) * 4.
			small at: i put: ((ba at: p0 + 1) + (ba at: p1 + 1) + (ba at: p2 + 1) + (ba at: p3 + 1)) // 4.
			small at: i + 1 put: ((ba at: p0 + 2) + (ba at: p1 + 2) + (ba at: p2 + 2) + (ba at: p3 + 2)) // 4.
			small at: i + 2 put: ((ba at: p0 + 3) + (ba at: p1 + 3) + (ba at: p2 + 3) + (ba at: p3 + 3)) // 4.
			i := i + 3 ] ]
]

{ #category : 'operations' }
MKPostFx >> grade: d ba: ba w: w h: h [
	"colour grading: saturation around luma, contrast around 0.5, brightness, per-channel gain (tint), radial vignette. LUT per channel, integer maths per pixel."
	| sat con br gr gg gb lutB lutG lutR vk vig vxi cx cy |
	sat := ((d at: #sat ifAbsent: [ 1 ]) * 256) rounded. con := d at: #contrast ifAbsent: [ 1 ]. br := d at: #bright ifAbsent: [ 0 ].
	gr := d at: #gainR ifAbsent: [ 1 ]. gg := d at: #gainG ifAbsent: [ 1 ]. gb := d at: #gainB ifAbsent: [ 1 ]. vk := d at: #vignette ifAbsent: [ 0 ].
	lutR := Array new: 256. lutG := Array new: 256. lutB := Array new: 256.
	0 to: 255 do: [:v | | u |
		u := (((v / 255.0) - 0.5) * con) + 0.5 + br.
		lutR at: v + 1 put: ((u * gr * 255) rounded max: 0 min: 255).
		lutG at: v + 1 put: ((u * gg * 255) rounded max: 0 min: 255).
		lutB at: v + 1 put: ((u * gb * 255) rounded max: 0 min: 255) ].
	vig := Array new: 256. 0 to: 255 do: [:i | | r2 |
		r2 := i / 127.0 / 2. vig at: i + 1 put: ((1 - (vk * (((r2 - 0.15) / 0.85) max: 0 min: 1) squared * 1.4)) max: 0) * 256 ].
	cx := w / 2.0. cy := h / 2.0.
	vxi := (0 to: w - 1) collect: [:x | (((x - cx) / cx) squared * 127) rounded ].
	0 to: h - 1 do: [:y | | vy |
		vy := (((y - cy) / cy) squared * 127) rounded.
		0 to: w - 1 do: [:x | | p b g r l idx mv |
			(self maskOk: x y: y d: d) ifTrue: [ p := ((y * w) + x) * 4. b := ba at: p + 1. g := ba at: p + 2. r := ba at: p + 3.
			sat ~= 256 ifTrue: [ l := ((77 * r) + (150 * g) + (29 * b)) bitShift: -8.
				r := (l + (((r - l) * sat) bitShift: -8)) max: 0 min: 255. g := (l + (((g - l) * sat) bitShift: -8)) max: 0 min: 255. b := (l + (((b - l) * sat) bitShift: -8)) max: 0 min: 255 ].
			idx := ((vxi at: x + 1) + vy) min: 255. mv := (vig at: idx + 1) truncated.
			ba at: p + 1 put: (((lutB at: b + 1) * mv) bitShift: -8).
			ba at: p + 2 put: (((lutG at: g + 1) * mv) bitShift: -8).
			ba at: p + 3 put: (((lutR at: r + 1) * mv) bitShift: -8) ] ] ]
]

{ #category : 'operations' }
MKPostFx >> maskOk: x y: y d: d [
	"per-object / region filter mask: keys rx0 ry0 rx1 ry1 (+ outside true = filter everything except the rectangle)"
	| ins |
	(d includesKey: #rx0) ifFalse: [ ^ true ].
	ins := x >= (d at: #rx0) and: [ x <= (d at: #rx1) and: [ y >= (d at: #ry0) and: [ y <= (d at: #ry1) ] ] ].
	^ ins ~= (d at: #outside ifAbsent: [ false ])
]

{ #category : 'initialization' }
MKPostFx >> setScript: b [
	script := b. fac := 4
]
