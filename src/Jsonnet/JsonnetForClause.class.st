"
I am the for x in xs of a comprehension.
"
Class {
	#name : 'JsonnetForClause',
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
JsonnetForClause >> addFreeNamesTo: names [
	"names are those that what follows me uses."

	names
		remove: name ifAbsent: [ ];
		addAll: expression freeNames
]

{ #category : 'accessing' }
JsonnetForClause >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetForClause >> expression: aNode [

	expression := aNode
]

{ #category : 'testing' }
JsonnetForClause >> isFor [

	^ true
]

{ #category : 'accessing' }
JsonnetForClause >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetForClause >> name: aString [

	name := aString
]

{ #category : 'enumerating' }
JsonnetForClause >> replaceNodes: aBlock [

	expression := aBlock value: expression
]

{ #category : 'resolving' }
JsonnetForClause >> scopeAfter: aStaticScope [
	"Answer the scope of what follows me in a comprehension."

	^ aStaticScope scopeWith: { name }
]
