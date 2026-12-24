"
I get a field from the layers under the one I am written in: super.a or super[""a""].
"
Class {
	#name : 'JsonnetSuperIndexNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'index'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetSuperIndexNode >> evaluateIn: aScope frame: aFrame [

	| name object |
	name := index evaluateIn: aScope frame: aFrame.
	object := aScope object.
	aScope layer < object layers size ifFalse: [ aFrame fail: 'attempt to use super when there is no super class.' at: location ].
	name jsonnetType == #string ifFalse: [
		aFrame fail: ('super index must be string, got {1}.' format: { name jsonnetType }) at: location ].
	^ object
		  fieldNamed: name
		  from: aScope layer + 1
		  for: self
		  in: aScope
		  frame: aFrame
]

{ #category : 'accessing' }
JsonnetSuperIndexNode >> index [

	^ index
]

{ #category : 'accessing' }
JsonnetSuperIndexNode >> index: aNode [

	index := aNode
]

{ #category : 'enumerating' }
JsonnetSuperIndexNode >> replaceNodes: aBlock [

	index := aBlock value: index
]

{ #category : 'resolving' }
JsonnetSuperIndexNode >> resolveIn: aStaticScope [

	aStaticScope isInObject ifFalse: [ self fail: 'Can''t use super outside of an object.' ].
	^ super resolveIn: aStaticScope
]
