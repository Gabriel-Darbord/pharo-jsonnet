"
I am a file that a resolver found. My reader is a block that opens the file and answers its bytes, at most as many as its argument says. My thunk is the value of the file as a program, once a run imports it.
"
Class {
	#name : 'JsonnetSourceFile',
	#superclass : 'Object',
	#instVars : [
		'name',
		'identity',
		'size',
		'reader',
		'thunk'
	],
	#category : 'Jsonnet-Importing',
	#package : 'Jsonnet',
	#tag : 'Importing'
}

{ #category : 'instance creation' }
JsonnetSourceFile class >> named: aString identity: anIdentity size: aNumber reader: aBlock [

	^ self new
		  setName: aString
		  identity: anIdentity
		  size: aNumber
		  reader: aBlock;
		  yourself
]

{ #category : 'accessing' }
JsonnetSourceFile >> identity [

	^ identity
]

{ #category : 'accessing' }
JsonnetSourceFile >> name [

	^ name
]

{ #category : 'printing' }
JsonnetSourceFile >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'accessing' }
JsonnetSourceFile >> readAtMost: aNumber [
	"Open the file and answer its bytes, and no more than aNumber."

	^ reader value: aNumber
]

{ #category : 'initialization' }
JsonnetSourceFile >> setName: aString identity: anIdentity size: aNumber reader: aBlock [

	name := aString.
	identity := anIdentity.
	size := aNumber.
	reader := aBlock
]

{ #category : 'accessing' }
JsonnetSourceFile >> size [

	^ size
]

{ #category : 'accessing' }
JsonnetSourceFile >> thunk [

	^ thunk
]

{ #category : 'accessing' }
JsonnetSourceFile >> thunk: aThunk [

	thunk := aThunk
]
