"
Pulses scale and colour to draw attention (Manim Indicate: scale 1.2, yellow).
"
Class {
	#name : 'MKIndicate',
	#superclass : 'MKAnim',
	#instVars : [
		'scaleFactor',
		'color'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKIndicate >> apply: a at: t [
	"Manim Indicate: scale_factor 1.2, PURE_YELLOW, rate there_and_back"
	mob st ds: mob st ds * (1 + ((scaleFactor - 1) * a)). mob leaves do: [:l | l st col: (MKGfx mix: l strokeCol with: color k: a) ]
]

{ #category : 'accessing' }
MKIndicate >> color: c [
	color := c
]

{ #category : 'accessing' }
MKIndicate >> scale: f [
	scaleFactor := f
]

{ #category : 'initialization' }
MKIndicate >> setMob: m [
	super setMob: m. rate := #thereAndBack:. scaleFactor := 1.2. color := Color r: 1 g: 1 b: 0
]
