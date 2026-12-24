"
I am the body of a field of the standard library that is implemented in Pharo and not in Jsonnet, such as std.length.
"
Class {
	#name : 'JsonnetNativeNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'function'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetNativeNode >> evaluateIn: aScope frame: aFrame [

	^ function
]

{ #category : 'accessing' }
JsonnetNativeNode >> function [

	^ function
]

{ #category : 'accessing' }
JsonnetNativeNode >> function: aFunction [

	function := aFunction
]

{ #category : 'accessing' }
JsonnetNativeNode >> parameterNames [

	^ function parameterNames
]
