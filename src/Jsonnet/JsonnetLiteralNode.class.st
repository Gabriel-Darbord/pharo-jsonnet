"
I am a number, a boolean, a null or a string whose escapes are read: 1, true, null. My value is a Float, a Boolean, nil or a String.
"
Class {
	#name : 'JsonnetLiteralNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'value'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetLiteralNode >> value [

	^ value
]

{ #category : 'accessing' }
JsonnetLiteralNode >> value: anObject [

	value := anObject
]
