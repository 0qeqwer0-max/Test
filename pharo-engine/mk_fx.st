"MKFx v1: scene fades + Ken Burns drift. Wraps a scene paint block."
Object subclass: #MKFx instanceVariableNames: '' classVariableNames: '' package: 'MontageKit-Native'.
(Smalltalk globals at: #MKFx) class compile: 'wrap: paintBlock index: idx seconds: secs ^ [:c :nc :t | | z px py fade fi fo ang |
	z := 1.0 + (0.06 * (MKEase inOut: t)).
	ang := idx * 1.7.
	px := (ang cos) * 40 * t. py := (ang sin) * 24 * t.
	c pathTransform restoreAfter: [
		c pathTransform translateX: 960 + px Y: 540 + py.
		c pathTransform scaleBy: z.
		c pathTransform translateX: -960 Y: -540.
		paintBlock value: c value: nc value: t ].
	fi := 0.45 / secs. fo := 0.45 / secs.
	fade := t < fi ifTrue: [ 1.0 - (t / fi) ] ifFalse: [ t > (1.0 - fo) ifTrue: [ (t - (1.0 - fo)) / fo ] ifFalse: [ 0.0 ] ].
	fade > 0.001 ifTrue: [ nc rect: (0@0 corner: 1920@1080) color: (Color r: 0.04 g: 0.07 b: 0.14 alpha: (fade min: 1.0)) on: c ] ]' classified: 'fx'.
