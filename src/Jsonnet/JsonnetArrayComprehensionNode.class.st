"
I am an array comprehension: [x + y for x in a if x > 1 for y in b]. My clauses are JsonnetForClause and JsonnetIfClause instances; the first one is a for.
"
Class {
	#name : 'JsonnetArrayComprehensionNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'body',
		'clauses'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> body: aNode [

	body := aNode
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> clauses [

	^ clauses
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> clauses: aCollection [

	clauses := aCollection
]

{ #category : 'desugaring' }
JsonnetArrayComprehensionNode >> desugaredInObject: aBoolean [
	"The body may use $ where the clauses may not, as in the reference implementation: outside of an object, $ is then an unknown variable."

	clauses do: [ :clause | clause replaceNodes: [ :each | each desugaredInObject: aBoolean ] ].
	body := body desugaredInObject: true
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> freeNames [

	| names |
	names := body freeNames.
	clauses reverseDo: [ :each | each addFreeNamesTo: names ].
	^ names
]

{ #category : 'enumerating' }
JsonnetArrayComprehensionNode >> replaceNodes: aBlock [

	clauses do: [ :each | each replaceNodes: aBlock ].
	body := aBlock value: body
]

{ #category : 'resolving' }
JsonnetArrayComprehensionNode >> resolveIn: aStaticScope [

	| scope |
	scope := aStaticScope.
	clauses do: [ :clause |
			clause replaceNodes: [ :each | each resolveIn: scope ].
			scope := clause scopeAfter: scope ].
	body := body resolveIn: scope
]

{ #category : 'accessing' }
JsonnetArrayComprehensionNode >> variableNames [

	^ clauses select: [ :each | each isFor ] thenCollect: [ :each | each name ]
]
