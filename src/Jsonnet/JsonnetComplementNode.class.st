"
I am `~expression`, the bitwise complement of an integer.
"
Class {
	#name : 'JsonnetComplementNode',
	#superclass : 'JsonnetUnaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetComplementNode class >> operator [

	^ '~'
]

{ #category : 'evaluating' }
JsonnetComplementNode >> valueOfNumber: aFloat frame: aFrame [

	^ (-1 - (JsonnetNumber toLong: aFloat)) asFloat
]
