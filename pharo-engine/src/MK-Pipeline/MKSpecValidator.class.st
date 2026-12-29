"
Checks a video spec file before any render: file and JSON, format and version, frame size and fps, every scene (kind, required and unknown keys, types, colours, points inside the frame, text that may not fit, Arabic mixed with Latin, source files, from/until and line selectors, squiggle and mark tokens, table shape, flow node ids, seconds shorter than the steps need). Answers errors and warnings (each: severity, scene index, path, message), the total length and an estimated render time. Does not render and does not build diagrams, so it takes milliseconds.
"
Class {
	#name : 'MKSpecValidator',
	#superclass : 'Object',
	#instVars : [
		'issues',
		'dir',
		'width',
		'height',
		'fps',
		'seconds',
		'frames',
		'hasModel',
		'sceneFrames'
	],
	#category : 'MK-Pipeline',
	#package : 'MK-Pipeline'
}

{ #category : 'instance creation' }
MKSpecValidator class >> validateFile: aPath [
	^ self new validateFile: aPath; yourself
]

{ #category : 'initialization' }
MKSpecValidator >> initialize [
	super initialize. issues := OrderedCollection new. seconds := 0. frames := 0. width := 1920. height := 1080. fps := 20. sceneFrames := OrderedCollection new
]

{ #category : 'accessing' }
MKSpecValidator >> issues [
	^ issues
]

{ #category : 'accessing' }
MKSpecValidator >> errors [
	^ issues select: [:i | i first = #error ]
]

{ #category : 'accessing' }
MKSpecValidator >> warnings [
	^ issues select: [:i | i first = #warning ]
]

{ #category : 'accessing' }
MKSpecValidator >> isValid [
	^ self errors isEmpty
]

{ #category : 'accessing' }
MKSpecValidator >> totalSeconds [
	^ seconds
]

{ #category : 'accessing' }
MKSpecValidator >> renderRates [
	"milliseconds per frame by scene kind: draw+copy+pipe+encode-tail per frame measured on this machine from the C++ review's isolated cold scene profiles, scaled uniformly so the estimate matches the measured classic full render (187 s for 2771 frames), plus one 5 s image start-up. The cached/persistent pipeline renders the same spec in ~124-153 s. Unmeasured kinds use 50. Calibrated estimate, not a promise."
	^ Dictionary newFrom: { 'codeTour' -> 74.7. 'diff' -> 60.8. 'outro' -> 70.1. 'table' -> 36.3. 'terminal' -> 44.4. 'title' -> 47.6. 'scene3D' -> 120.0 }
]

{ #category : 'accessing' }
MKSpecValidator >> estimatedRenderSeconds [
	| rates |
	rates := self renderRates.
	^ (sceneFrames inject: 5 into: [:sum :kf | sum + ((kf value * (rates at: kf key ifAbsent: [ 50.0 ])) / 1000) ]) rounded
]

{ #category : 'schema' }
MKSpecValidator class >> schema [
	"kind -> { required keys. optional keys }; every scene may also carry the common keys"
	| d |
	d := Dictionary new.
	d at: 'title' put: { #(). #('text' 'subtitle') }.
	d at: 'outro' put: { #(). #('text') }.
	d at: 'codeTour' put: { #(). #('file' 'code' 'from' 'until' 'size' 'at' 'yOffset' 'view' 'cps' 'speed' 'steps' 'array' 'arraySize' 'arrayAt' 'arrayFrom' 'arrayLimit' 'arrayFrozen' 'ref' 'refAt' 'refSize' 'refFrom') }.
	d at: 'diff' put: { #('old' 'new'). #('size' 'at' 'diffAt' 'diffDur') }.
	d at: 'flow' put: { #('flows'). #() }.
	d at: 'tree' put: { #('nodes'). #('at' 'size' 'dx' 'dy' 'direction' 'start' 'gap' 'groups' 'focus') }.
	d at: 'table' put: { #('rows'). #('at' 'colW' 'size' 'start' 'gap' 'highlight') }.
	d at: 'terminal' put: { #(). #('file' 'code' 'from' 'until' 'at' 'size' 'start' 'speed' 'lineGap') }.
	d at: 'erdBuildUp' put: { #(). #('gap') }.
	d at: 'erdHighlight' put: { #('nodes'). #() }.
	d at: 'erdMove' put: { #('moves'). #() }.
	d at: 'erdPinned' put: { #(). #('lines') }.
	d at: 'scene3D' put: { #(). #('model' 'obj' 'scale' 'kit' 'parts' 'extras' 'renderer' 'aa' 'camera' 'explode' 'shell' 'shellParts' 'labels' 'fov' 'target' 'bgTop' 'bgBottom' 'shadow' 'glow' 'light' 'grid' 'gridStep' 'gridAlpha' 'floor' 'ao' 'shading' 'texture' 'textureLevels' 'quality' 'edit' 'path' 'strictPath' 'band' 'nativeSupersample') }.
	^ d
]

{ #category : 'schema' }
MKSpecValidator class >> commonKeys [
	^ #('kind' 'heading' 'texts' 'captions' 'chips' 'caption' 'captionY' 'seconds')
]

{ #category : 'running' }
MKSpecValidator >> add: sev scene: i path: p message: msg [
	issues add: { sev. i. p. msg }
]

{ #category : 'running' }
MKSpecValidator >> error: msg scene: i path: p [
	self add: #error scene: i path: p message: msg
]

{ #category : 'running' }
MKSpecValidator >> warn: msg scene: i path: p [
	self add: #warning scene: i path: p message: msg
]

{ #category : 'running' }
MKSpecValidator >> validateFile: aPath [
	| ref d |
	ref := aPath asFileReference.
	ref exists ifFalse: [ ^ self error: 'spec file not found' scene: 0 path: aPath ].
	dir := ref parent fullName.
	d := [ STON fromString: ref contents ] on: Error do: [:e | ^ self error: 'not parseable JSON/STON: ', e messageText asString scene: 0 path: 'file' ].
	^ self validate: d
]

{ #category : 'running' }
MKSpecValidator >> validate: d [
	issues removeAll. seconds := 0. frames := 0. width := 1920. height := 1080. fps := 20.
	d isDictionary ifFalse: [ ^ self error: 'the file is not a JSON object' scene: 0 path: 'file' ].
	(d at: 'format' ifAbsent: [ nil ]) = 'mk-video-spec' ifFalse: [ self error: 'format must be "mk-video-spec"' scene: 0 path: 'format' ].
	((d at: 'version' ifAbsent: [ nil ]) = 1) ifFalse: [ self error: 'version must be 1' scene: 0 path: 'version' ].
	#('width' 'height' 'fps') do: [:k | | n |
		n := d at: k ifAbsent: [ k = 'width' ifTrue: [ 1920 ] ifFalse: [ k = 'height' ifTrue: [ 1080 ] ifFalse: [ 20 ] ] ].
		(n isInteger and: [ n > 0 ]) ifFalse: [ self error: k, ' must be a positive integer' scene: 0 path: k ].
		(n isInteger and: [ n > 0 ]) ifTrue: [ k = 'width' ifTrue: [ width := n ]. k = 'height' ifTrue: [ height := n ]. k = 'fps' ifTrue: [ fps := n ] ] ].
	(d keys difference: #('format' 'version' 'title' 'layout' 'positions' 'pinned' 'output' 'width' 'height' 'fps' 'model' 'scenes')) do: [:k | self warn: 'unknown file key' scene: 0 path: k ].
	#('output' 'positions' 'pinned') do: [:k | (d includesKey: k) ifTrue: [ ((d at: k) isString and: [ (d at: k) notEmpty ]) ifFalse: [ self error: 'path must be non-empty text' scene: 0 path: k ] ] ].
	(d includesKey: 'model') ifTrue: [ [ MKErdModel fromDictionary: (d at: 'model') ] on: Error do: [:e | self error: 'invalid model: ', e messageText asString scene: 0 path: 'model' ] ].
	(d at: 'output' ifAbsent: [ nil ]) isString ifFalse: [ self warn: 'no output path: the video goes to erd_video.mp4' scene: 0 path: 'output' ].
	hasModel := d includesKey: 'model'.
	(self isList: (d at: 'scenes' ifAbsent: [ nil ])) ifFalse: [ ^ self error: 'scenes must be a list' scene: 0 path: 'scenes' ].
	(d at: 'scenes') isEmpty ifTrue: [ ^ self error: 'scenes is empty: nothing to render' scene: 0 path: 'scenes' ].
	(d at: 'scenes') doWithIndex: [:sc :i | [ self checkScene: sc index: i ] on: Error do: [:e | self error: 'invalid value: ', e messageText asString scene: i path: 'scene' ] ].
	frames := (seconds * fps) rounded
]

{ #category : 'running' }
MKSpecValidator >> checkScene: sc index: i [
	| kind sch known tmpl |
	sc isDictionary ifFalse: [ ^ self error: 'a scene must be an object' scene: i path: 'scene' ].
	kind := sc at: 'kind' ifAbsent: [ ^ self error: 'missing "kind"' scene: i path: 'kind' ].
	kind isString ifFalse: [ ^ self error: 'kind must be text, one of the known scene kinds' scene: i path: 'kind' ].
	sch := self class schema at: kind ifAbsent: [ ^ self error: 'unknown kind ', kind printString, '; known: ', (self class schema keys asSortedCollection inject: '' into: [:a :k | a isEmpty ifTrue: [ k ] ifFalse: [ a, ', ', k ] ]) scene: i path: 'kind' ].
	known := self class commonKeys, sch first, sch last.
	sc keysDo: [:k | (known includes: k) ifFalse: [ self warn: 'unknown key ', k printString, ' (not used by ', kind, '; known: ', (known inject: '' into: [:a :x | a isEmpty ifTrue: [ x ] ifFalse: [ a, ', ', x ] ]), ')' scene: i path: k ] ].
	sch first do: [:k | (sc includesKey: k) ifFalse: [ self error: kind, ' needs "', k, '"' scene: i path: k ] ].
	(kind beginsWith: 'erd') ifTrue: [ hasModel ifFalse: [ self error: kind, ' needs a "model" in the spec' scene: i path: 'kind' ] ].
	[ self checkCommon: sc index: i ] on: Error do: [:e | self error: 'invalid common field: ', e messageText asString scene: i path: 'scene' ].
	self checkNumbers: sc index: i.
	#('text' 'subtitle') do: [:k | (sc includesKey: k) ifTrue: [ (sc at: k) isString ifFalse: [ self error: 'must be text' scene: i path: k ] ifTrue: [ self checkText: (sc at: k) size: 44 scene: i path: k ] ] ].
	(kind = 'codeTour' or: [ kind = 'terminal' ]) ifTrue: [ self checkSource: sc index: i ].
	kind = 'codeTour' ifTrue: [ self checkTour: sc index: i ].
	(sc includesKey: 'ref') ifTrue: [ self checkRef: (sc at: 'ref') index: i ].
	kind = 'diff' ifTrue: [ self checkDiff: sc index: i ].
	kind = 'flow' ifTrue: [ self checkFlow: sc index: i ].
	kind = 'tree' ifTrue: [ self checkTree: sc index: i ].
	kind = 'table' ifTrue: [ self checkTable: sc index: i ].
	kind = 'terminal' ifTrue: [ self checkTerminal: sc index: i ].
	(kind beginsWith: 'erd') ifTrue: [ self checkErd: sc index: i ].
	self addDuration: sc index: i
]

{ #category : 'checks' }
MKSpecValidator >> addDuration: sc index: i [
	| t s |
	(self errors anySatisfy: [:e | e second = i ]) ifTrue: [ ^ self ].
	t := [ (MKSceneTemplate forKind: (sc at: 'kind') asSymbol) spec: (MKVideoSpec new sourceDir: dir; yourself) scene: sc ] on: Error do: [:e | nil ].
	t isNil ifTrue: [ ^ self ].
	s := [ t plannedSeconds ] on: Error do: [:e | (sc at: 'seconds' ifAbsent: [ 5 ]) ].
	seconds := seconds + s.
	sceneFrames add: (sc at: 'kind') -> ((s * fps) rounded).
	(sc at: 'seconds' ifAbsent: [ nil ]) ifNotNil: [:given | | auto |
		(given isNumber and: [ (sc at: 'kind') = 'codeTour' ]) ifTrue: [
			auto := [ t tourPlannedSeconds ] on: Error do: [:e | nil ].
			(auto notNil and: [ given < auto ]) ifTrue: [ self warn: 'seconds ', given printString, ' is shorter than the steps need (', (auto roundTo: 0.1) printString, ' s): the end of the scene is cut' scene: i path: 'seconds' ] ] ].
	s > 90 ifTrue: [ self warn: 'long scene: ', (s roundTo: 1) printString, ' s (split it?)' scene: i path: 'seconds' ]
]

{ #category : 'checks' }
MKSpecValidator >> checkCommon: sc index: i [
	(sc at: 'seconds' ifAbsent: [ 1 ]) isNumber ifFalse: [ self error: 'seconds must be a number' scene: i path: 'seconds' ] ifTrue: [ (sc at: 'seconds' ifAbsent: [ 1 ]) > 0 ifFalse: [ self error: 'seconds must be greater than 0' scene: i path: 'seconds' ] ].
	#('heading' 'caption') do: [:k | (sc includesKey: k) ifTrue: [ (sc at: k) isString ifFalse: [ self error: k, ' must be text' scene: i path: k ] ifTrue: [ self checkText: (sc at: k) size: (k = 'heading' ifTrue: [ 52 ] ifFalse: [ 40 ]) scene: i path: k ] ] ].
	(sc includesKey: 'captionY') ifTrue: [ ((sc at: 'captionY') isNumber and: [ (sc at: 'captionY') between: 0 and: height ]) ifFalse: [ self error: 'captionY must be a number inside the frame (0..', height printString, ')' scene: i path: 'captionY' ] ].
	(self isList: (sc at: 'texts' ifAbsent: [ #() ])) ifFalse: [ ^ self error: 'texts must be a list' scene: i path: 'texts' ].
	(sc at: 'texts' ifAbsent: [ #() ]) doWithIndex: [:t :j | | p |
		p := 'texts[', j printString, ']'.
		t isDictionary ifFalse: [ self error: 'must be an object with "text"' scene: i path: p ] ifTrue: [
			(t at: 'text' ifAbsent: [ nil ]) isString ifFalse: [ self error: 'needs "text" (a string)' scene: i path: p ] ifTrue: [ self checkText: (t at: 'text') size: (t at: 'size' ifAbsent: [ 44 ]) scene: i path: p ].
			(t at: 'size' ifAbsent: [ 44 ]) isNumber ifFalse: [ self error: 'size must be a number' scene: i path: p, '.size' ].
			(t includesKey: 'color') ifTrue: [ self checkColour: (t at: 'color') scene: i path: p, '.color' ].
			(t includesKey: 'at') ifTrue: [ self checkPoint: (t at: 'at') scene: i path: p, '.at' ].
			(t at: 'from' ifAbsent: [ 0 ]) isNumber ifFalse: [ self error: 'from must be a number (seconds)' scene: i path: p, '.from' ] ] ].
	(self isList: (sc at: 'captions' ifAbsent: [ #() ])) ifFalse: [ ^ self error: 'captions must be a list' scene: i path: 'captions' ].
	(sc at: 'captions' ifAbsent: [ #() ]) doWithIndex: [:c :j | | p |
		p := 'captions[', j printString, ']'.
		c isDictionary ifFalse: [ self error: 'must be an object with "text"' scene: i path: p ] ifTrue: [
			(c at: 'text' ifAbsent: [ nil ]) isString ifFalse: [ self error: 'needs "text" (a string)' scene: i path: p ] ifTrue: [ self checkText: (c at: 'text') size: (c at: 'size' ifAbsent: [ 34 ]) scene: i path: p ].
			(c includesKey: 'at') ifTrue: [ self checkPoint: (c at: 'at') scene: i path: p, '.at' ].
			(c at: 'from' ifAbsent: [ 0 ]) isNumber ifFalse: [ self error: 'from must be a number (seconds)' scene: i path: p, '.from' ].
			(c at: 'to' ifAbsent: [ nil ]) ifNotNil: [:t1 | ((t1 isNumber) and: [ t1 > (c at: 'from' ifAbsent: [ 0 ]) ]) ifFalse: [ self error: 'to must be a number after from' scene: i path: p, '.to' ] ] ] ].
	(self isList: (sc at: 'chips' ifAbsent: [ #() ])) ifFalse: [ ^ self error: 'chips must be a list' scene: i path: 'chips' ].
	(sc at: 'chips' ifAbsent: [ #() ]) doWithIndex: [:c :j | | p |
		p := 'chips[', j printString, ']'.
		c isDictionary ifFalse: [ self error: 'must be an object with "text"' scene: i path: p ] ifTrue: [
			(c at: 'text' ifAbsent: [ nil ]) isString ifFalse: [ self error: 'needs "text" (a string)' scene: i path: p ] ifTrue: [ self checkText: (c at: 'text') size: (c at: 'size' ifAbsent: [ 40 ]) scene: i path: p ].
			(c includesKey: 'at') ifTrue: [ self checkPoint: (c at: 'at') scene: i path: p, '.at' ].
			(c at: 'from' ifAbsent: [ 0 ]) isNumber ifFalse: [ self error: 'from must be a number (seconds)' scene: i path: p, '.from' ] ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkColour: c scene: i path: p [
	c isString ifFalse: [ ((self isList: c) and: [ c size = 3 and: [ c allSatisfy: [:n | n isNumber and: [ n between: 0 and: 1 ] ] ] ]) ifFalse: [ ^ self error: 'colour must be a known name or [r,g,b] in 0..1' scene: i path: p ] ].
	[ MKTitleTemplate new colorNamed: c ] on: Error do: [:e | self error: (e messageText asString) scene: i path: p ]
]

{ #category : 'checks' }
MKSpecValidator >> checkPoint: pt scene: i path: p [
	((pt isCollection and: [ pt isString not and: [ pt size = 2 and: [ pt allSatisfy: [:n | n isNumber ] ] ] ])) ifFalse: [ ^ self error: 'must be [x, y] (two numbers)' scene: i path: p ].
	((pt first between: 0 and: width) and: [ pt last between: 0 and: height ]) ifFalse: [ self warn: 'point ', pt asArray printString, ' is outside the ', width printString, 'x', height printString, ' frame' scene: i path: p ]
]

{ #category : 'checks' }
MKSpecValidator >> checkText: aString size: px scene: i path: p [
	| w |
	aString isEmpty ifTrue: [ ^ self warn: 'empty text' scene: i path: p ].
	(px isNumber and: [ px > 0 ]) ifFalse: [ ^ self error: 'font size must be positive' scene: i path: p ].
	w := aString size * px * 0.55.
	w > (width - 40) ifTrue: [ self warn: 'text is about ', w rounded printString, ' px wide at size ', px printString, ' and may leave the ', width printString, ' px frame (shorten it or make it smaller)' scene: i path: p ].
	(aString anySatisfy: [:c | c asInteger between: 16r202A and: 16r202E ]) ifTrue: [ self warn: 'contains invisible RTL/LTR control characters: the order on screen may differ from the order you typed' scene: i path: p ].
	((aString anySatisfy: [:c | c asInteger between: 16r600 and: 16r6FF ]) and: [ aString anySatisfy: [:c | c isLetter and: [ c asInteger < 128 ] ] ]) ifTrue: [ (aString findTokens: ' ') size > 12 ifTrue: [ self warn: 'long text that mixes Arabic and Latin: check the word order on screen (RTL runs reorder around Latin words)' scene: i path: p ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkSource: sc index: i [
	| t lines kind |
	kind := sc at: 'kind'.
	((sc includesKey: 'code') and: [ sc includesKey: 'file' ]) ifTrue: [ self warn: 'both code and file are set; code wins' scene: i path: 'file' ].
	(sc includesKey: 'file') ifTrue: [ (sc at: 'file') isString ifFalse: [ ^ self error: 'file must be a path string' scene: i path: 'file' ] ].
	(sc includesKey: 'code') ifTrue: [ ((self isList: (sc at: 'code')) and: [ (sc at: 'code') allSatisfy: [:x | x isString ] ]) ifFalse: [ ^ self error: 'code must be a list of strings' scene: i path: 'code' ] ].
	((sc includesKey: 'file') or: [ sc includesKey: 'code' ]) ifFalse: [ ^ self error: kind, ' needs "file" or "code"' scene: i path: 'file' ].
	(sc includesKey: 'file') ifTrue: [ ((MKVideoSpec new sourceDir: dir; yourself) resolvePath: (sc at: 'file')) asFileReference exists ifFalse: [ ^ self error: 'file not found: ', (sc at: 'file') printString, ' (relative to the spec folder ', dir, ')' scene: i path: 'file' ] ].
	t := MKCodeTourTemplate spec: (MKVideoSpec new sourceDir: dir; yourself) scene: sc.
	lines := [ t sourceLines ] on: Error do: [:e | ^ self error: e messageText asString scene: i path: 'from/until' ].
	lines isEmpty ifTrue: [ ^ self error: 'the selected source is empty' scene: i path: 'from/until' ].
	lines size > 40 ifTrue: [ self warn: lines size printString, ' lines in one scene: at the default size they do not all fit on screen' scene: i path: 'from/until' ].
	(lines anySatisfy: [:l | l anySatisfy: [:c | c asInteger between: 16r600 and: 16r6FF ] ]) ifTrue: [ self warn: 'Arabic letters inside the code/terminal lines: the monospace font may not have the glyphs' scene: i path: 'code' ].
	(sc includesKey: 'at') ifTrue: [ self checkPoint: (sc at: 'at') scene: i path: 'at' ].
	^ lines
]

{ #category : 'checks' }
MKSpecValidator >> sourceOf: sc index: i [
	^ [ (MKCodeTourTemplate spec: (MKVideoSpec new sourceDir: dir; yourself) scene: sc) sourceLines ] on: Error do: [:e | nil ]
]

{ #category : 'checks' }
MKSpecValidator >> checkTour: sc index: i [
	| lines t steps |
	lines := self sourceOf: sc index: i.
	lines isNil ifTrue: [ ^ self ].
	t := MKCodeTourTemplate spec: (MKVideoSpec new sourceDir: dir; yourself) scene: sc.
	steps := sc at: 'steps' ifAbsent: [ #() ].
	(self isList: steps) ifFalse: [ ^ self error: 'steps must be a list' scene: i path: 'steps' ].
	steps isEmpty ifTrue: [ self warn: 'no steps: the code is typed and nothing is explained' scene: i path: 'steps' ].
	steps doWithIndex: [:st :j | | p |
		p := 'steps[', j printString, ']'.
		st isDictionary ifFalse: [ self error: 'a step must be an object' scene: i path: p ] ifTrue: [ self checkStep: st tour: t lines: lines scene: i path: p ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkStep: st tour: t lines: lines scene: i path: p [
	| ref |
	#('gap' 'back') do: [:k | (st includesKey: k) ifTrue: [ ((st at: k) isNumber and: [ (st at: k) >= 0 ]) ifFalse: [ self error: 'must be non-negative seconds' scene: i path: p, '.', k ] ] ].
	(st includesKey: 'squiggle') ifTrue: [ | q |
		q := st at: 'squiggle'.
		q isDictionary ifFalse: [ ^ self error: 'squiggle must be an object with line, token, message' scene: i path: p, '.squiggle' ].
		#('line' 'token' 'message') do: [:k | (q includesKey: k) ifFalse: [ self error: 'squiggle needs "', k, '"' scene: i path: p, '.squiggle' ] ].
		(q includesKey: 'for') ifTrue: [ ((q at: 'for') isNumber and: [ (q at: 'for') > 0 ]) ifFalse: [ self error: 'for must be positive seconds' scene: i path: p, '.squiggle.for' ] ].
		(q includesKey: 'message') ifTrue: [ (q at: 'message') isString ifFalse: [ self error: 'message must be text' scene: i path: p, '.squiggle.message' ] ].
		(q includesKey: 'line') ifTrue: [ ref := [ t lineRef: (q at: 'line') in: lines ] on: Error do: [:e | self error: e messageText asString scene: i path: p, '.squiggle.line'. nil ].
			(ref notNil and: [ (ref between: 1 and: lines size) not ]) ifTrue: [ self error: 'line number outside selected source' scene: i path: p, '.squiggle.line' ].
			(ref notNil and: [ (q includesKey: 'token') and: [ ref between: 1 and: lines size ] ]) ifTrue: [ ((lines at: ref) includesSubstring: (q at: 'token')) ifFalse: [ self error: 'token ', (q at: 'token') printString, ' is not in line ', ref printString, ': ', (lines at: ref) trimBoth printString scene: i path: p, '.squiggle.token' ] ] ].
		^ self ].
	(st includesKey: 'panel') ifTrue: [ ((st at: 'panel') isCollection and: [ (st at: 'panel') isString not and: [ (st at: 'panel') allSatisfy: [:x | x isString ] ] ]) ifFalse: [ self error: 'panel must be a list of text lines' scene: i path: p, '.panel' ] ifTrue: [ (st at: 'panel') do: [:x | self checkText: x size: 30 scene: i path: p, '.panel' ] ]. ^ self ].
	(st includesKey: 'lines') ifTrue: [ [ (t selection: (st at: 'lines') in: lines) do: [:n | (n between: 1 and: lines size) ifFalse: [ self error: 'line ', n printString, ' does not exist (the code has ', lines size printString, ' lines)' scene: i path: p, '.lines' ] ] ] on: Error do: [:e | self error: e messageText asString scene: i path: p, '.lines' ] ].
	(st at: 'hold' ifAbsent: [ 1 ]) isNumber ifFalse: [ self error: 'hold must be a number (seconds)' scene: i path: p, '.hold' ] ifTrue: [ (st at: 'hold' ifAbsent: [ 1 ]) < 0 ifTrue: [ self error: 'hold cannot be negative' scene: i path: p, '.hold' ]. (st at: 'hold' ifAbsent: [ 1 ]) > 30 ifTrue: [ self warn: 'hold of ', (st at: 'hold') printString, ' s is very long' scene: i path: p, '.hold' ] ].
	(st includesKey: 'say') ifTrue: [ (st at: 'say') isString ifFalse: [ self error: 'say must be text' scene: i path: p, '.say' ] ifTrue: [ self checkText: (st at: 'say') size: 34 scene: i path: p, '.say' ] ].
	(st includesKey: 'marks') ifTrue: [ (st at: 'marks') do: [:mk | (mk isCollection and: [ mk size = 2 ]) ifFalse: [ self error: 'a mark is [line, token]' scene: i path: p, '.marks' ] ifTrue: [ ref := [ t lineRef: (mk at: 1) in: lines ] on: Error do: [:e | self error: e messageText asString scene: i path: p, '.marks'. nil ]. (ref notNil and: [ (ref between: 1 and: lines size) and: [ ((lines at: ref) includesSubstring: (mk at: 2)) not ] ]) ifTrue: [ self error: 'mark token ', (mk at: 2) printString, ' is not in line ', ref printString scene: i path: p, '.marks' ] ] ] ].
	(st includesKey: 'values') ifTrue: [ (st at: 'values') do: [:v | [ t lineRef: (v at: 1) in: lines ] on: Error do: [:e | self error: e messageText asString scene: i path: p, '.values' ] ] ].
	(st includesKey: 'array') ifTrue: [ | op |
		op := st at: 'array'.
		op isDictionary ifFalse: [ ^ self error: 'array must be an object (limit, bound, compare, swap, set, freeze)' scene: i path: p, '.array' ].
		(op includesKey: 'compare') ifTrue: [ | c |
			c := op at: 'compare'.
			(((self isList: c) and: [ c size = 2 ]) and: [ c allSatisfy: [:x | x isInteger and: [ x >= 0 ] ] ]) ifFalse: [ self error: 'compare must be [i, j] with 0-based indices' scene: i path: p, '.array.compare' ] ].
		(op includesKey: 'limit') ifTrue: [ ((op at: 'limit') isInteger and: [ (op at: 'limit') >= 1 ]) ifFalse: [ self error: 'limit must be a cell count of 1 or more' scene: i path: p, '.array.limit' ] ].
		(op includesKey: 'set') ifTrue: [ (self isList: (op at: 'set')) ifFalse: [ self error: 'set must be a list of values' scene: i path: p, '.array.set' ] ].
		(op includesKey: 'bound') ifTrue: [ (op at: 'bound') isString ifFalse: [ self error: 'bound must be text' scene: i path: p, '.array.bound' ] ].
		(op includesKey: 'keep') ifTrue: [ ((op at: 'keep') == true or: [ (op at: 'keep') == false ]) ifFalse: [ self error: 'keep must be true or false' scene: i path: p, '.array.keep' ] ] ].
	(st includesKey: 'ref') ifTrue: [ | op |
		op := st at: 'ref'.
		op isDictionary ifFalse: [ ^ self error: 'ref must be an object (tag, value, box, flash, note)' scene: i path: p, '.ref' ].
		(op includesKey: 'tag') ifTrue: [ (op at: 'tag') isString ifFalse: [ self error: 'ref.tag must be a name' scene: i path: p, '.ref.tag' ] ].
		(op includesKey: 'value') ifTrue: [ (op at: 'value') isNumber ifFalse: [ self error: 'ref.value must be a number' scene: i path: p, '.ref.value' ] ].
		(op includesKey: 'box') ifTrue: [ ((op at: 'box') isInteger and: [ (op at: 'box') >= 1 ]) ifFalse: [ self error: 'ref.box must be a box number of 1 or more' scene: i path: p, '.ref.box' ] ].
		(op includesKey: 'flash') ifTrue: [ ((op at: 'flash') isInteger and: [ (op at: 'flash') >= 1 ]) ifFalse: [ self error: 'ref.flash must be a box number of 1 or more' scene: i path: p, '.ref.flash' ] ].
		(op includesKey: 'note') ifTrue: [ (op at: 'note') isString ifFalse: [ self error: 'ref.note must be text' scene: i path: p, '.ref.note' ] ] ].
	(#('lines' 'say' 'hold' 'note' 'marks' 'values' 'squiggle' 'panel' 'back' 'gap' 'array' 'ref') includesAll: st keys) ifFalse: [ self warn: 'unknown step key in ', st keys asArray printString scene: i path: p ]
]

{ #category : 'checks' }
MKSpecValidator >> checkRef: rf index: i [
	"the reference track needs names, one box per name, and one value per box"
	| names boxes values |
	rf isDictionary ifFalse: [ ^ self error: 'ref must be an object (names, boxes, values, size, refAt, refFrom, tagAt, note)' scene: i path: 'ref' ].
	names := rf at: 'names' ifAbsent: [ nil ].
	(self isList: names) ifFalse: [ ^ self error: 'ref.names must be a non-empty list of variable names' scene: i path: 'ref.names' ] ifTrue: [
		(names notEmpty and: [ names allSatisfy: [:n | n isString ] ]) ifFalse: [ ^ self error: 'ref.names must be a non-empty list of variable names' scene: i path: 'ref.names' ] ].
	boxes := rf at: 'boxes' ifAbsent: [ nil ].
	boxes ifNil: [ boxes := (1 to: names size) asArray ].
	((self isList: boxes) and: [ boxes size = names size ]) ifFalse: [ ^ self error: 'ref.boxes needs one box number per name' scene: i path: 'ref.boxes' ].
	boxes do: [:b | ((b isInteger and: [ b >= 1 ]) and: [ b <= names size ]) ifFalse: [ ^ self error: 'ref.boxes entries are box numbers from 1 to the number of names' scene: i path: 'ref.boxes' ] ].
	values := rf at: 'values' ifAbsent: [ nil ].
	((self isList: values) and: [ values size = boxes max ]) ifFalse: [ ^ self error: 'ref.values needs one value per box' scene: i path: 'ref.values' ].
	(rf includesKey: 'tagAt') ifTrue: [
		(rf at: 'tagAt') isDictionary ifFalse: [ ^ self error: 'ref.tagAt maps a name to the second it appears' scene: i path: 'ref.tagAt' ].
		(rf at: 'tagAt') keysAndValuesDo: [:n :t |
			(names includes: n) ifFalse: [ self error: 'ref.tagAt names a variable that is not in ref.names: ', n printString scene: i path: 'ref.tagAt' ].
			(t isNumber and: [ t >= 0 ]) ifFalse: [ self error: 'ref.tagAt times are seconds from the scene start' scene: i path: 'ref.tagAt' ] ] ].
	(rf includesKey: 'note') ifTrue: [ (rf at: 'note') isString ifFalse: [ self error: 'ref.note must be text' scene: i path: 'ref.note' ] ].
	(rf includesKey: 'refAt') ifTrue: [ self checkPoint: (rf at: 'refAt') scene: i path: 'refAt' ]
]

{ #category : 'checks' }
MKSpecValidator >> checkDiff: sc index: i [
	#('old' 'new') do: [:k | | v |
		v := sc at: k ifAbsent: [ nil ].
		(self isList: v) ifFalse: [ self error: k, ' must be a non-empty list of code lines' scene: i path: k ] ifTrue: [ (v notEmpty and: [ v allSatisfy: [:l | l isString ] ]) ifFalse: [ self error: k, ' must be a non-empty list of code lines' scene: i path: k ] ] ].
	((sc at: 'old' ifAbsent: [ nil ]) notNil and: [ (sc at: 'new' ifAbsent: [ nil ]) notNil and: [ (sc at: 'old') asArray = (sc at: 'new') asArray ] ]) ifTrue: [ self warn: 'old and new are identical: nothing will change on screen' scene: i path: 'new' ].
	(sc includesKey: 'at') ifTrue: [ self checkPoint: (sc at: 'at') scene: i path: 'at' ]
]

{ #category : 'checks' }
MKSpecValidator >> checkFlow: sc index: i [
	(sc at: 'flows' ifAbsent: [ #() ]) doWithIndex: [:f :j | | p ids |
		p := 'flows[', j printString, ']'.
		f isDictionary ifFalse: [ self error: 'a flow is an object with nodes and edges' scene: i path: p ] ifTrue: [
			ids := (f at: 'nodes' ifAbsent: [ #() ]) collect: [:n | n first ].
			ids isEmpty ifTrue: [ self error: 'needs "nodes": [[id, label, shape], ...]' scene: i path: p ].
			(f at: 'edges' ifAbsent: [ #() ]) do: [:e | (e first: 2) do: [:id | (ids includes: id) ifFalse: [ self error: 'edge uses node id ', id printString, ' that is not in nodes' scene: i path: p, '.edges' ] ] ].
			(f at: 'walk' ifAbsent: [ #() ]) do: [:w | | id |
				(w isString or: [ w isDictionary ]) ifFalse: [ self error: 'a walk step is a node id or an object {node, say, badge, hold}' scene: i path: p, '.walk' ].
				id := w isString ifTrue: [ w ] ifFalse: [ w at: 'node' ifAbsent: [ nil ] ].
				(id isString and: [ ids includes: id ]) ifFalse: [ self error: 'walk uses node id ', id printString, ' that is not in nodes' scene: i path: p, '.walk' ] ].
			(f at: 'frames' ifAbsent: [ #() ]) do: [:fr | (fr at: 'nodes' ifAbsent: [ #() ]) do: [:id | (ids includes: id) ifFalse: [ self error: 'frame uses node id ', id printString, ' that is not in nodes' scene: i path: p, '.frames' ] ] ].
			(f at: 'positions' ifAbsent: [ nil ]) ifNotNil: [:ps |
				ps keysAndValuesDo: [:id :pt |
					(ids includes: id) ifFalse: [ self error: 'positions has node id ', id printString, ' that is not in nodes' scene: i path: p, '.positions' ].
					self checkPoint: pt scene: i path: p, '.positions.', id printString ] ].
			(f includesKey: 'at') ifTrue: [ self checkPoint: (f at: 'at') scene: i path: p, '.at' ] ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkTable: sc index: i [
	| rows w |
	rows := sc at: 'rows' ifAbsent: [ ^ self ].
	(rows isCollection and: [ rows notEmpty and: [ rows allSatisfy: [:r | r isCollection and: [ r isString not ] ] ] ]) ifFalse: [ ^ self error: 'rows must be a list of lists' scene: i path: 'rows' ].
	w := rows first size.
	rows doWithIndex: [:r :j | r size = w ifFalse: [ self error: 'row ', j printString, ' has ', r size printString, ' cells, the header has ', w printString scene: i path: 'rows' ] ].
	(sc at: 'highlight' ifAbsent: [ #() ]) do: [:h | ((h isCollection and: [ h size = 2 ]) and: [ (h first between: 1 and: rows size) and: [ h last between: 1 and: w ] ]) ifFalse: [ self error: 'highlight ', h asArray printString, ' is outside the table (', rows size printString, ' rows x ', w printString, ' columns, counted from 1)' scene: i path: 'highlight' ] ].
	((sc at: 'colW' ifAbsent: [ 440 ]) * w + ((sc at: 'at' ifAbsent: [ { 100. 0 } ]) first) > width) ifTrue: [ self warn: 'the table is wider than the frame: ', w printString, ' columns of ', (sc at: 'colW' ifAbsent: [ 440 ]) printString, ' px from x ', ((sc at: 'at' ifAbsent: [ { 100. 0 } ]) first) printString scene: i path: 'colW' ]
]

{ #category : 'checks' }
MKSpecValidator >> checkTerminal: sc index: i [
	(sc includesKey: 'at') ifTrue: [ self checkPoint: (sc at: 'at') scene: i path: 'at' ]
]

{ #category : 'reporting' }
MKSpecValidator >> report [
	| s |
	s := WriteStream on: String new.
	issues do: [:x | s nextPutAll: (x first = #error ifTrue: [ 'ERROR   ' ] ifFalse: [ 'warning ' ]); nextPutAll: (x second = 0 ifTrue: [ 'file     ' ] ifFalse: [ 'scene ', x second printString, '  ' ]); nextPutAll: x third; nextPutAll: ': '; nextPutAll: x fourth; nextPut: Character lf ].
	self isValid ifFalse: [ s nextPutAll: 'Duration/estimate below covers valid scenes only; invalid scenes are skipped.'; nextPut: Character lf ].
	s nextPutAll: self errors size printString, ' errors, ', self warnings size printString, ' warnings; video ', (seconds roundTo: 0.1) printString, ' s, ', frames printString, ' frames at ', fps printString, ' fps; estimated render time ', self estimatedRenderSeconds printString, ' s'.
	^ s contents
]

{ #category : 'checks' }
MKSpecValidator >> isList: v [
	^ v notNil and: [ v isCollection and: [ v isString not and: [ v isDictionary not ] ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkNumbers: sc index: i [
	#('size' 'cps' 'view' 'speed' 'colW' 'gap' 'diffDur' 'lineGap') do: [:k |
		(sc includesKey: k) ifTrue: [ ((sc at: k) isNumber and: [ (sc at: k) > 0 ]) ifFalse: [ self error: 'must be a positive number' scene: i path: k ] ] ].
	#('start' 'diffAt' 'yOffset') do: [:k |
		(sc includesKey: k) ifTrue: [ ((sc at: k) isNumber and: [ (sc at: k) >= 0 ]) ifFalse: [ self error: 'must be a non-negative number' scene: i path: k ] ] ].
	#('start' 'diffAt') do: [:k | ((sc at: k ifAbsent: [ 0 ]) isNumber and: [ (sc at: 'seconds' ifAbsent: [ nil ]) isNumber ]) ifTrue: [ (sc at: k ifAbsent: [ 0 ]) >= (sc at: 'seconds') ifTrue: [ self error: 'animation starts after the scene ends' scene: i path: k ] ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkErd: sc index: i [
	(sc includesKey: 'nodes') ifTrue: [ ((self isList: (sc at: 'nodes')) and: [ (sc at: 'nodes') allSatisfy: [:n | n isString ] ]) ifFalse: [ self error: 'nodes must be a list of names' scene: i path: 'nodes' ] ].
	(sc includesKey: 'moves') ifTrue: [ (self isList: (sc at: 'moves')) ifFalse: [ ^ self error: 'moves must be a list' scene: i path: 'moves' ].
		(sc at: 'moves') do: [:mv | mv isDictionary ifFalse: [ self error: 'move must be an object' scene: i path: 'moves' ] ifTrue: [ (mv at: 'node' ifAbsent: [ nil ]) isString ifFalse: [ self error: 'move needs node name' scene: i path: 'moves.node' ]. self checkPointVector: (mv at: 'by' ifAbsent: [ nil ]) scene: i path: 'moves.by' ] ] ]
]

{ #category : 'checks' }
MKSpecValidator >> checkPointVector: v scene: i path: p [
	((self isList: v) and: [ v size = 2 and: [ v allSatisfy: [:n | n isNumber ] ] ]) ifFalse: [ self error: 'must be two numbers' scene: i path: p ]
]

{ #category : 'checks' }
MKSpecValidator >> checkTree: sc index: i [
	| ids |
	ids := OrderedCollection new.
	(sc at: 'nodes' ifAbsent: [ #() ]) do: [:n | self collectTreeIds: n into: ids scene: i path: 'nodes' ].
	ids isEmpty ifTrue: [ ^ self error: 'needs "nodes": nested {id. label. children}' scene: i path: 'nodes' ].
	(sc at: 'groups' ifAbsent: [ #() ]) doWithIndex: [:g :j | | p |
		p := 'groups[', j printString, ']'.
		g isDictionary ifFalse: [ self error: 'a group is an object {ids. at}' scene: i path: p ] ifTrue: [
			(g at: 'ids' ifAbsent: [ #() ]) do: [:id | (ids includes: id) ifFalse: [ self error: 'group uses node id ', id printString, ' that is not in the tree' scene: i path: p ] ].
			(g at: 'at' ifAbsent: [ nil ]) isNumber ifFalse: [ self error: 'group needs "at" (seconds)' scene: i path: p ] ] ].
	(sc at: 'focus' ifAbsent: [ #() ]) do: [:id | (ids includes: id) ifFalse: [ self error: 'focus uses node id ', id printString, ' that is not in the tree' scene: i path: 'focus' ] ].
	(sc includesKey: 'at') ifTrue: [ self checkPoint: (sc at: 'at') scene: i path: 'at' ]
]

{ #category : 'checks' }
MKSpecValidator >> collectTreeIds: aNode into: ids scene: i path: p [
	aNode isCollection ifFalse: [ ^ self error: 'a tree node is {id. label. children}' scene: i path: p ].
	(aNode at: 1) isString ifFalse: [ ^ self error: 'a tree node needs an id string' scene: i path: p ].
	(aNode at: 2) isString ifFalse: [ ^ self error: 'a tree node needs a label string' scene: i path: p ].
	(ids includes: (aNode at: 1)) ifTrue: [ ^ self error: 'duplicate node id ', (aNode at: 1) printString scene: i path: p ].
	ids add: (aNode at: 1).
	aNode size > 2 ifTrue: [ (aNode at: 3) do: [:k | self collectTreeIds: k into: ids scene: i path: p ] ]
]
