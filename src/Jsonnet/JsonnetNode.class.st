"
I am the superclass of the nodes of a program. A node goes through three steps:

- the JsonnetParser makes it;
- #desugaredInObject: answers the node that is evaluated in its place, itself or simpler ones that keep the location of the source;
- #resolveIn: looks up the variables, and signals the errors that need no evaluation.

After that a node does not change. Any number of evaluations share it.

```smalltalk
(JsonnetParser parse: 'local a = 1; a' file: 'a.jsonnet') desugaredInObject: false
```
"
Class {
	#name : 'JsonnetNode',
	#superclass : 'Object',
	#instVars : [
		'location'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
JsonnetNode class >> at: aLocation [

	^ self new
		  location: aLocation;
		  yourself
]

{ #category : 'resolving' }
JsonnetNode >> beTail [
	"What I answer is the answer of the function around me, so a call in me can take the place of its call."

	
]

{ #category : 'desugaring' }
JsonnetNode >> desugaredInObject: aBoolean [
	"Answer the node that is evaluated in my place. aBoolean says whether an object is around me, so that $ has a meaning."

	self replaceNodes: [ :each | each desugaredInObject: aBoolean ]
]

{ #category : 'evaluating' }
JsonnetNode >> evaluateIn: aScope frame: aFrame [
	"Answer my value for the variables of aScope. aFrame is the entry of the stack that this belongs to."

	^ self subclassResponsibility
]

{ #category : 'private' }
JsonnetNode >> fail: aString [

	JsonnetStaticError signal: aString at: location
]

{ #category : 'accessing' }
JsonnetNode >> freeNames [
	"Answer the names of the variables I use and do not bind."

	| names |
	names := Set new.
	self nodesDo: [ :each | names addAll: each freeNames ].
	^ names
]

{ #category : 'initialization' }
JsonnetNode >> initialize [

	super initialize.
	location := JsonnetLocation unset
]

{ #category : 'testing' }
JsonnetNode >> isStringLiteral [

	^ false
]

{ #category : 'testing' }
JsonnetNode >> isVariable [

	^ false
]

{ #category : 'accessing' }
JsonnetNode >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetNode >> location: aLocation [

	location := aLocation
]

{ #category : 'enumerating' }
JsonnetNode >> nodesDo: aBlock [

	self replaceNodes: [ :each |
			aBlock value: each.
			each ]
]

{ #category : 'enumerating' }
JsonnetNode >> replaceNodes: aBlock [
	"Replace each expression I am made of by what aBlock answers for it, in the order of the reference implementation. This order decides which of two errors is reported."

	
]

{ #category : 'resolving' }
JsonnetNode >> resolveIn: aStaticScope [
	"Look up my variables, and answer the node to evaluate, which is another one only for a variable that no scope binds."

	self replaceNodes: [ :each | each resolveIn: aStaticScope ]
]

{ #category : 'evaluating' }
JsonnetNode >> thunkNamed: aString in: aScope [
	"Answer a thunk for my value. Nothing is evaluated yet."

	^ JsonnetThunk named: aString body: self scope: aScope
]
