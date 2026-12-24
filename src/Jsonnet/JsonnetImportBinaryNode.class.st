"
I am the bytes of another file, as an array of numbers: importbin ""a.png"".
"
Class {
	#name : 'JsonnetImportBinaryNode',
	#superclass : 'JsonnetImportNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetImportBinaryNode >> evaluateIn: aScope frame: aFrame [

	| bytes |
	bytes := self importWith: [ :importer :file | importer bytesOf: file ] frame: aFrame.
	aFrame machine countElements: bytes size at: location in: aFrame.
	^ bytes collect: [ :each | JsonnetThunk element: each asFloat ] as: Array
]
