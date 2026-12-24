"
I am the standard library: the variable std where a program does not bind this name itself, and the library that operators such as == and % need. A program cannot replace the second one: local std = 1; 5 % 2
"
Class {
	#name : 'JsonnetStandardNode',
	#superclass : 'JsonnetNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetStandardNode >> freeNames [

	^ Set with: 'std'
]
