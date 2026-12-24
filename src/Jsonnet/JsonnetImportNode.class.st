"
I am the value of another program: import ""a.libsonnet"". My path is a literal, never computed.
"
Class {
	#name : 'JsonnetImportNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'path',
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetImportNode >> beTail [

	isTail := true
]

{ #category : 'initialization' }
JsonnetImportNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetImportNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]

{ #category : 'accessing' }
JsonnetImportNode >> path [

	^ path
]

{ #category : 'accessing' }
JsonnetImportNode >> path: aString [

	path := aString
]

{ #category : 'enumerating' }
JsonnetImportNode >> replaceNodes: aBlock [

	path := aBlock value: path
]
