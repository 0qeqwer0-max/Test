"Build step (maintainers): loads the pre-Tonel sources, assigns packages, class comments and method protocols, and writes src/ in Tonel format.
Run:  MK_ROOT=/downloads/pharo MK_OUT=/downloads/pharo/mk-repo/src ./run.sh mk-repo/scripts/export_tonel.st"
[ | root out meta proto ensure |
root := OSEnvironment current at: 'MK_ROOT' ifAbsent: [ '/downloads/pharo' ].
out := (OSEnvironment current at: 'MK_OUT' ifAbsent: [ '/downloads/pharo/mk-repo/src' ]) asFileReference.
Smalltalk compiler evaluate: (root, '/mk-repo/scripts/load_sources.st') asFileReference contents.
Smalltalk compiler evaluate: (root, '/mk-repo/scripts/metadata.st') asFileReference contents.
meta := Smalltalk globals at: #MKMeta.
"protocol heuristic (documented in ARCHITECTURE.md): constructors, initialization, testing, accessing, rate functions, drawing, animation, building, operations"
proto := [:cls :sel | | src isMeta |
	isMeta := cls isMeta. src := (cls >> sel) sourceCode.
	(isMeta and: [ (src includesSubstring: 'self new') or: [ src includesSubstring: 'super new' ] ]) ifTrue: [ 'instance creation' ] ifFalse: [
	(sel beginsWith: 'is') & (sel size > 2) & (sel includes: $:) not ifTrue: [ 'testing' ] ifFalse: [
	(sel beginsWith: 'init') | (sel = 'setUp') | (sel beginsWith: 'set') ifTrue: [ 'initialization' ] ifFalse: [
	cls instanceSide name = #MKRate ifTrue: [ 'rate functions' ] ifFalse: [
	(sel beginsWith: 'draw') | (sel beginsWith: 'paint') | (sel beginsWith: 'overlay') ifTrue: [ 'drawing' ] ifFalse: [
	(sel beginsWith: 'apply') ifTrue: [ 'animation' ] ifFalse: [
	(isMeta not and: [ sel numArgs <= 1 and: [ src size < 160 ] ]) ifTrue: [ 'accessing' ] ifFalse: [
	isMeta ifTrue: [ 'building' ] ifFalse: [ 'operations' ] ] ] ] ] ] ] ] ].
(meta keys sorted) do: [:n | | cls info pkg |
	cls := Smalltalk globals at: n ifAbsent: [ nil ].
	cls isNil ifTrue: [ Stdio stdout nextPutAll: 'MISSING ', n; lf ] ifFalse: [
		info := meta at: n.
		pkg := PackageOrganizer default ensurePackage: info first.
		pkg addClass: cls.
		cls comment: info last.
		{ cls. cls class } do: [:c | c selectors do: [:s | (c >> s) protocol: (proto value: c value: s) ] ] ] ].
"classes loaded but not mapped"
(Smalltalk globals allClasses select: [:c | (c name beginsWith: 'MK') and: [ (meta includesKey: c name) not ] ]) do: [:c | Stdio stdout nextPutAll: 'UNMAPPED ', c name; lf ].
out ensureCreateDirectory.
(meta values collect: [:i | i first ]) asSet sorted do: [:pn | | snap |
	snap := (MCPackage named: pn) snapshot.
	(TonelWriter on: out) writeSnapshot: snap.
	Stdio stdout nextPutAll: 'WROTE ', pn, ' ', snap definitions size printString; lf ].
Stdio stdout flush ] on: Error do: [:e | Stdio stdout nextPutAll: 'ERR ', e messageText printString; lf; nextPutAll: (e signalerContext shortStack first: 1800); lf; flush ].
Smalltalk snapshot: false andQuit: true.
