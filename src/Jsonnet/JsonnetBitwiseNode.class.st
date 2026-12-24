"
I am an operator on the bits of two integers.

A number takes part only when it is between -(2^53 - 1) and 2^53 - 1, where a Float holds every integer. Its fraction is dropped.
"
Class {
	#name : 'JsonnetBitwiseNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetBitwiseNode >> failOutsideRange: aFrame [

	aFrame fail: 'numeric value outside safe integer range for bitwise operation.' at: location
]

{ #category : 'evaluating' }
JsonnetBitwiseNode >> integer: aFloat frame: aFrame [
	"Answer the integer part of aFloat, which must be small enough for a double to hold every integer around it."

	aFloat abs > 9007199254740991.0 ifTrue: [ self failOutsideRange: aFrame ].
	^ aFloat truncated
]

{ #category : 'evaluating' }
JsonnetBitwiseNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetBitwiseNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	| leftInteger |
	leftInteger := self integer: leftValue frame: aFrame.
	^ (self valueOfInteger: leftInteger with: (self integer: rightValue frame: aFrame) frame: aFrame) asFloat
]
