"
I am a line of a stack trace: a place, and the name of what was evaluated there, such as `function <f>` or `object <a>`.
"
Class {
	#name : 'JsonnetTraceLine',
	#superclass : 'Object',
	#instVars : [
		'location',
		'name'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'initialization' }
JsonnetTraceLine >> initialize [

	super initialize.
	name := ''
]

{ #category : 'accessing' }
JsonnetTraceLine >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetTraceLine >> location: aLocation [

	location := aLocation
]

{ #category : 'accessing' }
JsonnetTraceLine >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetTraceLine >> name: aString [

	name := aString
]

{ #category : 'printing' }
JsonnetTraceLine >> printOn: aStream [

	aStream
		print: location;
		space;
		nextPutAll: name
]
