"
Rotates a mobject by an angle.
"
Class {
	#name : 'MKRotate',
	#superclass : 'MKAnim',
	#instVars : [
		'ang'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'accessing' }
MKRotate >> angle: r [
	ang := r
]

{ #category : 'animation hooks' }
MKRotate >> apply: a at: t [
	mob st drot: mob st drot + (ang * a)
]
