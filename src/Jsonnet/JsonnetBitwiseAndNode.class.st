"
I am `left & right`.
"
Class {
	#name : 'JsonnetBitwiseAndNode',
	#superclass : 'JsonnetBitwiseNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBitwiseAndNode class >> operator [

	^ '&'
]

{ #category : 'evaluating' }
JsonnetBitwiseAndNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [

	^ leftInteger bitAnd: rightInteger
]
