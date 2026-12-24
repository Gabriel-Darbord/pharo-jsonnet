"
I am `left || right`. I evaluate the right side only when the left one is not true.
"
Class {
	#name : 'JsonnetOrNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetOrNode class >> operator [

	^ '||'
]

{ #category : 'evaluating' }
JsonnetOrNode >> evaluateIn: aScope frame: aFrame [

	| leftValue |
	leftValue := left evaluateIn: aScope frame: aFrame.
	leftValue == true ifTrue: [ ^ true ].
	^ self
		  valueOf: leftValue
		  with: (right evaluateIn: aScope frame: aFrame)
		  in: aScope
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetOrNode >> valueOfBoolean: leftValue with: rightValue frame: aFrame [

	^ leftValue or: [ rightValue ]
]
