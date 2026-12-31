"
Narrated title scene.
"
Class {
	#name : 'MKTitleScene',
	#superclass : 'MKScene',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'drawing' }
MKTitleScene >> paintBody: c nc: nc tt: tt [
	(self shown: 0 tt: tt) ifTrue: [ self ar: 'a' x: 1710 y: 360 c: c nc: nc. self ar: 'b' x: 1710 y: 640 c: c nc: nc ]
]

{ #category : 'operations' }
MKTitleScene >> registerOn: d [
	self put: d key: 'a' text: (fields at: 1) size: 110 weight: 'Bold' color: 'E8C36A' width: 1500.
	self put: d key: 'b' text: (fields at: 2) size: 50 weight: 'Medium' color: 'F4F1EA' width: 1400
]
