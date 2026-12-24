"
I am an object once it is desugared: methods are functions, and each assertion is a condition that signals an error. My fields are JsonnetField instances. My bindings are the locals of the object, which its fields and assertions see, and the names of its fields do not.
"
Class {
	#name : 'JsonnetObjectNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'fields',
		'assertions',
		'bindings'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetObjectNode >> assertions [

	^ assertions
]

{ #category : 'accessing' }
JsonnetObjectNode >> assertions: aCollection [

	assertions := aCollection
]

{ #category : 'accessing' }
JsonnetObjectNode >> bindings [

	^ bindings
]

{ #category : 'accessing' }
JsonnetObjectNode >> bindings: aCollection [

	bindings := aCollection
]

{ #category : 'accessing' }
JsonnetObjectNode >> boundNames [

	^ bindings collect: [ :each | each name ]
]

{ #category : 'accessing' }
JsonnetObjectNode >> fields [

	^ fields
]

{ #category : 'accessing' }
JsonnetObjectNode >> fields: aCollection [

	fields := aCollection
]

{ #category : 'accessing' }
JsonnetObjectNode >> freeNames [
	"A name that is free only in the name of a field counts too: a local of mine does not hide it there."

	| names |
	names := Set new.
	fields do: [ :each | names addAll: each body freeNames ].
	bindings do: [ :each | names addAll: each expression freeNames ].
	assertions do: [ :each | names addAll: each freeNames ].
	names removeAllFoundIn: self boundNames.
	fields do: [ :each | names addAll: each name freeNames ].
	^ names
]

{ #category : 'enumerating' }
JsonnetObjectNode >> nodesDo: aBlock [

	fields do: [ :each |
			aBlock
				value: each name;
				value: each body ].
	bindings do: [ :each | aBlock value: each expression ].
	assertions do: aBlock
]

{ #category : 'resolving' }
JsonnetObjectNode >> resolveBindingsIn: aStaticScope [

	bindings do: [ :binding | binding replaceNodes: [ :each | each resolveIn: aStaticScope ] ]
]

{ #category : 'resolving' }
JsonnetObjectNode >> resolveIn: aStaticScope [
	"The names of the fields belong to what is around me. Locals that no field and no assertion can use are not looked at, as in the reference implementation."

	| scope |
	scope := aStaticScope objectScopeWith: self boundNames.
	fields withIndexDo: [ :each :index |
			each resolveNameIn: aStaticScope.
			index = 1 ifTrue: [ self resolveBindingsIn: scope ].
			each resolveBodyIn: scope ].
	(fields isEmpty and: [ assertions isNotEmpty ]) ifTrue: [ self resolveBindingsIn: scope ].
	assertions := assertions collect: [ :each | each resolveIn: scope ]
]
