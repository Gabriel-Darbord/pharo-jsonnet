"
I am a function: function(x, y=2) x + y. Desugaring makes one of me from local f(x) = x and from the method { f(x): x } too.
"
Class {
	#name : 'JsonnetFunctionNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'parameters',
		'body'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetFunctionNode >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetFunctionNode >> body: aNode [

	body := aNode
]

{ #category : 'resolving' }
JsonnetFunctionNode >> checkParameters [

	| names |
	names := Set new.
	parameters do: [ :each |
			(names includes: each name) ifTrue: [ self fail: 'Duplicate function parameter: ' , each name ].
			names add: each name ]
]

{ #category : 'accessing' }
JsonnetFunctionNode >> freeNames [

	^ super freeNames
		  removeAllFoundIn: self parameterNames;
		  yourself
]

{ #category : 'accessing' }
JsonnetFunctionNode >> parameterNames [

	^ parameters collect: [ :each | each name ]
]

{ #category : 'accessing' }
JsonnetFunctionNode >> parameters [

	^ parameters
]

{ #category : 'accessing' }
JsonnetFunctionNode >> parameters: aCollection [

	parameters := aCollection
]

{ #category : 'enumerating' }
JsonnetFunctionNode >> replaceNodes: aBlock [

	body := aBlock value: body.
	parameters do: [ :each | each replaceNodes: aBlock ]
]

{ #category : 'resolving' }
JsonnetFunctionNode >> resolveIn: aStaticScope [

	self checkParameters.
	super resolveIn: (aStaticScope scopeWith: self parameterNames).
	body beTail
]
