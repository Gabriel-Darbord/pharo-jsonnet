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

{ #category : 'evaluating' }
JsonnetUnaryNode >> evaluateIn: aScope frame: aFrame [

	| value type |
	value := expression evaluateIn: aScope frame: aFrame.
	value isFloat ifTrue: [ ^ self valueOfNumber: value frame: aFrame ].
	type := value jsonnetType.
	type == #boolean ifTrue: [ ^ self valueOfBoolean: value frame: aFrame ].
	^ self failOn: 'type ' , type frame: aFrame
]

{ #category : 'accessing' }
JsonnetUnaryNode >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetUnaryNode >> expression: aNode [

	expression := aNode
]

{ #category : 'evaluating' }
JsonnetUnaryNode >> failOn: aString frame: aFrame [

	aFrame fail: ('unary operator {1} does not operate on {2}' format: {
			 self class operator.
			 aString }) at: location
]

{ #category : 'enumerating' }
JsonnetUnaryNode >> replaceNodes: aBlock [

	expression := aBlock value: expression
]

{ #category : 'evaluating' }
JsonnetUnaryNode >> valueOfBoolean: aBoolean frame: aFrame [

	^ self failOn: 'booleans.' frame: aFrame
]

{ #category : 'evaluating' }
JsonnetUnaryNode >> valueOfNumber: aFloat frame: aFrame [

	^ self failOn: 'numbers.' frame: aFrame
]
