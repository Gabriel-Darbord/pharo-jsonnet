"
I am `left == right`.

The language defines me as a strict call of `std.equals(left, right)`, and an error in an operand shows that call in its trace.
"
Class {
	#name : 'JsonnetEqualityNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetEqualityNode class >> operator [

	^ '=='
]

{ #category : 'desugaring' }
JsonnetEqualityNode >> desugaredInObject: aBoolean [

	super desugaredInObject: aBoolean.
	^ (JsonnetEqualsNode at: location)
		  left: left;
		  right: right;
		  yourself
]
