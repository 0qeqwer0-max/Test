"
Declarative scene script for narrated videos (tested with Arabic narration) on top of MKScript and MKBuilder. Each scene is added with one message that states its kind, its on-screen fields and the narration it accompanies (says:). Example: MKNarratedVideo new title: 'Heading' sub: 'Subheading' says: 'narration words'; list: 'Head' items: #('a' 'b') says: '...'; quote: 'text' source: 'who' says: '...'; wordTimings: 'words.txt'; total: 12; renderTo: 'out.mp4'. scriptText answers the line-based script format that MKScript parses (kind|numbered flag|narration|fields). wordTimings: names a file of start|end|word lines (e.g. from Whisper); evenTimings: guesses uniform timings from the narration when no alignment exists (an estimate, not an alignment). Limit: the alignment step was only exercised with Arabic narration; with Latin narration the build failed in a test (empty alignment), so use Arabic text.
"
Class {
	#name : 'MKNarratedVideo',
	#superclass : 'Object',
	#instVars : [
		'scenes',
		'wordsPath',
		'totalSeconds'
	],
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'instance creation' }
MKNarratedVideo class >> new [
	^ super new setUp
]

{ #category : 'scenes' }
MKNarratedVideo >> claim: head body: body says: narration [
	self addKind: 'claim' numbered: false narration: narration fields: { head. body }
]

{ #category : 'scenes' }
MKNarratedVideo >> list: head items: items says: narration [
	self addKind: 'list' numbered: false narration: narration fields: { head. (items inject: '' into: [:a :i | a isEmpty ifTrue: [ i ] ifFalse: [ a, ';', i ] ]) }
]

{ #category : 'scenes' }
MKNarratedVideo >> numberedList: head items: items says: narration [
	self addKind: 'list' numbered: true narration: narration fields: { head. (items inject: '' into: [:a :i | a isEmpty ifTrue: [ i ] ifFalse: [ a, ';', i ] ]) }
]

{ #category : 'scenes' }
MKNarratedVideo >> quote: text source: source says: narration [
	self addKind: 'quote' numbered: false narration: narration fields: { text. source }
]

{ #category : 'scenes' }
MKNarratedVideo >> title: head sub: sub says: narration [
	self addKind: 'title' numbered: false narration: narration fields: { head. sub }
]

{ #category : 'parameters' }
MKNarratedVideo >> total: seconds [
	totalSeconds := seconds
]

{ #category : 'parameters' }
MKNarratedVideo >> wordTimings: aPath [
	wordsPath := aPath
]

{ #category : 'parameters' }
MKNarratedVideo >> evenTimings: wordsPerSecond [
	"writes a words file that spreads the narration words uniformly; an estimate only"
	| file t stream |
	file := FileReference newTempFilePrefix: 'mkwords' suffix: '.txt'.
	t := 0.2.
	stream := WriteStream on: String new.
	scenes do: [:s | (s at: 3) substrings do: [:w | stream nextPutAll: (t roundTo: 0.01) printString; nextPut: $|; nextPutAll: ((t + (0.9 / wordsPerSecond)) roundTo: 0.01) printString; nextPut: $|; nextPutAll: w; lf. t := t + (1 / wordsPerSecond) ] ].
	file writeStreamDo: [:s | s nextPutAll: stream contents ].
	wordsPath := file fullName.
	totalSeconds isNil ifTrue: [ totalSeconds := t + 0.5 ]
]

{ #category : 'operations' }
MKNarratedVideo >> build [
	"answers the MKScene objects; also sets the MKScenes global that renderTo: uses"
	| file |
	wordsPath isNil ifTrue: [ ^ self error: 'set wordTimings: or evenTimings: first' ].
	totalSeconds isNil ifTrue: [ ^ self error: 'set total: first' ].
	file := FileReference newTempFilePrefix: 'mkscript' suffix: '.txt'.
	file writeStreamDo: [:s | s nextPutAll: self scriptText ].
	^ MKBuilder build: file fullName words: wordsPath total: totalSeconds
]

{ #category : 'operations' }
MKNarratedVideo >> renderTo: aPath [
	^ self renderTo: aPath fps: 20
]

{ #category : 'operations' }
MKNarratedVideo >> renderTo: aPath fps: fps [
	self build.
	^ (Smalltalk at: #MKNRenderTool) new render: ((Smalltalk globals at: #MKScenes) collect: [:x | x value ]) w: 1920 h: 1080 fps: fps to: aPath
]

{ #category : 'accessing' }
MKNarratedVideo >> scriptText [
	^ String streamContents: [:s |
		scenes do: [:sc |
			s nextPutAll: (sc at: 1); nextPut: $|; nextPutAll: ((sc at: 2) ifTrue: [ '1' ] ifFalse: [ '0' ]); nextPut: $|; nextPutAll: (sc at: 3); nextPut: $|.
			s nextPutAll: ('|' join: (sc at: 4)); lf ] ]
]

{ #category : 'accessing' }
MKNarratedVideo >> sceneCount [
	^ scenes size
]

{ #category : 'private' }
MKNarratedVideo >> addKind: kind numbered: flag narration: narration fields: fields [
	scenes add: { kind. flag. narration. fields }
]

{ #category : 'initialization' }
MKNarratedVideo >> setUp [
	scenes := OrderedCollection new
]
