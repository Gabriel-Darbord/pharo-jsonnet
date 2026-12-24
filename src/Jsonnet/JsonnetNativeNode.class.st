"
I am the body of a field of the standard library that is implemented in Pharo and not in Jsonnet, such as std.length.
"
Class {
	#name : 'JsonnetNativeNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'name'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetNativeNode >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetNativeNode >> name: aString [

	name := aString
]
