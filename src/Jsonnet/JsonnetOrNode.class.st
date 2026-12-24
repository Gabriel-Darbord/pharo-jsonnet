"
I am `left || right`. I evaluate the right side only when the left one is not true.
"
Class {
	#name : 'JsonnetOrNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetOrNode class >> operator [

	^ '||'
]
