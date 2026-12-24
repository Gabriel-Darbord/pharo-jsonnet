"
I am a number, a boolean, a null or a string whose escapes are read: 1, true, null. My value is a Float, a Boolean, nil or a String.
"
Class {
	#name : 'JsonnetLiteralNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'value',
		'thunk'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetLiteralNode >> evaluateIn: aScope frame: aFrame [
	"A literal such as 1e999 is no number, and is an error only when it is needed."

	self isOverflow ifTrue: [ aFrame fail: 'overflow' at: location ].
	^ value
]

{ #category : 'evaluating' }
JsonnetLiteralNode >> isOverflow [

	^ value = Float infinity
]

{ #category : 'evaluating' }
JsonnetLiteralNode >> thunkNamed: aString in: aScope [
	"A value needs no scope, so all my uses can share a thunk. Its name does not matter: no error comes from a literal."

	self isOverflow ifTrue: [ ^ super thunkNamed: aString in: aScope ].
	^ thunk ifNil: [ thunk := JsonnetThunk evaluated: self ]
]

{ #category : 'evaluating' }
JsonnetLiteralNode >> value [

	^ value
]

{ #category : 'accessing' }
JsonnetLiteralNode >> value: anObject [

	value := anObject
]
