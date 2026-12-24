"
I am an assertion before an expression: assert x > 1 : ""too small""; x. Desugaring makes me a condition.
"
Class {
	#name : 'JsonnetAssertNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'condition',
		'message',
		'body'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
JsonnetAssertNode >> body [

	^ body
]

{ #category : 'accessing' }
JsonnetAssertNode >> body: aNode [

	body := aNode
]

{ #category : 'accessing' }
JsonnetAssertNode >> condition [

	^ condition
]

{ #category : 'accessing' }
JsonnetAssertNode >> condition: aNode [

	condition := aNode
]

{ #category : 'desugaring' }
JsonnetAssertNode >> desugaredInObject: aBoolean [
	"assert a : b; c is if a then c else error b."

	message := message ifNil: [
			           JsonnetLiteralNode new
				           value: 'Assertion failed.';
				           yourself ].
	super desugaredInObject: aBoolean.
	^ (JsonnetConditionalNode at: location)
		  condition: condition;
		  thenBranch: body;
		  elseBranch: ((JsonnetErrorNode at: location)
				   expression: message;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
JsonnetAssertNode >> message [

	^ message
]

{ #category : 'accessing' }
JsonnetAssertNode >> message: aNode [

	message := aNode
]

{ #category : 'enumerating' }
JsonnetAssertNode >> replaceNodes: aBlock [

	condition := aBlock value: condition.
	message := aBlock value: message.
	body := aBlock value: body
]
