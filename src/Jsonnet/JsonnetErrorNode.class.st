"
I am an error that the program signals: error ""no port"".
"
Class {
	#name : 'JsonnetErrorNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'expression'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetErrorNode >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetErrorNode >> expression: aNode [

	expression := aNode
]

{ #category : 'enumerating' }
JsonnetErrorNode >> replaceNodes: aBlock [

	expression := aBlock value: expression
]
