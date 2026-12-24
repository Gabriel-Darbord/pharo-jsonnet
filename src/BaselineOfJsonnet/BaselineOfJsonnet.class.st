"
I load Jsonnet.

- Core is the library alone, without its tests, its command line and its inspector tabs.
- CommandLine adds the command `jsonnet` of a headless image.
- Inspector adds the tabs of the inspector.
- default is all three.
- Tests adds the tests to them.
"
Class {
	#name : 'BaselineOfJsonnet',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfJsonnet-Baselines',
	#package : 'BaselineOfJsonnet',
	#tag : 'Baselines'
}

{ #category : 'baselines' }
BaselineOfJsonnet >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'Jsonnet';
				package: 'Jsonnet-Tests' with: [ spec requires: #( 'Jsonnet' ) ].
			spec
				group: 'Core' with: #( 'Jsonnet' );
				group: 'default' with: #( 'Core' );
				group: 'Tests' with: #( 'default' 'Jsonnet-Tests' ) ]
]
