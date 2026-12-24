"
I am a parameter of a function. My default value is an expression, which sees the other parameters, or nil when the call must give an argument.
"
Class {
	#name : 'JsonnetParameter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'defaultValue'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetParameter >> defaultValue [

	^ defaultValue
]

{ #category : 'accessing' }
JsonnetParameter >> defaultValue: aNode [

	defaultValue := aNode
]

{ #category : 'accessing' }
JsonnetParameter >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetParameter >> name: aString [

	name := aString
]

{ #category : 'enumerating' }
JsonnetParameter >> replaceNodes: aBlock [

	defaultValue ifNotNil: [ defaultValue := aBlock value: defaultValue ]
]
