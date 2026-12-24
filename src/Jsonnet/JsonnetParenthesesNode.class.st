"
I am an expression between parentheses. Desugaring takes them away.
"
Class {
	#name : 'JsonnetParenthesesNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'expression'
	],
	#category : 'Jsonnet-Syntax',
	#package : 'Jsonnet',
	#tag : 'Syntax'
}

{ #category : 'desugaring' }
JsonnetParenthesesNode >> desugaredInObject: aBoolean [

	^ expression desugaredInObject: aBoolean
]

{ #category : 'accessing' }
JsonnetParenthesesNode >> expression [

	^ expression
]

{ #category : 'accessing' }
JsonnetParenthesesNode >> expression: aNode [

	expression := aNode
]

{ #category : 'enumerating' }
JsonnetParenthesesNode >> replaceNodes: aBlock [

	expression := aBlock value: expression
]
