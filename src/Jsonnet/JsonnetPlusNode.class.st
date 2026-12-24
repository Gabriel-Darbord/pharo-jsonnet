"
I am `+expression`, which is the number itself.
"
Class {
	#name : 'JsonnetPlusNode',
	#superclass : 'JsonnetUnaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetPlusNode class >> operator [

	^ '+'
]
