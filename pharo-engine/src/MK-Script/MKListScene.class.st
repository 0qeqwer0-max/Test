"
Narrated list scene.
"
Class {
	#name : 'MKListScene',
	#superclass : 'MKScene',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'accessing' }
MKListScene >> items [
	^ (fields at: 2) substrings: ';'
]

{ #category : 'drawing' }
MKListScene >> paintBody: c nc: nc tt: tt [
	(self shown: 0 tt: tt) ifTrue: [ self ar: 'a' x: 1710 y: 150 c: c nc: nc ].
	self items doWithIndex: [:it :k | | y j |
		j := k - 1. y := 360 + (j * 140).
		(self shown: k tt: tt) ifTrue: [
			nc circle: 1760@(y + 45) radius: 34 color: (Color fromHexString: 'E8C36A') on: c.
			num
				ifTrue: [ self ar: 'n', j printString x: 1760 + (((nc arWidth: (self key: 'n', j printString)) - 20) // 2) y: y + 6 c: c nc: nc ]
				ifFalse: [ nc circle: 1760@(y + 45) radius: 16 color: (Color r: 0.04 g: 0.07 b: 0.14) on: c ].
			self ar: 'r', j printString x: 1690 y: y c: c nc: nc ] ]
]

{ #category : 'operations' }
MKListScene >> registerOn: d [
	self put: d key: 'a' text: (fields at: 1) size: 84 weight: 'Bold' color: 'E8C36A' width: 1500.
	self items doWithIndex: [:it :k |
		self put: d key: 'r', (k - 1) printString text: it size: 54 weight: 'Medium' color: 'F4F1EA' width: 1250.
		num ifTrue: [ self put: d key: 'n', (k - 1) printString text: ((k printString) collect: [:ch | Character value: 16r660 + ch digitValue ]) size: 44 weight: 'Bold' color: '0B1224' width: 60 ] ]
]
