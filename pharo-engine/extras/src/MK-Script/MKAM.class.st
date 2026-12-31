"
Scene collection for an Arabic video: registers text specs, addScene:draw:, title:sub:secs:, theme colours.
"
Class {
	#name : 'MKAM',
	#superclass : 'Object',
	#instVars : [
		'scenes',
		't0',
		'n',
		'caps'
	],
	#category : 'MK-Script',
	#package : 'MK-Script'
}

{ #category : 'operations' }
MKAM >> addScene: secs draw: aBlock [ | start ks cum tot | start := t0. t0 := t0 + secs. ks := OrderedCollection new. cum := OrderedCollection new. tot := 0. caps ifNotNil: [ caps do: [:s | tot := tot + s size. cum add: tot. ks add: (self spec: s size: 42 weight: 'Medium' rgb: self white width: 1500) ] ]. caps := nil. scenes add: (start -> ((Smalltalk globals at: #MKNScene) seconds: secs paint: [:c :nc :t | | tt | tt := t * secs. (Smalltalk globals at: #MKAMBg) value: c value: nc value: tt + start value: tt + start. aBlock value: c value: nc value: tt. ks isEmpty ifFalse: [ | i | i := (cum findFirst: [:e | e > (t * tot) ]) max: 1. (Smalltalk globals at: #MKAMCap) value: c value: nc value: t value: (ks at: i) ] ]))
]

{ #category : 'accessing' }
MKAM >> caps: arr [ caps := arr
]

{ #category : 'accessing' }
MKAM >> gold [ ^ #(0.910 0.765 0.416)
]

{ #category : 'initialization' }
MKAM >> init [ scenes := OrderedCollection new. t0 := 0. n := 0. Smalltalk globals at: #MKArSpecs ifAbsentPut: [ Dictionary new ]
]

{ #category : 'operations' }
MKAM >> list: head items: arr secs: x [ | h ks bgc cnt step rad sz | cnt := arr size. step := 140 min: (700 // (cnt max: 1)). rad := cnt > 5 ifTrue: [ 26 ] ifFalse: [ 34 ]. sz := cnt > 5 ifTrue: [ 44 ] ifFalse: [ 54 ]. h := self spec: head size: 70 weight: 'Semi-Bold' rgb: self gold width: 1500. ks := arr collect: [:s | self spec: s size: sz weight: 'Medium' rgb: self white width: 1400 ]. bgc := Color r: 0.04 g: 0.07 b: 0.14. self addScene: x draw: [:c :nc :tt | tt >= 0.5 ifTrue: [ nc ar: h rightX: 1710 y: 120 alpha: 1 on: c ]. ks doWithIndex: [:k :i | | y | y := step * (i - 1). tt >= (1.0 + ((x - 2) / (cnt + 1) * (i - 1))) ifTrue: [ nc circle: 1760@(300 + y + (sz / 2) + 5) radius: rad color: (Color fromHexString: 'E8C36A') on: c. nc circle: 1760@(300 + y + (sz / 2) + 5) radius: rad / 2 color: bgc on: c. nc ar: k rightX: 1690 y: 300 + y alpha: 1 on: c ] ] ]
]

{ #category : 'operations' }
MKAM >> quote: q by: s secs: x [ | a b | a := self spec: q size: (q size > 90 ifTrue: [ 46 ] ifFalse: [ 56 ]) weight: 'Medium' rgb: self white width: 1250. b := self spec: s size: 38 weight: 'Medium' rgb: #(0.55 0.62 0.75) width: 1250. self addScene: x draw: [:c :nc :tt | | ha hb h y0 | ha := nc arHeight: a. hb := nc arHeight: b. h := ha + hb + 150. y0 := (540 - (h / 2)) max: 60. tt >= 0.5 ifTrue: [ nc roundRect: (200@y0 corner: 1720@(y0 + h)) radius: 36 color: (Color r: 0.1 g: 0.16 b: 0.3) on: c. nc rect: (1690@(y0 + 30) corner: 1710@(y0 + h - 30)) color: (Color fromHexString: 'E8C36A') on: c. nc ar: a rightX: 1630 y: y0 + 50 alpha: 1 on: c. nc ar: b rightX: 1630 y: y0 + 50 + ha + 40 alpha: 1 on: c ] ]
]

{ #category : 'accessing' }
MKAM >> render: path [ (Smalltalk globals at: #MKNRenderTool) new render: (scenes collect: [:x | x value ]) asArray w: 1920 h: 1080 fps: 20 to: path
]

{ #category : 'operations' }
MKAM >> spec: txt size: px weight: w rgb: rgb width: wd [ | k | n := n + 1. k := #m asString, n printString. (Smalltalk globals at: #MKArSpecs) at: k put: { txt. 'Noto Kufi Arabic ', w, ' ', px printString, 'px'. rgb. wd }. ^ k
]

{ #category : 'operations' }
MKAM >> title: t sub: s secs: x [ | a b | a := self spec: t size: (t size <= 24 ifTrue: [ 110 ] ifFalse: [ t size <= 40 ifTrue: [ 90 ] ifFalse: [ 70 ] ]) weight: 'Semi-Bold' rgb: self gold width: 1500. b := self spec: s size: (s size > 60 ifTrue: [ 40 ] ifFalse: [ 50 ]) weight: 'Medium' rgb: self white width: 1400. self addScene: x draw: [:c :nc :tt | | ha hb y | ha := nc arHeight: a. hb := nc arHeight: b. y := (540 - ((ha + 40 + hb) / 2)) max: 100. tt >= 0.5 ifTrue: [ nc ar: a rightX: 1710 y: y alpha: 1 on: c. nc ar: b rightX: 1710 y: y + ha + 40 alpha: 1 on: c ] ]
]

{ #category : 'accessing' }
MKAM >> total: x [ Smalltalk globals at: #MKAMTotal put: x
]

{ #category : 'accessing' }
MKAM >> white [ ^ #(0.957 0.945 0.918)
]
