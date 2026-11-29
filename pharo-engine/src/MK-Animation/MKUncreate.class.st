"
Reverse of MKCreate.
"
Class {
	#name : 'MKUncreate',
	#superclass : 'MKCreate',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKUncreate >> apply: a at: t [
	self eachLeaf: [:l :k | l st draw: 1 - k. l st fillK: 1 - k ] alpha: a
]

{ #category : 'initialization' }
MKUncreate >> setMob: m [
	super setMob: m. intro := false. remove := true
]
