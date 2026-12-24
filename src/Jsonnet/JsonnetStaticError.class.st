"
I signal that a program is wrong before it runs: it does not parse, or it uses a name, self or super where there is none. I know the location of the fault.

	[ JsonnetInterpreter new compile: 'local a = 1; b' ]
		on: JsonnetStaticError
		do: [ :error | error location line ]
"
Class {
	#name : 'JsonnetStaticError',
	#superclass : 'JsonnetError',
	#instVars : [
		'location'
	],
	#category : 'Jsonnet-Errors',
	#package : 'Jsonnet',
	#tag : 'Errors'
}

{ #category : 'signalling' }
JsonnetStaticError class >> signal: aString at: aLocation [

	^ self new
		  location: aLocation;
		  signal: aString
]

{ #category : 'accessing' }
JsonnetStaticError >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetStaticError >> location: aLocation [

	location := aLocation
]

{ #category : 'accessing' }
JsonnetStaticError >> report [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'STATIC ERROR: '.
			  location isSet ifTrue: [
					  stream
						  print: location;
						  nextPut: $: ].
			  stream
				  space;
				  nextPutAll: self messageText;
				  lf ]
]
