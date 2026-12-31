"
Narrated claim scene.
"
Class {
	#name : 'MKClaimScene',
	#superclass : 'MKScene',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'drawing' }
MKClaimScene >> paintBody: c nc: nc tt: tt [
	(self shown: 0 tt: tt) ifTrue: [
		nc roundRect: (1000@230 corner: 1730@760) radius: 32 color: (Color r: 0.2 g: 0.1 b: 0.14) on: c.
		self ar: 'p1' x: 1690 y: 260 c: c nc: nc. self ar: 'c' x: 1690 y: 380 c: c nc: nc ].
	(self shown: 1 tt: tt) ifTrue: [
		nc roundRect: (190@230 corner: 920@760) radius: 32 color: (Color r: 0.06 g: 0.2 b: 0.24) on: c.
		self ar: 'p2' x: 880 y: 260 c: c nc: nc. self ar: 'd' x: 880 y: 380 c: c nc: nc ]
]

{ #category : 'operations' }
MKClaimScene >> registerOn: d [
	self put: d key: 'p1' text: 'الادعاء' size: 44 weight: 'Bold' color: 'FF6B6B' width: 500.
	self put: d key: 'p2' text: 'الحقيقة' size: 44 weight: 'Bold' color: '4FD1C5' width: 500.
	self put: d key: 'c' text: (fields at: 1) size: 58 weight: 'Bold' color: 'F4F1EA' width: 620.
	self put: d key: 'd' text: (fields at: 2) size: 50 weight: 'Medium' color: 'F4F1EA' width: 620
]
