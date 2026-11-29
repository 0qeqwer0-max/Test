"
Abstract builder for one technical visual. Fluent authoring: MKTerminalVisual on: timeline, then one setter per parameter (lines:, at:, size:, start:, gap:...), then build. Parameters live in the args dictionary, so a builder can be configured step by step, kept, copied (copyWith:) and reused. Unknown messages are forwarded to the home toolkit class, so the original builder code (which calls shared helpers on self) runs unchanged. Subclass and override build or a helper to extend a visual.
"
Class {
	#name : 'MKVisual',
	#superclass : 'Object',
	#instVars : [
		'args'
	],
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKVisual class >> home [
	"the toolkit class that used to hold this builder as a class-side method"
	^ MKToolkit
]

{ #category : 'instance creation' }
MKVisual class >> on: aTimeline [
	^ self new setArgs: (Dictionary new at: #tl put: aTimeline; yourself)
]

{ #category : 'accessing' }
MKVisual >> args [
	^ args
]

{ #category : 'operations' }
MKVisual >> build [
	^ self subclassResponsibility
]

{ #category : 'operations' }
MKVisual >> copyWith: aDictionary [
	"a new builder of the same class with extra or replaced parameters"
	| c |
	c := self class new setArgs: args copy.
	aDictionary keysAndValuesDo: [:k :v | c args at: k put: v ].
	^ c
]

{ #category : 'private' }
MKVisual >> doesNotUnderstand: aMessage [
	(self class home respondsTo: aMessage selector) ifTrue: [ ^ aMessage sendTo: self class home ].
	^ super doesNotUnderstand: aMessage
]

{ #category : 'private' }
MKVisual >> param: aKey [
	^ args at: aKey ifAbsent: [ self error: 'missing parameter ', aKey printString, ' for ', self class name ]
]

{ #category : 'private' }
MKVisual >> param: aKey default: aValue [
	^ args at: aKey ifAbsent: [ aValue ]
]

{ #category : 'initialization' }
MKVisual >> setArgs: aDictionary [
	args := aDictionary
]
