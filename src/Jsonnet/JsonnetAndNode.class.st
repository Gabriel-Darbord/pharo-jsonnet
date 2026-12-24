"
I am `left && right`. I evaluate the right side only when the left one is not false.
"
Class {
	#name : 'JsonnetAndNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetAndNode class >> operator [

	^ '&&'
]
