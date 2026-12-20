"
Diagrams: dagre-style flowchart, state-machine walk, table viewer, layers, timeline, sequence diagram v2 and auto git graph, rounded shapes, paths, chips.
"
Class {
	#name : 'MKDiagrams',
	#superclass : 'MKToolkit',
	#category : 'MK-Tech',
	#package : 'MK-Tech'
}

{ #category : 'building' }
MKDiagrams class >> chip: tl text: s size: px color: c stroke: sc fill: f at: p from: t0 to: t1 [
	^ (MKChipVisual on: tl) text: s; size: px; color: c; stroke: sc; fill: f; at: p; from: t0; to: t1; build
]

{ #category : 'building' }
MKDiagrams class >> flow: tl nodes: ns edges: es at: pos size: px start: t gap: gp [
	^ (MKFlowVisual on: tl) nodes: ns; edges: es; at: pos; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> gitAuto: tl commits: cs at: pos dx: dx dy: dy start: t gap: gp [
	^ (MKGitAutoVisual on: tl) commits: cs; at: pos; dx: dx; dy: dy; start: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> layers: tl names: ns notes: nts at: pos width: w size: px start: t gap: gp [
	^ (MKLayersVisual on: tl) names: ns; notes: nts; at: pos; width: w; size: px; start: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> path: tl pts: pts color: c width: w head: hd from: t0 [
	^ (MKPathVisual on: tl) pts: pts; color: c; width: w; head: hd; from: t0; build
]

{ #category : 'building' }
MKDiagrams class >> rankOf: ids edges: es [
	^ (MKRankLayout ids: ids edges: es) compute
]

{ #category : 'building' }
MKDiagrams class >> rounded: pts radius: rad [
	"mermaid gitGraphRenderer style: orthogonal path whose corners are rounded (quadratic arcs); returns points"
	| out |
	out := OrderedCollection new. out add: pts first.
	2 to: pts size - 1 do: [:i | | a p b da db la lb r s e |
		a := pts at: i - 1. p := pts at: i. b := pts at: i + 1.
		da := a - p. db := b - p. la := da r max: 0.001. lb := db r max: 0.001.
		r := (rad min: la / 2) min: lb / 2.
		s := p + (da / la * r). e := p + (db / lb * r).
		0 to: 6 do: [:k | | u v |
			u := k / 6.0. v := 1 - u.
			out add: ((s * (v * v)) + (p * (2 * u * v)) + (e * (u * u))) ] ].
	out add: pts last. ^ out asArray
]

{ #category : 'building' }
MKDiagrams class >> sequence: tl actors: as messages: ms at: pos width: w height: h start: t gap: gp [
	^ (MKDiagramSequenceVisual on: tl) actors: as; messages: ms; at: pos; width: w; height: h; start: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> table: tl rows: rows at: pos colW: cw size: px start: t gap: gp highlight: hl [
	^ (MKTableVisual on: tl) rows: rows; at: pos; colW: cw; size: px; start: t; gap: gp; highlight: hl; build
]

{ #category : 'building' }
MKDiagrams class >> timeline: tl milestones: ms at: pos width: w start: t gap: gp [
	^ (MKTimelineVisual on: tl) milestones: ms; at: pos; width: w; start: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> flowVisual: tl nodes: ns edges: es at: pos size: px start: t gap: gp frames: fs rankSep: rs [
	"the builder itself, so the caller keeps info and the edge paths (a walk travels along them)"
	^ (MKFlowVisual on: tl) nodes: ns; edges: es; at: pos; size: px; start: t; gap: gp; frames: fs; rankSep: rs; yourself
]

{ #category : 'building' }
MKDiagrams class >> walk: tl nodes: path info: info from: t gap: gp [
	^ (MKWalkVisual on: tl) nodes: path; info: info; from: t; gap: gp; build
]

{ #category : 'building' }
MKDiagrams class >> walk: tl nodes: path info: info from: t durations: ds paths: ps [
	^ (MKWalkVisual on: tl) nodes: path; info: info; from: t; durations: ds; paths: ps; build
]
