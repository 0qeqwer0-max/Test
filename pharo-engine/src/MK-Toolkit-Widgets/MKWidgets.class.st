"
UI-style widgets: grid and flex positions, cards, counters, progress bars, donut charts and line trackers.
"
Class {
	#name : 'MKWidgets',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKWidgets class >> card: tl title: ti body: bd at: p size: sz start: t [
	^ (MKCardVisual on: tl) title: ti; body: bd; at: p; size: sz; start: t; build
]

{ #category : 'building' }
MKWidgets class >> counter: tl to: v at: p size: px color: c start: t dur: d suffix: sf [
	^ (MKCounterVisual on: tl) to: v; at: p; size: px; color: c; start: t; dur: d; suffix: sf; build
]

{ #category : 'building' }
MKWidgets class >> donut: tl values: vs labels: ls at: c outer: ro inner: ri start: t gap: gp [
	^ (MKDonutVisual on: tl) values: vs; labels: ls; at: c; outer: ro; inner: ri; start: t; gap: gp; build
]

{ #category : 'building' }
MKWidgets class >> flexXs: widths in: total gap: g justify: j at: x0 [
	^ (MKFlexLayout widths: widths total: total gap: g justify: j origin: x0) compute
]

{ #category : 'building' }
MKWidgets class >> gridPoints: n cols: c0 cell: cs gap: gp at: org [
	^ (MKGridLayout count: n cols: c0 cell: cs gap: gp origin: org) compute
]

{ #category : 'building' }
MKWidgets class >> lineTracker: tl map: map fn: f x: xr color: c start: t dur: d [
	^ (MKLineTrackerVisual on: tl) map: map; fn: f; x: xr; color: c; start: t; dur: d; build
]

{ #category : 'building' }
MKWidgets class >> progress: tl at: p width: w value: v start: t dur: d [
	^ (MKProgressVisual on: tl) at: p; width: w; value: v; start: t; dur: d; build
]
