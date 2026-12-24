"
I am an operator before an expression: !a, -a, +a or ~a. Each operator has its subclass.
"
Class {
	#name : 'JsonnetUnaryNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'expression'
	],
	#classInstVars : [
		'classes'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetUnaryNode class >> classFor: aString ifNone: aBlock [

	classes ifNil: [ classes := self allSubclasses collect: [ :each | each operator -> each ] as: Dictionary ].
	^ classes at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
JsonnetUnaryNode class >> operator [
	"Answer how I am written."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetUnaryNode >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetUnaryNode >> expression: aNode [

	expression := aNode
]

{ #category : 'enumerating' }
JsonnetUnaryNode >> replaceNodes: aBlock [

	expression := aBlock value: expression
]
