"
I am `left > right`.
"
Class {
	#name : 'JsonnetGreaterNode',
	#superclass : 'JsonnetComparisonNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetGreaterNode class >> operator [

	^ '>'
]

{ #category : 'evaluating' }
JsonnetGreaterNode >> arrayFunctionName [

	^ '__array_greater'
]

{ #category : 'evaluating' }
JsonnetGreaterNode >> compare: leftValue with: rightValue [

	^ leftValue > rightValue
]
