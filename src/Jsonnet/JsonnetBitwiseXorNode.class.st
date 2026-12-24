"
I am `left ^ right`.
"
Class {
	#name : 'JsonnetBitwiseXorNode',
	#superclass : 'JsonnetBitwiseNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBitwiseXorNode class >> operator [

	^ '^'
]

{ #category : 'evaluating' }
JsonnetBitwiseXorNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [

	^ leftInteger bitXor: rightInteger
]
