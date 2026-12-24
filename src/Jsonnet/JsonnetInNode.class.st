"
I am `left in right`: whether an object has a field, hidden or not. I do not get the field.
"
Class {
	#name : 'JsonnetInNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetInNode class >> operator [

	^ 'in'
]

{ #category : 'evaluating' }
JsonnetInNode >> valueOf: leftValue with: rightValue in: aScope frame: aFrame [

	leftValue jsonnetType == #string ifFalse: [
		aFrame
			fail: ('the left hand side of the ''in'' operator should be a string,  got {1}' format: { leftValue jsonnetType })
			at: location ].
	rightValue jsonnetType == #object ifFalse: [
		aFrame
			fail: ('the right hand side of the ''in'' operator should be an object, got {1}' format: { rightValue jsonnetType })
			at: location ].
	^ (rightValue indexOfLayerWith: leftValue from: 1) > 0
]
