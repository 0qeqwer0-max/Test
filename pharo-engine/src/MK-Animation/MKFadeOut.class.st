"
Fades out (reverse of MKFadeIn).
"
Class {
	#name : 'MKFadeOut',
	#superclass : 'MKFadeIn',
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKFadeOut >> apply: a at: t [
	mob st dop: mob st dop * (1 - a). mob st dx: mob st dx + (shiftX * a). mob st dy: mob st dy + (shiftY * a).
	mob st ds: mob st ds * (1 + ((scaleF - 1) * a))
]

{ #category : 'initialization' }
MKFadeOut >> setMob: m [
	super setMob: m. intro := false. remove := true
]
