"
I am `left >= right`.
"
Class {
	#name : 'JsonnetGreaterOrEqualNode',
	#superclass : 'JsonnetComparisonNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetGreaterOrEqualNode class >> operator [

	^ '>='
]

{ #category : 'evaluating' }
JsonnetGreaterOrEqualNode >> arrayFunctionName [

	^ '__array_greater_or_equal'
]

{ #category : 'evaluating' }
JsonnetGreaterOrEqualNode >> compare: leftValue with: rightValue [

	^ leftValue >= rightValue
]
