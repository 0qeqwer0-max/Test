"
Changes stroke or fill colour to a target.
"
Class {
	#name : 'MKRecolor',
	#superclass : 'MKAnim',
	#instVars : [
		'target'
	],
	#category : 'MK-Animation',
	#package : 'MK-Animation'
}

{ #category : 'animation hooks' }
MKRecolor >> apply: a at: t [
	mob leaves do: [:l | l st col: (MKGfx mix: (l strokeCol) with: target k: a) ]
]

{ #category : 'accessing' }
MKRecolor >> to: col [
	target := col
]
