"
Narrated quote scene.
"
Class {
	#name : 'MKQuoteScene',
	#superclass : 'MKScene',
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'drawing' }
MKQuoteScene >> paintBody: c nc: nc tt: tt [
	(self shown: 0 tt: tt) ifTrue: [
		nc roundRect: (200@220 corner: 1720@760) radius: 36 color: (Color r: 0.1 g: 0.16 b: 0.3) on: c.
		nc rect: (1690@250 corner: 1710@730) color: (Color fromHexString: 'E8C36A') on: c.
		self ar: 'a' x: 1630 y: 300 c: c nc: nc. self ar: 'b' x: 1630 y: 660 c: c nc: nc ]
]

{ #category : 'operations' }
MKQuoteScene >> registerOn: d [
	self put: d key: 'a' text: (fields at: 1) size: 64 weight: 'Bold' color: 'F4F1EA' width: 1250.
	self put: d key: 'b' text: (fields at: 2) size: 40 weight: 'Medium' color: 'E8C36A' width: 800
]
