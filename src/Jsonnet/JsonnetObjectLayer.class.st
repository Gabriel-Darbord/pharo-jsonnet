"
I come from an object as it is written: { a: 1, b:: self.a }. My fields are the JsonnetField instances by name.
"
Class {
	#name : 'JsonnetObjectLayer',
	#superclass : 'JsonnetLayer',
	#instVars : [
		'node',
		'scope',
		'fields'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'assertions' }
JsonnetObjectLayer >> assertionThunksIn: anObject at: index do: aBlock [

	| inner |
	self hasAssertions ifFalse: [ ^ self ].
	inner := self scopeIn: anObject at: index.
	node assertions do: [ :each | aBlock value: (each thunkNamed: 'object_assert' in: inner) ]
]

{ #category : 'accessing' }
JsonnetObjectLayer >> fields [

	^ fields
]

{ #category : 'accessing' }
JsonnetObjectLayer >> fields: aDictionary [

	fields := aDictionary
]

{ #category : 'tracing' }
JsonnetObjectLayer >> freeNames [

	^ node freeNames
]

{ #category : 'assertions' }
JsonnetObjectLayer >> hasAssertions [

	^ node assertions isNotEmpty
]

{ #category : 'fields' }
JsonnetObjectLayer >> hasField: aString [

	^ fields includesKey: aString
]

{ #category : 'accessing' }
JsonnetObjectLayer >> locationOf: aString or: aLocation [

	^ (fields at: aString) valueLocation
]

{ #category : 'accessing' }
JsonnetObjectLayer >> node [

	^ node
]

{ #category : 'accessing' }
JsonnetObjectLayer >> node: aNode [

	node := aNode
]

{ #category : 'fields' }
JsonnetObjectLayer >> originOf: aString [

	^ (fields at: aString) origin
]

{ #category : 'tracing' }
JsonnetObjectLayer >> outerScope [

	^ scope
]

{ #category : 'accessing' }
JsonnetObjectLayer >> scope [

	^ scope
]

{ #category : 'accessing' }
JsonnetObjectLayer >> scope: aScope [

	scope := aScope
]

{ #category : 'private' }
JsonnetObjectLayer >> scopeIn: anObject at: index [
	"Answer a scope with my locals. They belong to one object: in another one, self is not the same."

	| inner |
	inner := JsonnetScope parent: scope names: node boundNames.
	inner setObject: anObject layer: index.
	inner bind: node bindings.
	^ inner
]

{ #category : 'fields' }
JsonnetObjectLayer >> valueOf: aString in: anObject at: index frame: aFrame [

	^ (fields at: aString) evaluateIn: (self scopeIn: anObject at: index) named: aString frame: aFrame
]

{ #category : 'fields' }
JsonnetObjectLayer >> visibilitiesDo: aBlock [

	fields keysAndValuesDo: [ :name :field | aBlock value: name value: field visibility ]
]
