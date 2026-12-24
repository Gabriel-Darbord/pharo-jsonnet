"
I am `!expression`.
"
Class {
	#name : 'JsonnetNotNode',
	#superclass : 'JsonnetUnaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetNotNode class >> operator [

	^ '!'
]

{ #category : 'evaluating' }
JsonnetNotNode >> valueOfBoolean: aBoolean frame: aFrame [

	^ aBoolean not
]
