"
I am the row of a field. I say where the field is written, and which other places it overrides.
"
Class {
	#name : 'JsonnetInspectedField',
	#superclass : 'JsonnetInspectedPart',
	#instVars : [
		'object',
		'name'
	],
	#category : 'Jsonnet-Inspector-Inspector',
	#package : 'Jsonnet-Inspector',
	#tag : 'Inspector'
}

{ #category : 'evaluating' }
JsonnetInspectedField >> computeOn: aFrame [

	object checkAssertionsAt: self location in: nil frame: aFrame.
	object valueOf: name at: self location in: nil frame: aFrame
]

{ #category : 'accessing' }
JsonnetInspectedField >> knownValueIfUnknown: aBlock [

	^ object knownValueOf: name ifUnknown: aBlock
]

{ #category : 'accessing' }
JsonnetInspectedField >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetInspectedField >> originText [

	^ self origins first location printString
]

{ #category : 'accessing' }
JsonnetInspectedField >> origins [

	^ object originsOf: name
]

{ #category : 'accessing' }
JsonnetInspectedField >> overriddenText [

	^ ', ' join: (self origins allButFirst collect: [ :each | each location printString ])
]

{ #category : 'initialization' }
JsonnetInspectedField >> setObject: anObject name: aString result: aResult [

	self setResult: aResult.
	object := anObject.
	name := aString
]

{ #category : 'accessing' }
JsonnetInspectedField >> visibilityText [

	^ self origins first separator
]
