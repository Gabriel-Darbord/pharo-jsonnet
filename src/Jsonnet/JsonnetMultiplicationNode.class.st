"
I am `left * right`.
"
Class {
	#name : 'JsonnetMultiplicationNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetMultiplicationNode class >> operator [

	^ '*'
]

{ #category : 'evaluating' }
JsonnetMultiplicationNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	^ aFrame number: leftValue * rightValue at: location
]
