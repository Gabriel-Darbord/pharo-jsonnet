"
I am the if c of a comprehension.
"
Class {
	#name : 'JsonnetIfClause',
	#superclass : 'Object',
	#instVars : [
		'expression'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetIfClause >> addFreeNamesTo: names [

	names addAll: expression freeNames
]

{ #category : 'accessing' }
JsonnetIfClause >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetIfClause >> expression: aNode [

	expression := aNode
]

{ #category : 'testing' }
JsonnetIfClause >> isFor [

	^ false
]

{ #category : 'enumerating' }
JsonnetIfClause >> replaceNodes: aBlock [

	expression := aBlock value: expression
]

{ #category : 'resolving' }
JsonnetIfClause >> scopeAfter: aStaticScope [

	^ aStaticScope
]

{ #category : 'evaluating' }
JsonnetIfClause >> scopesIn: aScope of: aComprehension frame: aFrame do: aBlock [
	"Evaluate aBlock with aScope when my condition is true."

	(aFrame booleanFrom: (expression evaluateIn: aScope frame: aFrame) at: aComprehension location) ifTrue: [ aBlock value: aScope ]
]
