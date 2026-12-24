"
I keep what a run imported, so that a file is read once and evaluated once.

My resolutions have a file for a directory and a path, my files have it for its name, and my contents have the bytes for an identity. A file that two paths reach is read once. It is evaluated once for each name, because std.thisFile and the traces show the name.
"
Class {
	#name : 'JsonnetImporter',
	#superclass : 'Object',
	#instVars : [
		'resolver',
		'limit',
		'resolutions',
		'files',
		'contents',
		'byteCount'
	],
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'instance creation' }
JsonnetImporter class >> on: aResolver limit: aNumber [
	"Answer an importer that reads at most aNumber bytes."

	^ self new
		  setResolver: aResolver limit: aNumber;
		  yourself
]

{ #category : 'accessing' }
JsonnetImporter >> byteCount [
	"Answer how many bytes I read."

	^ byteCount
]

{ #category : 'importing' }
JsonnetImporter >> bytesOf: aFile [

	^ contents at: aFile identity ifAbsentPut: [ self read: aFile ]
]

{ #category : 'private' }
JsonnetImporter >> failTooLarge [

	JsonnetImportError signal: ('the files of a run have more than {1} bytes' format: { limit })
]

{ #category : 'importing' }
JsonnetImporter >> fileFor: aPath from: aFileName [
	"Answer the file that aPath means in the file aFileName, or signal a JsonnetImportError."

	^ resolutions
		  at: (JsonnetResolver directoryOf: aFileName) -> aPath
		  ifAbsentPut: [ self register: (resolver resolve: aPath from: aFileName) ]
]

{ #category : 'importing' }
JsonnetImporter >> fileNamed: aString [
	"Answer the file that a run starts with. It is not looked up in the library paths."

	^ self register:
		  ((resolver fileNamed: aString) ifNil: [ JsonnetImportError signal: ('no such file: "{1}"' format: { aString }) ])
]

{ #category : 'private' }
JsonnetImporter >> read: aFile [
	"A file that is too large is not opened."

	| bytes rest |
	rest := limit - byteCount.
	aFile size > rest ifTrue: [ self failTooLarge ].
	bytes := [ aFile readAtMost: rest + 1 ]
		         on: FileException
		         do: [ :error | JsonnetImportError signal: error messageText ].
	bytes size > rest ifTrue: [ self failTooLarge ].
	byteCount := byteCount + bytes size.
	^ bytes
]

{ #category : 'accessing' }
JsonnetImporter >> readCount [
	"Answer how many files I opened."

	^ contents size
]

{ #category : 'private' }
JsonnetImporter >> register: aFile [

	^ files at: aFile name ifAbsentPut: [ aFile ]
]

{ #category : 'initialization' }
JsonnetImporter >> setResolver: aResolver limit: aNumber [

	resolver := aResolver.
	limit := aNumber.
	resolutions := Dictionary new.
	files := Dictionary new.
	contents := Dictionary new.
	byteCount := 0
]

{ #category : 'importing' }
JsonnetImporter >> textOf: aFile [

	^ JsonnetText decode: (self bytesOf: aFile)
]

{ #category : 'importing' }
JsonnetImporter >> thunkOf: aFile [
	"Answer the thunk for the value of a program. It is read now and evaluated later."

	aFile thunk ifNil: [
			aFile thunk: (JsonnetThunk
					 named: 'import'
					 body: (JsonnetProgram fromBytes: (self bytesOf: aFile) named: aFile name) root
					 scope: JsonnetScope root) ].
	^ aFile thunk
]
