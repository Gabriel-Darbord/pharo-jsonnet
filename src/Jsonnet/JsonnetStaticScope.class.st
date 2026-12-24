"
I am what a place in a program can see, before evaluation: the names of one scope and the scope around it.

A run makes one JsonnetScope where I stand for one, so the depth and the index I find for a variable say where its value will be.

```smalltalk
(JsonnetStaticScope new scopeWith: #( 'x' 'y' )) names ""#('x' 'y')""
```
"
Class {
	#name : 'JsonnetStaticScope',
	#superclass : 'Object',
	#instVars : [
		'parent',
		'names',
		'isInObject'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'initialization' }
JsonnetStaticScope >> initialize [

	super initialize.
	names := #(  ).
	isInObject := false
]

{ #category : 'accessing' }
JsonnetStaticScope >> isInObject [

	^ isInObject
]

{ #category : 'accessing' }
JsonnetStaticScope >> isInObject: aBoolean [

	isInObject := aBoolean
]

{ #category : 'accessing' }
JsonnetStaticScope >> names [

	^ names
]

{ #category : 'accessing' }
JsonnetStaticScope >> names: aCollection [

	names := aCollection
]

{ #category : 'instance creation' }
JsonnetStaticScope >> objectScopeWith: aCollection [
	"Answer the scope of the fields of an object."

	^ (self scopeWith: aCollection)
		  isInObject: true;
		  yourself
]

{ #category : 'accessing' }
JsonnetStaticScope >> parent [

	^ parent
]

{ #category : 'accessing' }
JsonnetStaticScope >> parent: aStaticScope [

	parent := aStaticScope
]

{ #category : 'accessing' }
JsonnetStaticScope >> resolve: aVariableNode ifAbsent: aBlock [
	"Tell aVariableNode where its value will be, or answer the value of aBlock."

	| scope depth index |
	scope := self.
	depth := 0.
	[ scope isNil ] whileFalse: [
			index := scope names indexOf: aVariableNode name.
			index > 0 ifTrue: [ ^ aVariableNode foundAtDepth: depth index: index ].
			scope := scope parent.
			depth := depth + 1 ].
	^ aBlock value
]

{ #category : 'instance creation' }
JsonnetStaticScope >> scopeWith: aCollection [
	"Answer a scope inside me that binds the names of aCollection."

	^ self class new
		  parent: self;
		  names: aCollection asArray;
		  isInObject: isInObject;
		  yourself
]
