"
I am a binding of a local: the a = 1 of local a = 1; a.
"
Class {
	#name : 'JsonnetBinding',
	#superclass : 'Object',
	#instVars : [
		'name',
		'expression'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBinding >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetBinding >> expression: aNode [

	expression := aNode
]

{ #category : 'accessing' }
JsonnetBinding >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetBinding >> name: aString [

	name := aString
]

{ #category : 'enumerating' }
JsonnetBinding >> replaceNodes: aBlock [

	expression := aBlock value: expression
]
