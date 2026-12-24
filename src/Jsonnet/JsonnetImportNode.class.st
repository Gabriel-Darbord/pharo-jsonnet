"
I am the value of another program: import ""a.libsonnet"". My path is a literal, never computed.
"
Class {
	#name : 'JsonnetImportNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'path'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetImportNode >> evaluateIn: aScope frame: aFrame [

	| thunk |
	thunk := self importWith: [ :importer :file | importer thunkOf: file ] frame: aFrame.
	thunk isEvaluated ifTrue: [ ^ thunk value ].
	^ thunk valueOn: (self frameFor: thunk in: aScope on: aFrame)
]

{ #category : 'evaluating' }
JsonnetImportNode >> importWith: aBlock frame: aFrame [
	"Answer what aBlock answers for the importer and my file. An error of the resolver is one of the program."

	| importer |
	importer := aFrame machine importer.
	^ [ aBlock value: importer value: (importer fileFor: path value from: location fileName) ]
		  on: JsonnetImportError
		  do: [ :error |
				  aFrame
					  fail: ('couldn''t open import "{1}": {2}' format: {
								   (JsonnetJSONWriter escape: path value).
								   error messageText })
					  at: location ]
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
