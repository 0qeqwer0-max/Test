"
Low-level drawing helpers on the Athens/Cairo canvas: polygons, segments, discs, glows, linear gradients, colour mixing.
"
Class {
	#name : 'MKGfx',
	#superclass : 'Object',
	#category : 'MK-Mobjects',
	#package : 'MK-Mobjects'
}

{ #category : 'building' }
MKGfx class >> disc: p r: r col: col on: c [
	| pts |
	pts := (0 to: 15) collect: [:i | (p x + (r * (i * 0.3927) cos))@(p y + (r * (i * 0.3927) sin)) ].
	self poly: pts col: col on: c
]

{ #category : 'building' }
MKGfx class >> glow: p r: r col: col k: k on: c [
	"radial gradient glow (Gizeh ColorGradient 'radial': stops 0..1 from colour to transparent)"
	| g |
	g := c surface createRadialGradient: { 0 -> (col alpha: k). 0.35 -> (col alpha: k * 0.45). 1 -> (col alpha: 0) } center: p radius: r focalPoint: p.
	c setPaint: g. c drawShape: ((p x - r)@(p y - r) corner: (p x + r)@(p y + r))
]

{ #category : 'building' }
MKGfx class >> linearFrom: a to: b stops: stops rect: rect on: c [
	"Gizeh linear ColorGradient"
	c setPaint: (c surface createLinearGradient: stops start: a stop: b). c drawShape: rect
]

{ #category : 'building' }
MKGfx class >> mix: a with: b k: k [
	^ Color r: a red + ((b red - a red) * k) g: a green + ((b green - a green) * k) b: a blue + ((b blue - a blue) * k) alpha: a alpha + ((b alpha - a alpha) * k)
]

{ #category : 'building' }
MKGfx class >> poly: pts col: col on: c [
	pts size < 3 ifTrue: [ ^ self ].
	c setPaint: col.
	c drawShape: (c createPath: [:b | b absolute; moveTo: pts first. pts allButFirst do: [:p | b lineTo: p ]. b close ])
]

{ #category : 'building' }
MKGfx class >> seg: p to: q w: w col: col on: c [
	| dx dy l nx ny ex ey |
	dx := q x - p x. dy := q y - p y. l := ((dx * dx) + (dy * dy)) sqrt.
	l < 0.0001 ifTrue: [ ^ self ].
	ex := dx / l * (w * 0.3). ey := dy / l * (w * 0.3).
	nx := dy / l * (w / 2). ny := dx / l * (w / 2) negated.
	self poly: { (p x - ex + nx)@(p y - ey + ny). (q x + ex + nx)@(q y + ey + ny). (q x + ex - nx)@(q y + ey - ny). (p x - ex - nx)@(p y - ey - ny) } col: col on: c
]
