"
I am `left >> right`.
"
Class {
	#name : 'JsonnetShiftRightNode',
	#superclass : 'JsonnetBitwiseNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetShiftRightNode class >> operator [

	^ '>>'
]

{ #category : 'evaluating' }
JsonnetShiftRightNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [

	^ leftInteger bitShift: 0 - (rightInteger \\ 64)
]

{ #category : 'evaluating' }
JsonnetShiftRightNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	rightValue < 0.0 ifTrue: [ aFrame fail: 'shift by negative exponent.' at: location ].
	^ super valueOfNumber: leftValue with: rightValue frame: aFrame
]
