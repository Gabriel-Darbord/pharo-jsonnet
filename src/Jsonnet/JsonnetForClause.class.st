"
I am the for x in xs of a comprehension.
"
Class {
	#name : 'JsonnetForClause',
	#superclass : 'Object',
	#instVars : [
		'name',
		'expression',
		'names'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetForClause >> addFreeNamesTo: aSet [
	"aSet has the names that what follows me uses."

	aSet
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

	name := aString.
	names := { aString }
]

{ #category : 'enumerating' }
JsonnetForClause >> replaceNodes: aBlock [

	expression := aBlock value: expression
]

{ #category : 'resolving' }
JsonnetForClause >> scopeAfter: aStaticScope [
	"Answer the scope of what follows me in a comprehension."

	^ aStaticScope scopeWith: names
]

{ #category : 'evaluating' }
JsonnetForClause >> scopesIn: aScope of: aComprehension frame: aFrame do: aBlock [
	"Evaluate aBlock with a scope for each element of my array. Only the array is evaluated, not its elements."

	(aComprehension arrayOf: expression in: aScope frame: aFrame) do: [ :each |
			| scope |
			aFrame machine countStepAt: aComprehension location in: aFrame.
			scope := JsonnetScope parent: aScope names: names.
			scope at: 1 put: (JsonnetElementThunk named: name element: each in: aScope).
			aBlock value: scope ]
]
