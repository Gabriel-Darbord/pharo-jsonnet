"
I am `left != right`. I exist only between parsing and desugaring, which makes me the negation of an equality.
"
Class {
	#name : 'JsonnetInequalityNode',
	#superclass : 'JsonnetBinaryNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetInequalityNode class >> operator [

	^ '!='
]

{ #category : 'desugaring' }
JsonnetInequalityNode >> desugaredInObject: aBoolean [

	super desugaredInObject: aBoolean.
	^ (JsonnetNotNode at: location)
		  expression: ((JsonnetEqualityNode at: location)
				   left: left;
				   right: right;
				   yourself);
		  yourself
]
