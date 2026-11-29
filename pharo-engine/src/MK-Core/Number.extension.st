Extension { #name : 'Number' }

{ #category : '*MK-Core' }
Number >> max: lo min: hi [
	"clamp helper used by the post filters (not in Pharo)"
	^ (self max: lo) min: hi
]
