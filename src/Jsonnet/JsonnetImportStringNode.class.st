"
I am the text of another file: importstr ""a.txt"".
"
Class {
	#name : 'JsonnetImportStringNode',
	#superclass : 'JsonnetImportNode',
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetImportStringNode >> evaluateIn: aScope frame: aFrame [

	^ self importWith: [ :importer :file | importer textOf: file ] frame: aFrame
]
