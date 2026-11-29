"
Abstract layout strategy. A layout object holds its inputs (set by a class-side constructor of the subclass) and answers compute, the positions or ranks it assigns. Subclasses: MKFlexLayout, MKGridLayout, MKTreeLayout, MKRankLayout, MKForceLayout. Inputs are plain collections so the layouts are testable without any drawing.
"
Class {
	#name : 'MKLayout',
	#superclass : 'Object',
	#category : 'MK-Layout',
	#package : 'MK-Layout'
}

{ #category : 'layout' }
MKLayout >> compute [
	^ self subclassResponsibility
]
