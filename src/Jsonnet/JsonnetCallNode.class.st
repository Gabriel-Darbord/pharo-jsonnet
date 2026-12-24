"
I am a call: f(1, y=2), or f(1) tailstrict. The arguments with a name come after the others.
"
Class {
	#name : 'JsonnetCallNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'target',
		'arguments',
		'isTailStrict',
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
JsonnetCallNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
JsonnetCallNode >> arguments: aCollection [

	arguments := aCollection
]

{ #category : 'resolving' }
JsonnetCallNode >> beTail [

	isTail := true
]

{ #category : 'initialization' }
JsonnetCallNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetCallNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]

{ #category : 'accessing' }
JsonnetCallNode >> isTailStrict [

	^ isTailStrict
]

{ #category : 'accessing' }
JsonnetCallNode >> isTailStrict: aBoolean [

	isTailStrict := aBoolean
]

{ #category : 'instance creation' }
JsonnetCallNode >> ofStandard: aString with: nodes [
	"Make me a call of a function of the standard library."

	target := JsonnetIndexNode new
		          target: JsonnetStandardNode new;
		          index: (JsonnetLiteralNode new
				           value: aString;
				           yourself);
		          yourself.
	arguments := nodes collect: [ :each |
			             JsonnetArgument new
				             expression: each;
				             yourself ].
	isTailStrict := false
]

{ #category : 'enumerating' }
JsonnetCallNode >> replaceNodes: aBlock [

	target := aBlock value: target.
	arguments do: [ :each | each replaceNodes: aBlock ]
]

{ #category : 'accessing' }
JsonnetCallNode >> target [

	^ target
]

{ #category : 'accessing' }
JsonnetCallNode >> target: aNode [

	target := aNode
]
