"
I am an argument of a call. My name is nil for one that is given by its position.
"
Class {
	#name : 'JsonnetArgument',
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
JsonnetArgument >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetArgument >> expression: aNode [

	expression := aNode
]

{ #category : 'accessing' }
JsonnetArgument >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetArgument >> name: aString [

	name := aString
]

{ #category : 'enumerating' }
JsonnetArgument >> replaceNodes: aBlock [

	expression := aBlock value: expression
]
