"
An image texture with a mip chain, for the depth rasteriser. The base colour map and, when present, the
glTF metallic/roughness map (green = roughness, blue = metal) are read from PNG files named
prefix_bc_0.png, prefix_bc_1.png (half size) ... and prefix_mr_0.png ...; scripts/mesh_edit.py writes
them. Level 0 is the full size map. The rasteriser picks one level per triangle from the ratio of texel
area to screen area and filters bilinearly inside it; there is no trilinear blending between levels.
"
Class {
	#name : 'MK3DTexture',
	#superclass : 'Object',
	#instVars : [ 'colorForms', 'mrForms' ],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MK3DTexture class >> prefix: aPath levels: n [
	"loads prefix_bc_L.png for L = 0 .. n-1 (and the _mr_ chain when the files exist)"
	| t |
	t := self new.
	t setColor: ((0 to: n - 1) collect: [:l | PNGReadWriter formFromFileNamed: aPath, '_bc_', l printString, '.png' ])
		mr: (((aPath, '_mr_0.png') asFileReference exists)
			ifTrue: [ (0 to: n - 1) collect: [:l | PNGReadWriter formFromFileNamed: aPath, '_mr_', l printString, '.png' ] ]
			ifFalse: [ nil ]).
	^ t
]

{ #category : 'initialization' }
MK3DTexture >> setColor: colors mr: mrs [
	colorForms := colors. mrForms := mrs
]

{ #category : 'accessing' }
MK3DTexture >> levelCount [ ^ colorForms size ]

{ #category : 'accessing' }
MK3DTexture >> widthAt: l [ ^ (colorForms at: l + 1) width ]

{ #category : 'accessing' }
MK3DTexture >> heightAt: l [ ^ (colorForms at: l + 1) height ]

{ #category : 'accessing' }
MK3DTexture >> bitsAt: l [ ^ (colorForms at: l + 1) bits ]

{ #category : 'accessing' }
MK3DTexture >> mrBitsAt: l [
	"nil when the model has no metallic/roughness map"
	^ mrForms ifNil: [ nil ] ifNotNil: [:m | (m at: l + 1) bits ]
]
