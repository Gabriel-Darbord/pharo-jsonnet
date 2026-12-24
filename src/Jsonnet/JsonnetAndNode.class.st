"
I am `left && right`. I evaluate the right side only when the left one is not false.
"
Class {
	#name : 'JsonnetAndNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetAndNode class >> operator [

	^ '&&'
]

{ #category : 'evaluating' }
JsonnetAndNode >> evaluateIn: aScope frame: aFrame [

	| leftValue |
	leftValue := left evaluateIn: aScope frame: aFrame.
	leftValue == false ifTrue: [ ^ false ].
	^ self
		  valueOf: leftValue
		  with: (right evaluateIn: aScope frame: aFrame)
		  in: aScope
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetAndNode >> valueOfBoolean: leftValue with: rightValue frame: aFrame [

	^ leftValue and: [ rightValue ]
]
