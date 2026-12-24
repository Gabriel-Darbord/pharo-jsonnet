"
I am `left < right`.
"
Class {
	#name : 'JsonnetLessNode',
	#superclass : 'JsonnetComparisonNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetLessNode class >> operator [

	^ '<'
]

{ #category : 'evaluating' }
JsonnetLessNode >> arrayFunctionName [

	^ '__array_less'
]

{ #category : 'evaluating' }
JsonnetLessNode >> compare: leftValue with: rightValue [

	^ leftValue < rightValue
]
