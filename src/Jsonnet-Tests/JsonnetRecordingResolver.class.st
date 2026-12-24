"
I keep the files that I opened, so that a test can say that a file was not.
"
Class {
	#name : 'JsonnetRecordingResolver',
	#superclass : 'JsonnetDirectoryResolver',
	#instVars : [
		'openedFiles'
	],
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'initialization' }
JsonnetRecordingResolver >> initialize [

	super initialize.
	openedFiles := OrderedCollection new
]

{ #category : 'accessing' }
JsonnetRecordingResolver >> openedFiles [

	^ openedFiles
]

{ #category : 'private' }
JsonnetRecordingResolver >> read: aFileReference atMost: aNumber [

	openedFiles add: aFileReference basename.
	^ super read: aFileReference atMost: aNumber
]
