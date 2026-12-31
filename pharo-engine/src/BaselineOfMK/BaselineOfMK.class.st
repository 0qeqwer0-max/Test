"
Metacello baseline for the Montage Kit (MK). Groups: Core (engine, toolkit), Tests (SUnit), default = both.
"
Class {
	#name : 'BaselineOfMK',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfMK',
	#package : 'BaselineOfMK'
}

{ #category : 'baselines' }
BaselineOfMK >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'MK-Core';
			package: 'MK-Layout';
			package: 'MK-Visuals' with: [ spec requires: #('MK-Toolkit-Base' 'MK-Layout') ];
			package: 'MK-Mobjects' with: [ spec requires: #('MK-Core') ];
			package: 'MK-Animation' with: [ spec requires: #('MK-Mobjects') ];
			package: 'MK-Native' with: [ spec requires: #('MK-Core') ];
			package: 'MK-Render' with: [ spec requires: #('MK-Native') ];
			package: 'MK-Toolkit-Base' with: [ spec requires: #('MK-Animation') ];
			package: 'MK-Toolkit-Code' with: [ spec requires: #('MK-Toolkit-Base') ];
			package: 'MK-Tech' with: [ spec requires: #('MK-Toolkit-Base' 'MK-Layout') ];
			package: 'MK-Pipeline' with: [ spec requires: #('MK-Visuals' 'MK-Layout' 'MK-Render' 'MK-Toolkit-Base') ];
			package: 'MK-Tests' with: [ spec requires: #('MK-Tech' 'MK-Core' 'MK-Animation' 'MK-Pipeline') ].
		spec
			group: 'Core' with: #('MK-Core' 'MK-Layout' 'MK-Visuals' 'MK-Mobjects' 'MK-Animation' 'MK-Native' 'MK-Render' 'MK-Toolkit-Base' 'MK-Toolkit-Code' 'MK-Tech' 'MK-Pipeline');
			group: 'Tests' with: #('MK-Tests');
			group: 'default' with: #('Core' 'Tests') ]
]
