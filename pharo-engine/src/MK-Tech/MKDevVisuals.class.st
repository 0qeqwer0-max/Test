"
Developer visuals: terminal, file tree, call stack, array cells, pointers, linked lists, sequence diagram v1, git graph, diff view, sorting bars, tidy tree layout. Layout of the tree follows Manim graph.py.
"
Class {
	#name : 'MKDevVisuals',
	#superclass : 'MKToolkit',
	#category : 'MK-Tech',
	#package : 'MK-Tech'
}

{ #category : 'building' }
MKDevVisuals class >> bars: tl values: vs at: pos width: bw maxH: mh [
	^ (MKBarsVisual on: tl) values: vs; at: pos; width: bw; maxH: mh; build
]

{ #category : 'building' }
MKDevVisuals class >> cells: tl values: vs at: pos cell: cs start: t gap: gp [
	^ (MKCellsVisual on: tl) values: vs; at: pos; cell: cs; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> diff: tl old: o new: n at: pos size: px start: t gap: gp [
	^ (MKDiffVisual on: tl) old: o; new: n; at: pos; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> fileTree: tl entries: es at: pos size: px start: t gap: gp [
	^ (MKFileTreeVisual on: tl) entries: es; at: pos; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> git: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	^ (MKGitVisual on: tl) commits: cs; at: pos; dx: dx; dy: dy; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> linked: tl values: vs at: pos cell: cs start: t gap: gp [
	^ (MKLinkedVisual on: tl) values: vs; at: pos; cell: cs; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> pointer: tl label: s at: p color: c [
	^ (MKPointerVisual on: tl) label: s; at: p; color: c; build
]

{ #category : 'building' }
MKDevVisuals class >> rowBar: tl at: pos width: w height: h from: t0 to: t1 color: c [
	^ (MKRowBarVisual on: tl) at: pos; width: w; height: h; from: t0; to: t1; color: c; build
]

{ #category : 'building' }
MKDevVisuals class >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	^ (MKSequenceVisual on: tl) actors: as; messages: ms; at: pos; width: w; height: h; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> stack: tl frames: names at: pos width: w size: px push: pushTimes pop: popTimes [
	^ (MKStackVisual on: tl) frames: names; at: pos; width: w; size: px; push: pushTimes; pop: popTimes; build
]

{ #category : 'building' }
MKDevVisuals class >> terminal: tl lines: ls at: pos size: px start: t cps: cps gap: gp [
	^ (MKTerminalVisual on: tl) lines: ls; at: pos; size: px; start: t; cps: cps; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> tree: tl children: ch root: r at: pos dx: dx dy: dy start: t gap: gp [
	^ (MKTreeVisual on: tl) children: ch; root: r; at: pos; dx: dx; dy: dy; start: t; gap: gp; build
]

{ #category : 'building' }
MKDevVisuals class >> treeLayout: children root: r [
	^ (MKTreeLayout children: children root: r) compute
]
