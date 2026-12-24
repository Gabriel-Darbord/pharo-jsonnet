"
I am the variable of a comprehension. My value is that of an element of the array, which I force only when I am needed myself.
"
Class {
	#name : 'JsonnetElementThunk',
	#superclass : 'JsonnetThunk',
	#instVars : [
		'element'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetElementThunk class >> named: aString element: aThunk in: aScope [

	^ (self named: aString body: nil scope: aScope) setElement: aThunk
]

{ #category : 'initialization' }
JsonnetElementThunk >> setElement: aThunk [

	element := aThunk
]

{ #category : 'evaluating' }
JsonnetElementThunk >> valueOn: aFrame [

	scope ifNil: [ ^ value ].
	value := element valueAt: JsonnetLocation unset in: nil frame: aFrame.
	scope := nil.
	^ value
]
