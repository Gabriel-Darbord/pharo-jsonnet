"
I am the outermost object around me: $. Desugaring makes me a variable that this object binds.
"
Class {
	#name : 'JsonnetDollarNode',
	#superclass : 'JsonnetNode',
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetDollarNode >> desugaredInObject: aBoolean [

	aBoolean ifFalse: [ self fail: 'No top-level object found.' ].
	^ (JsonnetVariableNode at: location)
		  name: '$';
		  yourself
]
