"
I test whether the layers under the one I am written in have a field: ""a"" in super.
"
Class {
	#name : 'JsonnetInSuperNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'element'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetInSuperNode >> element [

	^ element
]

{ #category : 'accessing' }
JsonnetInSuperNode >> element: aNode [

	element := aNode
]

{ #category : 'evaluating' }
JsonnetInSuperNode >> evaluateIn: aScope frame: aFrame [

	| name |
	name := element evaluateIn: aScope frame: aFrame.
	name jsonnetType == #string ifFalse: [
		aFrame fail: ('left hand side of e in super must be string, got {1}.' format: { name jsonnetType }) at: location ].
	^ (aScope object indexOfLayerWith: name from: aScope layer + 1) > 0
]

{ #category : 'enumerating' }
JsonnetInSuperNode >> replaceNodes: aBlock [

	element := aBlock value: element
]

{ #category : 'resolving' }
JsonnetInSuperNode >> resolveIn: aStaticScope [

	aStaticScope isInObject ifFalse: [ self fail: 'Can''t use super outside of an object.' ].
	^ super resolveIn: aStaticScope
]
