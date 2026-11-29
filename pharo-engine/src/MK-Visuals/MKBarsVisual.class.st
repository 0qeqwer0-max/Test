"
sorting bars standing on a baseline at pos; returns the Array of bar mobs
Fluent builder for the bars visual (the former class-side method MKDevVisuals class>>bars:). Setters: values, at, width, maxH.
"
Class {
	#name : 'MKBarsVisual',
	#superclass : 'MKVisual',
	#category : 'MK-Visuals',
	#package : 'MK-Visuals'
}

{ #category : 'accessing' }
MKBarsVisual class >> home [
	^ Smalltalk at: #MKDevVisuals
]

{ #category : 'parameters' }
MKBarsVisual >> values: aValue [
	args at: #values put: aValue
]

{ #category : 'parameters' }
MKBarsVisual >> at: aValue [
	args at: #at put: aValue
]

{ #category : 'parameters' }
MKBarsVisual >> width: aValue [
	args at: #width put: aValue
]

{ #category : 'parameters' }
MKBarsVisual >> maxH: aValue [
	args at: #maxH put: aValue
]

{ #category : 'operations' }
MKBarsVisual >> build [
	^ self bars: (self param: #tl) values: (self param: #values) at: (self param: #at) width: (self param: #width) maxH: (self param: #maxH)
]

{ #category : 'private' }
MKBarsVisual >> bars: tl values: vs at: pos width: bw maxH: mh [
	"sorting bars standing on a baseline at pos; returns the Array of bar mobs"
	| mx out |
	mx := (vs inject: 1 into: [:a :b | a max: b ]). out := OrderedCollection new.
	vs doWithIndex: [:v :i | | h b |
		h := v / mx * mh. b := MKMob roundRect: bw - 8 h: h r: 6. b at: (pos x + ((i - 1) * bw))@(pos y - (h / 2)). b stroke: (Color r: 0.45 g: 0.65 b: 1). b fill: (Color r: 0.45 g: 0.65 b: 1 alpha: 0.85). tl add: b. out add: b ].
	^ out asArray
]
