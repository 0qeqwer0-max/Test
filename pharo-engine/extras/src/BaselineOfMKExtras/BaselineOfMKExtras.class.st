"
Metacello baseline for the MK extras: the 2D and gallery layer that round 39 moved out of the engine's
baseline. BaselineOfMK does not load it; load it with extras/load_extras.st when you need the chart,
widget and gallery visuals, the character, prop, filter, director, audio and script toolkit, or the
tests that cover them. Every package here needs the engine baseline loaded first, so the extras are
loaded on top of it and never instead of it.
"
Class {
	#name : 'BaselineOfMKExtras',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMKExtras',
	#package : 'BaselineOfMKExtras'
}

{ #category : 'baselines' }
BaselineOfMKExtras >> baseline: spec [
	<baseline>
	spec for: #common do: [
		"Order, not requires:. Metacello's requires: can only name a package this baseline declares,
		and the packages these depend on (MK-Toolkit-Base, MK-Layout, MK-Visuals, MK-Tech,
		MK-Animation, MK-Mobjects, MK-Native) belong to BaselineOfMK, which is loaded first. The
		order below is the dependency order: a package is loaded after everything it names."
		spec
			package: 'MK-Charts';
			package: 'MK-Toolkit-Widgets';
			package: 'MK-Layout-Gallery';
			package: 'MK-Visuals-Gallery';
			package: 'MK-Characters';
			package: 'MK-Props';
			package: 'MK-Filters';
			package: 'MK-Director';
			package: 'MK-Audio';
			package: 'MK-Script';
			package: 'MK-Extras-Tests'.
		spec
			group: 'Extras' with: #('MK-Charts' 'MK-Toolkit-Widgets' 'MK-Layout-Gallery' 'MK-Visuals-Gallery' 'MK-Characters' 'MK-Props' 'MK-Filters' 'MK-Director' 'MK-Audio' 'MK-Script');
			group: 'Tests' with: #('MK-Extras-Tests');
			group: 'default' with: #('Extras' 'Tests') ]
]
