"
I am `left / right`.
"
Class {
	#name : 'JsonnetDivisionNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetDivisionNode class >> operator [

	^ '/'
]

{ #category : 'evaluating' }
JsonnetDivisionNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	rightValue = 0.0 ifTrue: [ aFrame fail: 'division by zero.' at: location ].
	^ aFrame number: leftValue / rightValue at: location
]
