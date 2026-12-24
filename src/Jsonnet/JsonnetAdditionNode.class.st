"
I am `left + right`. I add numbers, concatenate strings and arrays, and put an object on top of another one.
"
Class {
	#name : 'JsonnetAdditionNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetAdditionNode class >> operator [

	^ '+'
]

{ #category : 'evaluating' }
JsonnetAdditionNode >> valueOf: leftValue with: rightValue in: aScope frame: aFrame [
	"With a string on one side, the other side becomes a string too."

	| leftString rightString |
	(leftValue isFloat and: [ rightValue isFloat ]) ifTrue: [ ^ aFrame number: leftValue + rightValue at: location ].
	(leftValue jsonnetType == #string or: [ rightValue jsonnetType == #string ]) ifFalse: [
			^ super
				  valueOf: leftValue
				  with: rightValue
				  in: aScope
				  frame: aFrame ].
	leftString := aFrame stringOf: leftValue at: left location in: aScope.
	rightString := aFrame stringOf: rightValue at: right location in: aScope.
	aFrame machine countCharacters: leftString size + rightString size at: location in: aFrame.
	^ leftString , rightString
]

{ #category : 'evaluating' }
JsonnetAdditionNode >> valueOfArray: leftValue with: rightValue in: aScope frame: aFrame [

	aFrame machine countElements: leftValue size + rightValue size at: location in: aFrame.
	^ leftValue , rightValue
]

{ #category : 'evaluating' }
JsonnetAdditionNode >> valueOfObject: leftValue with: rightValue frame: aFrame [
	"The layers count as elements: an object that is added to itself again and again has twice as many each time."

	aFrame machine countElements: leftValue layers size + rightValue layers size at: location in: aFrame.
	^ leftValue extendedWith: rightValue
]
