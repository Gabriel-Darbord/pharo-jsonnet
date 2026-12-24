"
I am `left - right`.
"
Class {
	#name : 'JsonnetSubtractionNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetSubtractionNode class >> operator [

	^ '-'
]

{ #category : 'evaluating' }
JsonnetSubtractionNode >> valueOfNumber: leftValue with: rightValue frame: aFrame [

	^ aFrame number: leftValue - rightValue at: location
]
