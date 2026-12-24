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

{ #category : 'enumerating' }
JsonnetInSuperNode >> replaceNodes: aBlock [

	element := aBlock value: element
]

{ #category : 'resolving' }
JsonnetInSuperNode >> resolveIn: aStaticScope [

	aStaticScope isInObject ifFalse: [ self fail: 'Can''t use super outside of an object.' ].
	^ super resolveIn: aStaticScope
]
