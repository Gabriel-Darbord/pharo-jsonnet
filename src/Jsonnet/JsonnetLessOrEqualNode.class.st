"
I am `left <= right`.
"
Class {
	#name : 'JsonnetLessOrEqualNode',
	#superclass : 'JsonnetComparisonNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetLessOrEqualNode class >> operator [

	^ '<='
]

{ #category : 'evaluating' }
JsonnetLessOrEqualNode >> arrayFunctionName [

	^ '__array_less_or_equal'
]

{ #category : 'evaluating' }
JsonnetLessOrEqualNode >> compare: leftValue with: rightValue [

	^ leftValue <= rightValue
]
