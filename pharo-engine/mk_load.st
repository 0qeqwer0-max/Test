| loadMK |
loadMK := [:path | | cls buf flush |
	buf := OrderedCollection new.
	flush := [ buf isEmpty ifFalse: [ | src | src := String cr join: buf. src trimBoth isEmpty ifFalse: [ cls compile: src classified: 'mk' ] ]. buf := OrderedCollection new ].
	path asFileReference contents lines do: [:ln |
		(ln isEmpty not and: [ ln first = $@ ])
			ifTrue: [ | w |
				flush value.
				w := ln substrings: ' '.
				(w first = '@class') ifTrue: [
					(Smalltalk globals at: (w at: 3) asSymbol) subclass: (w at: 2) asSymbol
						instanceVariableNames: (' ' join: (w allButFirst: 3)) classVariableNames: '' package: 'MK'.
					cls := Smalltalk globals at: (w at: 2) asSymbol ].
				(w first = '@m') ifTrue: [ cls := Smalltalk globals at: (w at: 2) asSymbol ].
				(w first = '@c') ifTrue: [ cls := (Smalltalk globals at: (w at: 2) asSymbol) class ] ]
			ifFalse: [ buf add: ln ] ].
	flush value ].
Smalltalk globals at: #MKLoad put: loadMK.
