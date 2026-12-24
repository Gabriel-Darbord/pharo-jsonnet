"
I bind variables around an expression: local a = 1, b = a; a + b. Each binding sees all the others.
"
Class {
	#name : 'JsonnetLocalNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'bindings',
		'body',
		'boundNames'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetLocalNode >> beTail [

	body beTail
]

{ #category : 'accessing' }
JsonnetLocalNode >> bindings [

	^ bindings
]

{ #category : 'accessing' }
JsonnetLocalNode >> bindings: anArray [

	bindings := anArray.
	boundNames := anArray collect: [ :each | each name ]
]

{ #category : 'accessing' }
JsonnetLocalNode >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetLocalNode >> body: aNode [

	body := aNode
]

{ #category : 'accessing' }
JsonnetLocalNode >> boundNames [

	^ boundNames
]

{ #category : 'evaluating' }
JsonnetLocalNode >> evaluateIn: aScope frame: aFrame [

	| scope |
	scope := JsonnetScope parent: aScope names: boundNames.
	scope bind: bindings.
	^ body evaluateIn: scope frame: aFrame
]

{ #category : 'accessing' }
JsonnetLocalNode >> freeNames [

	^ super freeNames
		  removeAllFoundIn: self boundNames;
		  yourself
]

{ #category : 'enumerating' }
JsonnetLocalNode >> replaceNodes: aBlock [

	bindings do: [ :each | each replaceNodes: aBlock ].
	body := aBlock value: body
]

{ #category : 'resolving' }
JsonnetLocalNode >> resolveIn: aStaticScope [

	^ super resolveIn: (aStaticScope scopeWith: self boundNames)
]
