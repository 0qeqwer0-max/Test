"
Scene transitions and title elements: wipe, iris, push slide (moves both scenes), cross fade, scene stitcher with Remotion-style overlap timing, title card, lower third, token fly.
"
Class {
	#name : 'MKTransitions',
	#superclass : 'MKToolkit',
	#category : 'MK-Toolkit-Widgets',
	#package : 'MK-Toolkit-Widgets'
}

{ #category : 'building' }
MKTransitions class >> crossFade: tl out: mobsA in: mobsB at: t dur: du [
	^ (MKCrossFadeVisual on: tl) out: mobsA; in: mobsB; at: t; dur: du; build
]

{ #category : 'building' }
MKTransitions class >> iris: tl at: t dur: du color: c [
	^ (MKIrisVisual on: tl) at: t; dur: du; color: c; build
]

{ #category : 'building' }
MKTransitions class >> lowerThird: tl name: nm role: rl at: p start: t dur: du [
	^ (MKLowerThirdVisual on: tl) name: nm; role: rl; at: p; start: t; dur: du; build
]

{ #category : 'building' }
MKTransitions class >> pushSlide: tl out: mobsA in: mobsB dir: v at: t dur: du [
	^ (MKPushSlideVisual on: tl) out: mobsA; in: mobsB; dir: v; at: t; dur: du; build
]

{ #category : 'building' }
MKTransitions class >> stitch: tl scenes: ss kinds: ks hold: hs dur: du start: t [
	^ (MKStitchVisual on: tl) scenes: ss; kinds: ks; hold: hs; dur: du; start: t; build
]

{ #category : 'building' }
MKTransitions class >> titleCard: tl title: ti sub: sb at: p start: t [
	^ (MKTitleCardVisual on: tl) title: ti; sub: sb; at: p; start: t; build
]

{ #category : 'building' }
MKTransitions class >> tokenFly: tl text: s size: px from: p0 to: p1 color: c start: t dur: du [
	^ (MKTokenFlyVisual on: tl) text: s; size: px; from: p0; to: p1; color: c; start: t; dur: du; build
]

{ #category : 'building' }
MKTransitions class >> wipe: tl dir: d at: t dur: du color: c [
	^ (MKWipeVisual on: tl) dir: d; at: t; dur: du; color: c; build
]
