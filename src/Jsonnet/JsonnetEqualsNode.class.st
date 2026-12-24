"
I am `==` after the desugaring: a call of std.equals with tailstrict. I answer for numbers, strings, booleans and null myself, and leave arrays and objects to the definition in the library.
"
Class {
	#name : 'JsonnetEqualsNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'left',
		'right'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetEqualsNode >> evaluateIn: aScope frame: aFrame [
	"Both operands are evaluated in the frame of the function, the left one first."

	| function scope frame a b type |
	function := aFrame machine equality.
	scope := function scopeWith: {
			         (left thunkNamed: 'a' in: aScope).
			         (right thunkNamed: 'b' in: aScope) }.
	frame := self frameFor: function in: aScope on: aFrame.
	a := (scope at: 1) valueAt: location in: scope frame: frame.
	b := (scope at: 2) valueAt: location in: scope frame: frame.
	type := a jsonnetType.
	type == b jsonnetType ifFalse: [ ^ false ].
	(#( number string boolean null ) includes: type) ifTrue: [ ^ a = b ].
	frame beTailCall.
	^ function run: scope on: frame
]

{ #category : 'accessing' }
JsonnetEqualsNode >> left [

	^ left
]

{ #category : 'accessing' }
JsonnetEqualsNode >> left: aNode [

	left := aNode
]

{ #category : 'enumerating' }
JsonnetEqualsNode >> replaceNodes: aBlock [

	left := aBlock value: left.
	right := aBlock value: right
]

{ #category : 'accessing' }
JsonnetEqualsNode >> right [

	^ right
]

{ #category : 'accessing' }
JsonnetEqualsNode >> right: aNode [

	right := aNode
]
