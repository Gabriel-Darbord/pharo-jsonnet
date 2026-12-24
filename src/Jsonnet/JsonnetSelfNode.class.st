"
I am the object that a field is read from, with all its layers: self.
"
Class {
	#name : 'JsonnetSelfNode',
	#superclass : 'JsonnetNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetSelfNode >> evaluateIn: aScope frame: aFrame [

	^ aScope object
]

{ #category : 'resolving' }
JsonnetSelfNode >> resolveIn: aStaticScope [

	aStaticScope isInObject ifFalse: [ self fail: 'Can''t use self outside of an object.' ]
]
