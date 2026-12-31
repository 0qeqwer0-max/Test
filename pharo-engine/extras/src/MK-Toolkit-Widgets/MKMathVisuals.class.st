"
Maths visuals: equations with fractions and superscripts, matrices, matrix times vector, probability tree, algebra solving chain, number line, intervals, Venn diagrams.
"
Class {
	#name : 'MKMathVisuals',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKMathVisuals class >> brackets: tl at: p w: w h: h start: t [
	^ (MKBracketsVisual on: tl) at: p; w: w; h: h; start: t; build
]

{ #category : 'building' }
MKMathVisuals class >> edgeLabelFrom: a to: b [
	"label anchor beside the middle of an edge: pushed 34px off the line along its upward normal, so text never sits on the stroke"
	| dx dy len |
	dx := b x - a x. dy := b y - a y. len := ((dx * dx) + (dy * dy)) sqrt max: 1.
	^ (((a x + b x) / 2) + (dy / len * 34)) @ (((a y + b y) / 2) - (dx abs / len * 34))
]

{ #category : 'building' }
MKMathVisuals class >> equation: tl parts: ps at: p size: px start: t gap: gp [
	^ (MKEquationVisual on: tl) parts: ps; at: p; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKMathVisuals class >> interval: tl on: nl from: a to: b openLo: ol openHi: oh y: y color: c label: s start: t [
	^ (MKIntervalVisual on: tl) on: nl; from: a; to: b; openLo: ol; openHi: oh; y: y; color: c; label: s; start: t; build
]

{ #category : 'building' }
MKMathVisuals class >> matVec: tl rows: rs vec: vs at: p start: t gap: gp [
	^ (MKMatVecVisual on: tl) rows: rs; vec: vs; at: p; start: t; gap: gp; build
]

{ #category : 'building' }
MKMathVisuals class >> matrix: tl rows: rs at: p cell: cs size: px start: t gap: gp hl: hl [
	^ (MKMatrixVisual on: tl) rows: rs; at: p; cell: cs; size: px; start: t; gap: gp; hl: hl; build
]

{ #category : 'building' }
MKMathVisuals class >> matrixBlock: tl rows: rs at: p cw: cw ch: ch start: t [
	^ (MKMatrixBlockVisual on: tl) rows: rs; at: p; cw: cw; ch: ch; start: t; build
]

{ #category : 'building' }
MKMathVisuals class >> numberLine: tl lo: lo hi: hi at: p len: len step: st major: mj start: t [
	^ (MKNumberLineVisual on: tl) lo: lo; hi: hi; at: p; len: len; step: st; major: mj; start: t; build
]

{ #category : 'building' }
MKMathVisuals class >> numberText: v [
	^ (v isInteger or: [ (v - v rounded) abs < 0.0001 ]) ifTrue: [ v rounded printString ] ifFalse: [ v printString ]
]

{ #category : 'building' }
MKMathVisuals class >> probTree: tl root: rt branches: bs at: p dx: dx dy: dy start: t gap: gp [
	^ (MKProbTreeVisual on: tl) root: rt; branches: bs; at: p; dx: dx; dy: dy; start: t; gap: gp; build
]

{ #category : 'building' }
MKMathVisuals class >> solveChain: tl steps: ss at: p size: px start: t gap: gp [
	^ (MKSolveChainVisual on: tl) steps: ss; at: p; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKMathVisuals class >> venn: tl sets: ss notes: ns start: t gap: gp [
	^ (MKVennVisual on: tl) sets: ss; notes: ns; start: t; gap: gp; build
]
