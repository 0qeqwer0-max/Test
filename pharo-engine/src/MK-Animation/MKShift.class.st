"
Moves a mobject by or to a point.
"
Class {
	#name : 'MKShift',
	#superclass : 'MKAnim',
	#instVars : [
		'tx',
		'ty'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKShift >> apply: a at: t [
	mob st dx: mob st dx + ((tx - mob x) * a). mob st dy: mob st dy + ((ty - mob y) * a)
]

{ #category : 'accessing' }
MKShift >> by: p [
	tx := mob x + p x. ty := mob y + p y
]

{ #category : 'accessing' }
MKShift >> to: p [
	tx := p x. ty := p y
]
