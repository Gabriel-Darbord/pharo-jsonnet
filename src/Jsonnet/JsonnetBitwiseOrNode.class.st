"
I am `left | right`.
"
Class {
	#name : 'JsonnetBitwiseOrNode',
	#superclass : 'JsonnetBitwiseNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetBitwiseOrNode class >> operator [

	^ '|'
]

{ #category : 'evaluating' }
JsonnetBitwiseOrNode >> valueOfInteger: leftInteger with: rightInteger frame: aFrame [

	^ leftInteger bitOr: rightInteger
]
