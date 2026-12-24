"
I am an operator between two expressions: a + b. Each operator has its subclass.

```smalltalk
JsonnetBinaryNode classFor: '+' ""JsonnetAdditionNode""
```
"
Class {
	#name : 'JsonnetBinaryNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'left',
		'right'
	],
	#classInstVars : [
		'classes'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBinaryNode class >> classFor: aString [

	classes ifNil: [
		classes := (self allSubclasses reject: [ :each | each hasSubclasses ]) collect: [ :each | each operator -> each ] as: Dictionary ].
	^ classes at: aString
]

{ #category : 'accessing' }
JsonnetBinaryNode class >> operator [
	"Answer how I am written."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> evaluateIn: aScope frame: aFrame [

	| leftValue rightValue |
	leftValue := left evaluateIn: aScope frame: aFrame.
	rightValue := right evaluateIn: aScope frame: aFrame.
	^ self
		  valueOf: leftValue
		  with: rightValue
		  in: aScope
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> failOn: aString frame: aFrame [

	aFrame
		fail: ('binary operator {1} does not operate on {2}.' format: {
					 self class operator.
					 aString })
		at: location
]

{ #category : 'accessing' }
JsonnetBinaryNode >> left [

	^ left
]

{ #category : 'accessing' }
JsonnetBinaryNode >> left: aNode [

	left := aNode
]

{ #category : 'enumerating' }
JsonnetBinaryNode >> replaceNodes: aBlock [

	left := aBlock value: left.
	right := aBlock value: right
]

{ #category : 'accessing' }
JsonnetBinaryNode >> right [

	^ right
]

{ #category : 'accessing' }
JsonnetBinaryNode >> right: aNode [

	right := aNode
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOf: leftValue with: rightValue in: aScope frame: aFrame [
	"Answer my result for two values, which must have the same type."

	| type |
	(leftValue isFloat and: [ rightValue isFloat ]) ifTrue: [ ^ self valueOfNumber: leftValue with: rightValue frame: aFrame ].
	type := leftValue jsonnetType.
	type == rightValue jsonnetType ifFalse: [
			aFrame
				fail: ('binary operator {1} requires matching types, got {2} and {3}.' format: {
							 self class operator.
							 type.
							 rightValue jsonnetType })
				at: location ].
	type == #string ifTrue: [ ^ self valueOfString: leftValue with: rightValue frame: aFrame ].
	type == #boolean ifTrue: [ ^ self valueOfBoolean: leftValue with: rightValue frame: aFrame ].
	type == #array ifTrue: [
			^ self
				  valueOfArray: leftValue
				  with: rightValue
				  in: aScope
				  frame: aFrame ].
	type == #object ifTrue: [ ^ self valueOfObject: leftValue with: rightValue frame: aFrame ].
	^ self
		  failOn: (type == #null
				   ifTrue: [ 'null' ]
				   ifFalse: [ 'functions' ])
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOfArray: leftValue with: rightValue in: aScope frame: aFrame [

	^ self failOn: 'arrays' frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOfBoolean: leftValue with: rightValue frame: aFrame [

	^ self failOn: 'booleans' frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	^ self failOn: 'numbers' frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOfObject: leftValue with: rightValue frame: aFrame [

	^ self failOn: 'objects' frame: aFrame
]

{ #category : 'evaluating' }
JsonnetBinaryNode >> valueOfString: leftValue with: rightValue frame: aFrame [

	^ self failOn: 'strings' frame: aFrame
]
