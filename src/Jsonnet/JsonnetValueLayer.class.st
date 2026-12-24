"
I have fields whose values are known already, such as those of a parsed JSON text.
"
Class {
	#name : 'JsonnetValueLayer',
	#superclass : 'JsonnetLayer',
	#instVars : [
		'values'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'fields' }
JsonnetValueLayer >> hasField: aString [

	^ values includesKey: aString
]

{ #category : 'fields' }
JsonnetValueLayer >> valueOf: aString in: anObject at: index frame: aFrame [

	^ values at: aString
]

{ #category : 'accessing' }
JsonnetValueLayer >> values [

	^ values
]

{ #category : 'accessing' }
JsonnetValueLayer >> values: aDictionary [

	values := aDictionary
]

{ #category : 'fields' }
JsonnetValueLayer >> visibilitiesDo: aBlock [

	values keysDo: [ :each | aBlock value: each value: #inherited ]
]
