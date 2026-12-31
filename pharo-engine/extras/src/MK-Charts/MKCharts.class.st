"
Charts and graphs: nice ticks (d3 style), axes, function plot, brace, number badge, underline, bar chart, bullets, force layout and network.
"
Class {
	#name : 'MKCharts',
	#superclass : 'MKToolkit',
	#category : 'MK-Charts',
	#package : 'MK-Charts'
}

{ #category : 'building' }
MKCharts class >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t [
	^ (MKAxesVisual on: tl) x: xr; y: yr; at: org; size: sz; count: cnt; start: t; build
]

{ #category : 'building' }
MKCharts class >> axes: tl x: xr y: yr at: org size: sz count: cnt start: t showX: sx [
	^ (MKChartAxesVisual on: tl) x: xr; y: yr; at: org; size: sz; count: cnt; start: t; showX: sx; build
]

{ #category : 'building' }
MKCharts class >> badge: tl number: k at: p color: c start: t [
	^ (MKBadgeVisual on: tl) number: k; at: p; color: c; start: t; build
]

{ #category : 'building' }
MKCharts class >> barChart: tl values: vs labels: ls at: org size: sz start: t [
	^ (MKBarChartVisual on: tl) values: vs; labels: ls; at: org; size: sz; start: t; build
]

{ #category : 'building' }
MKCharts class >> brace: tl from: p to: q depth: dp side: sd color: c label: s size: px start: t [
	^ (MKBraceVisual on: tl) from: p; to: q; depth: dp; side: sd; color: c; label: s; size: px; start: t; build
]

{ #category : 'building' }
MKCharts class >> bullets: tl items: its at: pos width: w size: px start: t gap: gp [
	^ (MKBulletsVisual on: tl) items: its; at: pos; width: w; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKCharts class >> forceLayout: n edges: es radius: r [
	^ self forceLayout: n edges: es radius: r every: 20
]

{ #category : 'building' }
MKCharts class >> forceLayout: n edges: es radius: r every: ev [
	^ (MKForceLayout nodes: n edges: es radius: r every: ev) compute
]

{ #category : 'building' }
MKCharts class >> network: tl labels: ls edges: es at: c radius: r start: t gap: gp [
	^ (MKNetworkVisual on: tl) labels: ls; edges: es; at: c; radius: r; start: t; gap: gp; build
]

{ #category : 'building' }
MKCharts class >> niceTicks: a to: b count: n [
	"d3-array ticks() / tickSpec(): step = (stop-start)/count, power = floor(log10 step), error = step/10^power, factor = 10 if error >= sqrt(50), 5 if >= sqrt(10), 2 if >= sqrt(2) else 1; ticks are multiples of power*factor inside [a,b]"
	| step power err factor inc i1 i2 out |
	step := (b - a) / (n max: 1). power := step ln / 10 ln. power := power floor. err := step / (10 raisedTo: power).
	factor := err >= 50 sqrt ifTrue: [ 10 ] ifFalse: [ err >= 10 sqrt ifTrue: [ 5 ] ifFalse: [ err >= 2 sqrt ifTrue: [ 2 ] ifFalse: [ 1 ] ] ].
	inc := (10 raisedTo: power) * factor.
	i1 := (a / inc) rounded. i2 := (b / inc) rounded. (i1 * inc) < a ifTrue: [ i1 := i1 + 1 ]. (i2 * inc) > b ifTrue: [ i2 := i2 - 1 ].
	out := OrderedCollection new. i1 to: i2 do: [:i | out add: ((i * inc) roundTo: (inc / 100) ) ]. ^ out asArray
]

{ #category : 'building' }
MKCharts class >> numStr: v [
	^ v isInteger ifTrue: [ v printString ] ifFalse: [ (v isFloat and: [ (v - v rounded) abs < 0.0001 ]) ifTrue: [ v rounded printString ] ifFalse: [ (v roundTo: 0.01) printString ] ]
]

{ #category : 'building' }
MKCharts class >> plot: tl map: map fn: f x: xr color: c start: t dur: d [
	^ (MKPlotVisual on: tl) map: map; fn: f; x: xr; color: c; start: t; dur: d; build
]

{ #category : 'building' }
MKCharts class >> underline: tl from: p to: q color: c start: t [
	^ (MKUnderlineVisual on: tl) from: p; to: q; color: c; start: t; build
]
