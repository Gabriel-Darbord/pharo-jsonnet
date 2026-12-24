"
I am a condition: if a then b else c. Without an else, desugaring adds a null. The assert expression becomes one of me too.
"
Class {
	#name : 'JsonnetConditionalNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'condition',
		'thenBranch',
		'elseBranch'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetConditionalNode >> beTail [

	thenBranch beTail.
	elseBranch beTail
]

{ #category : 'accessing' }
JsonnetConditionalNode >> condition [

	^ condition
]

{ #category : 'accessing' }
JsonnetConditionalNode >> condition: aNode [

	condition := aNode
]

{ #category : 'desugaring' }
JsonnetConditionalNode >> desugaredInObject: aBoolean [

	elseBranch := elseBranch ifNil: [ JsonnetLiteralNode new ].
	^ super desugaredInObject: aBoolean
]

{ #category : 'accessing' }
JsonnetConditionalNode >> elseBranch [

	^ elseBranch
]

{ #category : 'accessing' }
JsonnetConditionalNode >> elseBranch: aNode [

	elseBranch := aNode
]

{ #category : 'evaluating' }
JsonnetConditionalNode >> evaluateIn: aScope frame: aFrame [

	^ ((aFrame booleanFrom: (condition evaluateIn: aScope frame: aFrame) at: location)
		   ifTrue: [ thenBranch ]
		   ifFalse: [ elseBranch ]) evaluateIn: aScope frame: aFrame
]

{ #category : 'enumerating' }
JsonnetConditionalNode >> replaceNodes: aBlock [

	condition := aBlock value: condition.
	thenBranch := aBlock value: thenBranch.
	elseBranch := aBlock value: elseBranch
]

{ #category : 'accessing' }
JsonnetConditionalNode >> thenBranch [

	^ thenBranch
]

{ #category : 'accessing' }
JsonnetConditionalNode >> thenBranch: aNode [

	thenBranch := aNode
]
