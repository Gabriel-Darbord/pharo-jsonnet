"
I am a field of a JsonnetObjectNode. My name is an expression, evaluated when the object is made. My visibility is #inherited, #hidden or #visible, for a:, a:: and a:::.
"
Class {
	#name : 'JsonnetField',
	#superclass : 'Object',
	#instVars : [
		'name',
		'visibility',
		'body'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetField >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetField >> body: aNode [

	body := aNode
]

{ #category : 'evaluating' }
JsonnetField >> evaluateIn: aScope named: aString frame: aFrame [
	"Answer my value. aString is my name, as it was computed when the object was made."

	^ body evaluateIn: aScope frame: aFrame
]

{ #category : 'testing' }
JsonnetField >> isAdditive [

	^ false
]

{ #category : 'accessing' }
JsonnetField >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetField >> name: aString [

	name := aString
]

{ #category : 'accessing' }
JsonnetField >> origin [
	"Answer where I am written, my name included."

	^ JsonnetOrigin location: (name location to: body location) visibility: visibility isAdditive: self isAdditive
]

{ #category : 'resolving' }
JsonnetField >> resolveBodyIn: aStaticScope [

	body := body resolveIn: aStaticScope
]

{ #category : 'resolving' }
JsonnetField >> resolveNameIn: aStaticScope [

	name := name resolveIn: aStaticScope
]

{ #category : 'accessing' }
JsonnetField >> valueLocation [
	"Answer where my value is written."

	^ body location
]

{ #category : 'accessing' }
JsonnetField >> visibility [

	^ visibility
]

{ #category : 'accessing' }
JsonnetField >> visibility: aSymbol [

	visibility := aSymbol
]
