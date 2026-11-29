@class MKText Object
@c MKText
clean: s
	| bad |
	bad := Set withAll: { 16rFD3F. 16rFD3E. 34. 16r201C. 16r201D. 16rAB. 16rBB. 45. 16r2014. 46. 58 }.
	^ (s reject: [:ch | bad includes: ch asInteger ]) trimBoth
@c MKText
norm: s
	^ String streamContents: [:out | s do: [:ch | | v |
		v := ch asInteger.
		(v = 16r640 or: [ v between: 16r64B and: 16r652 ]) ifFalse: [
			(#(16r623 16r625 16r622) includes: v) ifTrue: [ v := 16r627 ].
			v = 16r629 ifTrue: [ v := 16r647 ].
			v = 16r649 ifTrue: [ v := 16r64A ].
			(v between: 16r621 and: 16r64A) ifTrue: [ out nextPut: (Character value: v) ] ] ] ]
@c MKText
endsPhrase: tok
	^ #(16r60C 16r61B 16r61F 44 33 46 59) includes: tok last asInteger
@class MKWords Object starts ends norms
@c MKWords
fromFile: path
	| w |
	w := self new.
	w load: path.
	^ w
@m MKWords
load: path
	starts := OrderedCollection new. ends := OrderedCollection new. norms := OrderedCollection new.
	path asFileReference contents lines do: [:ln | | f |
		f := ln substrings: '|'.
		f size >= 3 ifTrue: [
			starts add: f first asNumber. ends add: (f at: 2) asNumber.
			norms add: (MKText norm: (f at: 3)) ] ]
@m MKWords
starts
	^ starts
@m MKWords
norms
	^ norms
@class MKAlign Object
@c MKAlign
sim: a with: b
	a = b ifTrue: [ ^ 3 ].
	(a size >= 3 and: [ b size >= 3 ]) ifTrue: [
		(a first: 3) = (b first: 3) ifTrue: [ ^ 1 ].
		((a includesSubstring: b) or: [ b includesSubstring: a ]) ifTrue: [ ^ 1 ] ].
	^ -2
@c MKAlign
match: a with: b
	| n m w sc tr res i j |
	n := a size. m := b size. w := m + 1.
	sc := Array new: (n + 1) * w withAll: 0. tr := ByteArray new: (n + 1) * w.
	1 to: n do: [:r | sc at: (r * w) + 1 put: 0 - r. tr at: (r * w) + 1 put: 2 ].
	1 to: m do: [:q | sc at: q + 1 put: 0 - q. tr at: q + 1 put: 3 ].
	1 to: n do: [:r | 1 to: m do: [:q | | d u l best t |
		d := (sc at: ((r - 1) * w) + q) + (self sim: (a at: r) with: (b at: q)).
		u := (sc at: ((r - 1) * w) + q + 1) - 1.
		l := (sc at: (r * w) + q) - 1.
		best := d. t := 1.
		u > best ifTrue: [ best := u. t := 2 ].
		l > best ifTrue: [ best := l. t := 3 ].
		sc at: (r * w) + q + 1 put: best. tr at: (r * w) + q + 1 put: t ] ].
	res := Array new: n withAll: 0.
	i := n. j := m.
	[ i > 0 or: [ j > 0 ] ] whileTrue: [ | t |
		t := tr at: (i * w) + j + 1.
		t = 1 ifTrue: [ (self sim: (a at: i) with: (b at: j)) > 0 ifTrue: [ res at: i put: j ]. i := i - 1. j := j - 1 ]
			ifFalse: [ t = 2 ifTrue: [ i := i - 1 ] ifFalse: [ j := j - 1 ] ] ].
	^ res
@c MKAlign
times: a words: ww total: total
	| res n times |
	res := self match: a with: ww norms.
	n := a size.
	times := Array new: n withAll: nil.
	1 to: n do: [:i | (res at: i) > 0 ifTrue: [ times at: i put: (ww starts at: (res at: i)) ] ].
	1 to: n do: [:i | (times at: i) isNil ifTrue: [ | p q tp tq |
		p := i - 1. [ p > 0 and: [ (times at: p) isNil ] ] whileTrue: [ p := p - 1 ].
		q := i + 1. [ q <= n and: [ (times at: q) isNil ] ] whileTrue: [ q := q + 1 ].
		tp := p = 0 ifTrue: [ 0.0 ] ifFalse: [ times at: p ].
		tq := q > n ifTrue: [ total ] ifFalse: [ times at: q ].
		times at: i put: tp + ((tq - tp) * (i - p) / (q - p)) ] ].
	^ times
@class MKBackdrop Object
@c MKBackdrop
paint: c nc: nc ts: ts
	nc bg: (Color r: 0.04 g: 0.07 b: 0.14) on: c.
	0 to: 1920 by: 96 do: [:x | nc rect: (x@0 corner: (x+1)@1080) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c ].
	0 to: 1080 by: 96 do: [:y | nc rect: (0@y corner: 1920@(y+1)) color: (Color r: 0.1 g: 0.15 b: 0.27 alpha: 0.5) on: c ].
	1 to: 36 do: [:k | | px py |
		px := ((k * 211) + (ts * (8 + (k \\ 5)))) \\ 1920.
		py := 1080 - (((k * 97) + (ts * (14 + (k \\ 7)))) \\ 1080).
		nc circle: px@py radius: 2 + (k \\ 3) color: (Color r: 0.9 g: 0.76 b: 0.4 alpha: 0.35) on: c ].
	nc rect: (40@40 corner: 120@46) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
	nc rect: (40@40 corner: 46@120) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
	nc rect: (1800@1034 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
	nc rect: (1874@960 corner: 1880@1040) color: (Color r: 0.9 g: 0.76 b: 0.4) on: c.
	nc progressBar: ts / (Smalltalk globals at: #MKTotal) color: (Color r: 0.9 g: 0.76 b: 0.4) height: 8 on: c
@c MKBackdrop
caption: name c: c nc: nc
	| wd ht y0 |
	wd := nc arWidth: name. ht := nc arHeight: name. y0 := 880 min: (990 - ht - 8).
	nc roundRect: (((1920 - wd) / 2 - 28)@y0 corner: (((1920 + wd) / 2) + 28)@(y0 + ht + 8)) radius: 22 color: (Color r: 0 g: 0 b: 0 alpha: 0.6) on: c.
	nc arCentered: name y: y0 + 6 on: c
@class MKScene Object index fields num narr start dur caps tokens times
@m MKScene
index: i fields: f num: n narr: t
	index := i. fields := f. num := n. narr := t. caps := OrderedCollection new
@m MKScene
narr
	^ narr
@m MKScene
start
	^ start
@m MKScene
dur
	^ dur
@m MKScene
setStart: s
	start := s
@m MKScene
setDur: d
	dur := d
@m MKScene
tokens: t
	tokens := t
@m MKScene
tokens
	^ tokens
@m MKScene
times: t
	times := t
@m MKScene
key: s
	^ 's', index printString, s
@m MKScene
put: d key: k text: t size: sz weight: w color: hex width: wd
	| rgb |
	rgb := (1 to: 5 by: 2) collect: [:i | (Integer readFrom: (hex copyFrom: i to: i + 1) base: 16) / 255.0 ].
	d at: (self key: k) put: { MKText clean: t. 'Noto Kufi Arabic ', (w = 'Bold' ifTrue: [ 'Semi-Bold' ] ifFalse: [ w ]), ' ', sz printString, 'px'. rgb asArray. wd }
@m MKScene
registerCaptionsOn: d
	caps doWithIndex: [:cp :n | self put: d key: 'k', n printString text: (cp at: 3) size: 42 weight: 'Medium' color: 'F4F1EA' width: 1500 ]
@m MKScene
shown: k tt: tt
	^ tt >= (0.5 + (0.9 * k))
@m MKScene
ar: k x: x y: y c: c nc: nc
	nc ar: (self key: k) rightX: x y: y alpha: 1 on: c
@m MKScene
paintOn: c nc: nc t: t
	| tt |
	tt := t * dur.
	MKBackdrop paint: c nc: nc ts: tt + start.
	self paintBody: c nc: nc tt: tt.
	caps doWithIndex: [:cp :n |
		(t >= cp first and: [ t < (cp at: 2) ]) ifTrue: [ MKBackdrop caption: (self key: 'k', n printString) c: c nc: nc ] ]
@m MKScene
buildCaps
	| chunk cs |
	caps := OrderedCollection new. chunk := OrderedCollection new. cs := OrderedCollection new.
	tokens doWithIndex: [:tk :i |
		chunk add: i.
		((chunk size >= 6) or: [ chunk size >= 3 and: [ MKText endsPhrase: tk ] ]) ifTrue: [ cs add: chunk. chunk := OrderedCollection new ] ].
	chunk isEmpty ifFalse: [
		(chunk size < 2 and: [ cs notEmpty ]) ifTrue: [ cs last addAll: chunk ] ifFalse: [ cs add: chunk ] ].
	cs doWithIndex: [:ch :n | | a b txt |
		a := n = 1 ifTrue: [ 0 ] ifFalse: [ ((times at: ch first) - start) max: 0 ].
		b := n < cs size ifTrue: [ (times at: (cs at: n + 1) first) - start ] ifFalse: [ dur ].
		txt := ' ' join: (ch collect: [:i | tokens at: i ]).
		caps add: { (a / dur) min: 1. (b / dur) min: 1. txt } ]
@class MKTitleScene MKScene
@m MKTitleScene
registerOn: d
	self put: d key: 'a' text: (fields at: 1) size: 110 weight: 'Bold' color: 'E8C36A' width: 1500.
	self put: d key: 'b' text: (fields at: 2) size: 50 weight: 'Medium' color: 'F4F1EA' width: 1400
@m MKTitleScene
paintBody: c nc: nc tt: tt
	(self shown: 0 tt: tt) ifTrue: [ self ar: 'a' x: 1710 y: 360 c: c nc: nc. self ar: 'b' x: 1710 y: 640 c: c nc: nc ]
@class MKQuoteScene MKScene
@m MKQuoteScene
registerOn: d
	self put: d key: 'a' text: (fields at: 1) size: 64 weight: 'Bold' color: 'F4F1EA' width: 1250.
	self put: d key: 'b' text: (fields at: 2) size: 40 weight: 'Medium' color: 'E8C36A' width: 800
@m MKQuoteScene
paintBody: c nc: nc tt: tt
	(self shown: 0 tt: tt) ifTrue: [
		nc roundRect: (200@220 corner: 1720@760) radius: 36 color: (Color r: 0.1 g: 0.16 b: 0.3) on: c.
		nc rect: (1690@250 corner: 1710@730) color: (Color fromHexString: 'E8C36A') on: c.
		self ar: 'a' x: 1630 y: 300 c: c nc: nc. self ar: 'b' x: 1630 y: 660 c: c nc: nc ]
@class MKClaimScene MKScene
@m MKClaimScene
registerOn: d
	self put: d key: 'p1' text: 'الادعاء' size: 44 weight: 'Bold' color: 'FF6B6B' width: 500.
	self put: d key: 'p2' text: 'الحقيقة' size: 44 weight: 'Bold' color: '4FD1C5' width: 500.
	self put: d key: 'c' text: (fields at: 1) size: 58 weight: 'Bold' color: 'F4F1EA' width: 620.
	self put: d key: 'd' text: (fields at: 2) size: 50 weight: 'Medium' color: 'F4F1EA' width: 620
@m MKClaimScene
paintBody: c nc: nc tt: tt
	(self shown: 0 tt: tt) ifTrue: [
		nc roundRect: (1000@230 corner: 1730@760) radius: 32 color: (Color r: 0.2 g: 0.1 b: 0.14) on: c.
		self ar: 'p1' x: 1690 y: 260 c: c nc: nc. self ar: 'c' x: 1690 y: 380 c: c nc: nc ].
	(self shown: 1 tt: tt) ifTrue: [
		nc roundRect: (190@230 corner: 920@760) radius: 32 color: (Color r: 0.06 g: 0.2 b: 0.24) on: c.
		self ar: 'p2' x: 880 y: 260 c: c nc: nc. self ar: 'd' x: 880 y: 380 c: c nc: nc ]
@class MKListScene MKScene
@m MKListScene
items
	^ (fields at: 2) substrings: ';'
@m MKListScene
registerOn: d
	self put: d key: 'a' text: (fields at: 1) size: 84 weight: 'Bold' color: 'E8C36A' width: 1500.
	self items doWithIndex: [:it :k |
		self put: d key: 'r', (k - 1) printString text: it size: 54 weight: 'Medium' color: 'F4F1EA' width: 1250.
		num ifTrue: [ self put: d key: 'n', (k - 1) printString text: ((k printString) collect: [:ch | Character value: 16r660 + ch digitValue ]) size: 44 weight: 'Bold' color: '0B1224' width: 60 ] ]
@m MKListScene
paintBody: c nc: nc tt: tt
	(self shown: 0 tt: tt) ifTrue: [ self ar: 'a' x: 1710 y: 150 c: c nc: nc ].
	self items doWithIndex: [:it :k | | y j |
		j := k - 1. y := 360 + (j * 140).
		(self shown: k tt: tt) ifTrue: [
			nc circle: 1760@(y + 45) radius: 34 color: (Color fromHexString: 'E8C36A') on: c.
			num
				ifTrue: [ self ar: 'n', j printString x: 1760 + (((nc arWidth: (self key: 'n', j printString)) - 20) // 2) y: y + 6 c: c nc: nc ]
				ifFalse: [ nc circle: 1760@(y + 45) radius: 16 color: (Color r: 0.04 g: 0.07 b: 0.14) on: c ].
			self ar: 'r', j printString x: 1690 y: y c: c nc: nc ] ]
@class MKScript Object
@c MKScript
parse: path
	| out |
	out := OrderedCollection new.
	path asFileReference contents lines do: [:ln | ln isEmpty ifFalse: [ | f cls |
		f := ln substrings: '|'.
		cls := Smalltalk globals at: ('MK', f first capitalized, 'Scene') asSymbol.
		out add: (cls new index: out size fields: (f allButFirst: 3) asArray num: (f at: 2) = '1' narr: (f at: 3)) ] ].
	^ out
@class MKBuilder Object
@c MKBuilder
build: sp words: wp total: total
	| scenes ww all first times d out |
	Smalltalk globals at: #MKTotal put: total.
	scenes := MKScript parse: sp. ww := MKWords fromFile: wp.
	all := OrderedCollection new. first := OrderedCollection new.
	scenes do: [:s | | tk |
		tk := OrderedCollection new.
		(s narr substrings: ' ') do: [:x | | cl | cl := MKText clean: x. (MKText norm: cl) isEmpty ifFalse: [ tk add: cl ] ].
		first add: all size + 1.
		tk do: [:x | all add: (MKText norm: x) ].
		s tokens: tk ].
	times := MKAlign times: all words: ww total: total.
	scenes doWithIndex: [:s :i |
		s setStart: (i = 1 ifTrue: [ 0.0 ] ifFalse: [ ((times at: (first at: i)) max: (scenes at: i - 1) start + 1.0) min: total - ((scenes size - i + 1) * 1.0) ]) ].
	scenes doWithIndex: [:s :i | | f |
		s setDur: (i < scenes size ifTrue: [ (scenes at: i + 1) start ] ifFalse: [ total ]) - s start.
		f := first at: i.
		s times: (times copyFrom: f to: f + s tokens size - 1).
		s buildCaps ].
	d := Dictionary new.
	scenes do: [:s | s registerOn: d. s registerCaptionsOn: d ].
	Smalltalk globals at: #MKArSpecs put: d.
	out := OrderedCollection new.
	scenes do: [:s | out add: (s start -> ((Smalltalk globals at: #MKNScene) seconds: s dur paint: [:c :nc :t | s paintOn: c nc: nc t: t ])) ].
	Smalltalk globals at: #MKScenes put: out.
	Smalltalk globals at: #MKSceneObjs put: scenes.
	^ scenes
