"
I am an assertion of an object: { assert self.a > 1 : ""too small"" }.
"
Class {
	#name : 'JsonnetAssertMember',
	#superclass : 'JsonnetMember',
	#instVars : [
		'message'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetAssertMember >> assertion [
	"Answer a condition that signals an error when it is false. The error stands where the message does."

	| text |
	text := message ifNil: [
			        (JsonnetLiteralNode at: location)
				        value: 'Object assertion failed.';
				        yourself ].
	^ ((JsonnetConditionalNode at: location)
		   condition: body;
		   thenBranch: (JsonnetLiteralNode new
				    value: true;
				    yourself);
		   elseBranch: ((JsonnetErrorNode at: text location)
				    expression: text;
				    yourself);
		   yourself) desugaredInObject: true
]

{ #category : 'testing' }
JsonnetAssertMember >> isAssertion [

	^ true
]

{ #category : 'accessing' }
JsonnetAssertMember >> message [

	^ message
]

{ #category : 'accessing' }
JsonnetAssertMember >> message: aNode [

	message := aNode
]
