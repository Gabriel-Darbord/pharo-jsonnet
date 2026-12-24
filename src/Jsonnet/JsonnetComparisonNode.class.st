"
I am an operator that orders two numbers, two strings or two arrays.

Strings are ordered by code point. Arrays are compared by functions of the standard library, which stop at the first pair of elements that differ.
"
Class {
	#name : 'JsonnetComparisonNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetComparisonNode >> arrayFunctionName [
	"Answer the name of the function of the library that compares arrays."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetComparisonNode >> compare: leftValue with: rightValue [
	"Answer whether two numbers or two strings are in the order that I ask for."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetComparisonNode >> valueOfArray: leftValue with: rightValue in: aScope frame: aFrame [

	^ aFrame machine
		  compareArrays: { 
				  (JsonnetThunk named: '__internal__' value: leftValue).
				  (JsonnetThunk named: '__internal__' value: rightValue) }
		  with: self arrayFunctionName
		  at: right location
		  in: aScope
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetComparisonNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	^ self compare: leftValue with: rightValue
]

{ #category : 'evaluating' }
JsonnetComparisonNode >> valueOfString: leftValue with: rightValue frame: aFrame [

	^ self compare: leftValue with: rightValue
]
