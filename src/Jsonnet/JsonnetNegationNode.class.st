"
I am `-expression`.
"
Class {
	#name : 'JsonnetNegationNode',
	#superclass : 'JsonnetUnaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetNegationNode class >> operator [

	^ '-'
]

{ #category : 'evaluating' }
JsonnetNegationNode >> valueOfNumber: aFloat frame: aFrame [

	^ aFloat negated
]
