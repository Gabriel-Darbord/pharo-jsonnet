"
I am a call: f(1, y=2), or f(1) tailstrict. The arguments with a name come after the others.
"
Class {
	#name : 'JsonnetCallNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'target',
		'arguments',
		'isTailStrict'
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

{ #category : 'evaluating' }
JsonnetCallNode >> evaluateIn: aScope frame: aFrame [

	| function |
	function := target evaluateIn: aScope frame: aFrame.
	function jsonnetType == #function ifFalse: [
		aFrame fail: ('only functions can be called, got {1}' format: { function jsonnetType }) at: location ].
	^ function call: self in: aScope frame: aFrame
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
