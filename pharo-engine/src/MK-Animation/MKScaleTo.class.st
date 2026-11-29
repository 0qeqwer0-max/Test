"
Scales a mobject by a factor.
"
Class {
	#name : 'MKScaleTo',
	#superclass : 'MKAnim',
	#instVars : [
		'k'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKScaleTo >> apply: a at: t [
	mob st ds: mob st ds * (1 + ((k - 1) * a))
]

{ #category : 'accessing' }
MKScaleTo >> factor: f [
	k := f
]
