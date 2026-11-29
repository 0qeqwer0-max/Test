"
Letters bounce in.
"
Class {
	#name : 'MKBounceIn',
	#superclass : 'MKAnim',
	#instVars : [
		'rise'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKBounceIn >> apply: a at: t [
	self eachLeaf: [:l :k | l st dy: l st dy + (rise * (1 - k)). l st dop: l st dop * (k * 3 min: 1) ] alpha: a
]

{ #category : 'initialization' }
MKBounceIn >> setMob: m [
	super setMob: m. intro := true. rate := #easeOutBack:. dur := 1.4. lag := 0.12. rise := 70
]
