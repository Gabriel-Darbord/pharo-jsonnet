"
I have fields whose values are known already, such as those of a parsed JSON text.

My location is that of the call that made me: no program has the fields themselves.
"
Class {
	#name : 'JsonnetValueLayer',
	#superclass : 'JsonnetLayer',
	#instVars : [
		'values',
		'location'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'instance creation' }
JsonnetValueLayer class >> values: aDictionary location: aLocation [

	^ self new
		  setValues: aDictionary location: aLocation;
		  yourself
]

{ #category : 'fields' }
JsonnetValueLayer >> hasField: aString [

	^ values includesKey: aString
]

{ #category : 'fields' }
JsonnetValueLayer >> originOf: aString [

	^ JsonnetOrigin location: location visibility: #inherited isAdditive: false
]

{ #category : 'initialization' }
JsonnetValueLayer >> setValues: aDictionary location: aLocation [

	values := aDictionary.
	location := aLocation
]

{ #category : 'fields' }
JsonnetValueLayer >> valueOf: aString in: anObject at: index frame: aFrame [

	^ values at: aString
]

{ #category : 'accessing' }
JsonnetValueLayer >> values [

	^ values
]

{ #category : 'fields' }
JsonnetValueLayer >> visibilitiesDo: aBlock [

	values keysDo: [ :each | aBlock value: each value: #inherited ]
]
