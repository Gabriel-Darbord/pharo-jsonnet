"
I am `left % right`. I exist only between parsing and desugaring, which makes me a call of `std.mod`: this one computes a remainder or formats a string.
"
Class {
	#name : 'JsonnetRemainderNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetRemainderNode class >> operator [

	^ '%'
]

{ #category : 'desugaring' }
JsonnetRemainderNode >> desugaredInObject: aBoolean [

	super desugaredInObject: aBoolean.
	^ (JsonnetCallNode at: location) ofStandard: 'mod' with: {
			  left.
			  right }
]
