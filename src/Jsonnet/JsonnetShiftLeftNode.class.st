"
I am `left << right`.
"
Class {
	#name : 'JsonnetShiftLeftNode',
	#superclass : 'JsonnetBitwiseNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetShiftLeftNode class >> operator [

	^ '<<'
]

{ #category : 'evaluating' }
JsonnetShiftLeftNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [
	"The result must fit into 64 bits."

	| distance |
	distance := rightInteger \\ 64.
	(distance >= 1 and: [ leftInteger abs >= (1 bitShift: 63 - distance) ]) ifTrue: [ self failOutsideRange: aFrame ].
	^ leftInteger bitShift: distance
]

{ #category : 'evaluating' }
JsonnetShiftLeftNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	rightValue < 0.0 ifTrue: [ aFrame fail: 'shift by negative exponent.' at: location ].
	^ super valueOfNumber: leftValue with: rightValue frame: aFrame
]
