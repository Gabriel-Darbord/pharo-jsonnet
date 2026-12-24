"
I am the result of a native function for an argument, such as an element of std.makeArray(3, std.sqrt). A function of a program needs no such thunk: its body is evaluated as any other expression.
"
Class {
	#name : 'JsonnetApplicationThunk',
	#superclass : 'JsonnetThunk',
	#instVars : [
		'function',
		'arguments'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetApplicationThunk class >> named: aString function: aFunction arguments: thunks [

	^ (self named: aString body: nil scope: JsonnetScope root) setFunction: aFunction arguments: thunks
]

{ #category : 'initialization' }
JsonnetApplicationThunk >> setFunction: aFunction arguments: thunks [

	function := aFunction.
	arguments := thunks
]

{ #category : 'evaluating' }
JsonnetApplicationThunk >> valueOn: aFrame [

	scope ifNil: [ ^ value ].
	value := function applyTo: arguments on: aFrame.
	scope := nil.
	^ value
]
