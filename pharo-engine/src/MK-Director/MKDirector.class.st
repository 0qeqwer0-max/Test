"
Scene abstraction layer: reads narration word timings and a brief, applies keyword and phrase rules and emits intents (point, nod, hop, props, gestures) to characters. Does not compute motion.
"
Class {
	#name : 'MKDirector',
	#superclass : 'Object',
	#instVars : [
		'words',
		'brief',
		'rules',
		'log',
		'lastCue',
		'props',
		'phrases'
	],
	#category : 'MK-Director',
	#package : 'MK-Director'
}

{ #category : 'instance creation' }
MKDirector class >> words: path brief: b [
	^ self new setWords: path brief: b
]

{ #category : 'accessing' }
MKDirector >> allowedProp: p [
	^ p isNil or: [ (brief at: 'props' ifAbsent: [ #() ]) includes: p ]
]

{ #category : 'operations' }
MKDirector >> buildProps [
	"staging: one prop per keyword hit, with a quiet gap per kind"
	props := OrderedCollection new.
	rules do: [:r | | p |
		p := r at: 'prop'.
		(p notNil and: [ self allowedProp: p ]) ifTrue: [
			(self hits: r) do: [:w | | t last |
				t := w first. last := lastCue at: p ifAbsent: [ -100 ].
				t - last >= ((r at: 'dur') + 5) ifTrue: [
					lastCue at: p put: t.
					props add: (MKProp kind: p at: ((brief at: 'slots') at: p) scale: ((brief at: 'scales' ifAbsent: [ Dictionary new ]) at: p ifAbsent: [ 1.0 ]) from: t - 0.1 to: t + (r at: 'dur')).
					log add: { t. 'prop'. p } ] ] ] ].
	^ props
]

{ #category : 'operations' }
MKDirector >> defaultRules [
	"Meaning -> visual. Keyword (substring of a narration word) -> prop and per-role reaction. This is the whole 'script to staging' table."
	^ { self rule: #('جنة') prop: 'paradise' dur: 7 reacts: (Dictionary new at: 'presenter' put: 'point'; yourself).
	self rule: #('نار') prop: 'fire' dur: 6 reacts: (Dictionary new at: 'reactor' put: 'flinch'; yourself).
	self rule: #('باطل' 'باطن') prop: 'scale' dur: 6 reacts: (Dictionary new at: 'reactor' put: 'hop'; yourself).
	self rule: #('عناد') prop: nil dur: 0 reacts: (Dictionary new at: 'reactor' put: 'cover'; yourself).
	self rule: #('أسئل') prop: 'questions' dur: 8 reacts: Dictionary new }
]

{ #category : 'operations' }
MKDirector >> direct: player role: r from: t0 to: t1 [
	"role reactions come from the rule table; phrase beats give the idle nods. Mood scales density."
	| dense |
	dense := (brief at: 'mood' ifAbsent: [ 'calm' ]) = 'calm' ifTrue: [ 2 ] ifFalse: [ 1 ].
	rules do: [:rule | | intent |
		intent := rule at: r ifAbsent: [ nil ].
		(intent notNil and: [ self allowedProp: (rule at: 'prop') ]) ifTrue: [
			(self hits: rule) do: [:w | (w first >= t0 and: [ w first <= t1 ]) ifTrue: [ self emit: intent for: player role: r at: w first + (r = 'reactor' ifTrue: [ 0.2 ] ifFalse: [ 0 ]) ] ] ] ].
	(self sentenceStartsIn: t0 to: t1) doWithIndex: [:w :i |
		(r = 'reactor' or: [ i \\ dense = 0 ]) ifTrue: [ self emit: 'nod' for: player role: r at: w first + (r = 'reactor' ifTrue: [ 0.25 ] ifFalse: [ 0 ]) ] ]
]

{ #category : 'operations' }
MKDirector >> directGestures: player role: r [
	| used |
	used := OrderedCollection new.
	self phraseRules do: [:ru |
		(ru at: 2) = r ifTrue: [
			phrases do: [:p | ((p last) includesSubstring: (ru at: 1)) ifTrue: [ | t hold |
				t := (p first max: 0) + (ru at: 4). hold := (((p at: 2) - t) - 0.3 max: 0.8) min: 3.2.
				((used anySatisfy: [:u | (u - t) abs < 1.0 ]) not and: [ t >= 0 ]) ifTrue: [
					used add: t.
					player gesture: (ru at: 3) at: t hold: hold.
					log add: { t. r. ru at: 3. (p last) first: ((p last size) min: 18) } ] ] ] ] ]
]

{ #category : 'operations' }
MKDirector >> directMeaning: player role: r [
	"only meaningful motion: point on the keyword for paradise, plus phrase gestures"
	r = 'presenter' ifTrue: [ rules do: [:ru | (ru at: 'prop') = 'paradise' ifTrue: [ (self hits: ru) do: [:w | self emit: 'point' for: player role: r at: w first ] ] ] ].
	self directGestures: player role: r
]

{ #category : 'operations' }
MKDirector >> emit: kind for: player role: r at: t [
	"only intent -> backend cue. No motion maths here."
	| k last |
	k := kind. last := lastCue at: player -> k ifAbsent: [ -100 ].
	t - last >= (self gapFor: k) ifFalse: [ ^ false ].
	lastCue at: player -> k put: t.
	k = 'point' ifTrue: [ player pointAt: t target: (brief at: 'pointDeg' ifAbsent: [ -117 ]) hold: 3 ].
	k = 'nod' ifTrue: [ player nodAt: t amp: (r = 'reactor' ifTrue: [ 7 ] ifFalse: [ 4 ]) ].
	k = 'hop' ifTrue: [ player hopAt: t height: (((brief at: 'mood' ifAbsent: [ 'calm' ]) = 'calm') ifTrue: [ 30 ] ifFalse: [ 45 ]) ].
	k = 'flinch' ifTrue: [ player cue: 'flinch' at: t params: (Dictionary new at: 'hold' put: 1.0; yourself) ].
	k = 'cover' ifTrue: [ player cue: 'cover' at: t params: (Dictionary new at: 'hold' put: 2.8; yourself) ].
	log add: { t. r. k }.
	^ true
]

{ #category : 'accessing' }
MKDirector >> gapFor: k [
	k = 'hop' ifTrue: [ ^ 4.0 ].
	k = 'point' ifTrue: [ ^ 6.0 ].
	(k = 'cover' or: [ k = 'flinch' ]) ifTrue: [ ^ 5.0 ].
	^ 0.9
]

{ #category : 'accessing' }
MKDirector >> hits: rule [
	"words that match the rule, in time order"
	^ words select: [:w | (rule at: 'match') anySatisfy: [:m | (w last) includesSubstring: m ] ]
]

{ #category : 'operations' }
MKDirector >> loadPhrases: path offset: off dur: dur [
	"true script phrases (start|end|text), shifted to scene time"
	^ ((path asFileReference contents lines select: [:l | l trimBoth notEmpty ]) collect: [:l | | f | f := l substrings: '|'. { (f first asNumber) - off. (f at: 2) asNumber - off. f at: 3 } ]) select: [:p | p first >= -0.5 and: [ p first < dur ] ]
]

{ #category : 'accessing' }
MKDirector >> log [
	^ log
]

{ #category : 'operations' }
MKDirector >> phraseRules [
	"meaning of the line -> gesture for each role. {match. role. gesture. delay}"
	^ { { 'أنا المسلم'. 'presenter'. 'chest'. 0.9 }.
	{ 'إلهًا عليمًا'. 'presenter'. 'open'. 0.6 }.
	{ 'حقًا وباطلًا'. 'presenter'. 'weighL'. 0.1 }.
	{ 'حقًا وباطلًا'. 'presenter'. 'weighR'. 1.3 }.
	{ 'يدخلون النار'. 'reactor'. 'recoil'. 0.9 }.
	{ 'لا يغفر'. 'presenter'. 'stop'. 0.2 }.
	{ 'لا يغفر'. 'reactor'. 'sorrow'. 0.6 }.
	{ 'الضلال'. 'presenter'. 'sorrow'. 0.1 }.
	{ 'عناد،'. 'reactor'. 'cover'. 0.1 }.
	{ 'تفريط'. 'reactor'. 'shrug'. 0.1 }.
	{ 'مهتدون'. 'reactor'. 'hips'. 1.6 }.
	{ 'اللااكتراثية'. 'presenter'. 'open'. 0.2 }.
	{ 'اللااكتراثية'. 'reactor'. 'shrug'. 0.4 }.
	{ 'العناد بعينه'. 'presenter'. 'stop'. 0.1 }.
	{ 'العناد بعينه'. 'reactor'. 'cross'. 0.3 }.
	{ 'لا تريد أن تُجيب أن تنظر'. 'reactor'. 'cross'. 0.2 }.
	{ 'الأسئلة الوجودية'. 'presenter'. 'open'. 0.2 }.
	{ 'الأسئلة الوجودية'. 'reactor'. 'scratch'. 0.5 }.
	{ 'من أين جئنا'. 'presenter'. 'plead'. 0.3 }.
	{ 'من أين جئنا'. 'reactor'. 'think'. 0.3 } }
]

{ #category : 'accessing' }
MKDirector >> props [
	^ props
]

{ #category : 'operations' }
MKDirector >> rule: match prop: p dur: d reacts: r [
	| x |
	x := Dictionary new. x at: 'match' put: match; at: 'prop' put: p; at: 'dur' put: d.
	r keysAndValuesDo: [:k :v | x at: k put: v ].
	^ x
]

{ #category : 'accessing' }
MKDirector >> rules [
	^ rules
]

{ #category : 'operations' }
MKDirector >> sentenceStartsIn: t0 to: t1 [
	| out prevEnd since |
	out := OrderedCollection new. prevEnd := nil. since := 0.
	(self wordsIn: t0 to: t1) do: [:w |
		since := since + 1.
		((prevEnd isNil or: [ w first - prevEnd > 0.35 ]) or: [ since >= 5 ]) ifTrue: [ out add: w. since := 0 ].
		prevEnd := w at: 2 ].
	^ out
]

{ #category : 'initialization' }
MKDirector >> setWords: path brief: b [
	| off dur |
	words := MKCharPlayer new loadWords: path. brief := b. log := OrderedCollection new. lastCue := Dictionary new.
	off := b at: 'offset' ifAbsent: [ 0 ]. dur := b at: 'duration' ifAbsent: [ 1000 ].
	words := (words collect: [:w | { w first - off. (w at: 2) - off. w last } ]) select: [:w | w first >= 0 and: [ w first <= dur ] ].
	rules := self defaultRules. props := OrderedCollection new.
	phrases := self loadPhrases: '/downloads/pharo/v5/cues.txt' offset: off dur: dur
]

{ #category : 'operations' }
MKDirector >> wordsIn: t0 to: t1 [
	^ words select: [:w | w first >= t0 and: [ w first <= t1 ] ]
]
