"
I am `left + right`. I add numbers, concatenate strings and arrays, and put an object on top of another one.
"
Class {
	#name : 'JsonnetAdditionNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetAdditionNode class >> operator [

	^ '+'
]
