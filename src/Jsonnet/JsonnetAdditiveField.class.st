"
I am a field written with `+:`.

My value is that of the same field below, with the operator `+` and my body, or my body alone when no object below has the field. My location is that of the object, where the reference implementation reports the errors of this addition.
"
Class {
	#name : 'JsonnetAdditiveField',
	#superclass : 'JsonnetField',
	#instVars : [
		'location'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetAdditiveField >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetAdditiveField >> location: aLocation [

	location := aLocation
]
