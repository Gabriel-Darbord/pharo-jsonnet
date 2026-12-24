"
I say why a file cannot be imported. A program that imports it stops with a JsonnetRuntimeError that has my text.
"
Class {
	#name : 'JsonnetImportError',
	#superclass : 'JsonnetError',
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'accessing' }
JsonnetImportError >> report [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'IMPORT ERROR: ';
				  nextPutAll: self messageText;
				  lf ]
]
