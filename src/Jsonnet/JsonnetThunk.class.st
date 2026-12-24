"
I am a value that is computed when it is first needed, and never twice. Until then I have the expression and the scope it is evaluated in. Afterwards I have the value, and the scope can be collected.

My name is that of the variable I was made for, which a stack trace shows. My body stays, because an error in the output of my value has its location.
"
Class {
	#name : 'JsonnetThunk',
	#superclass : 'Object',
	#instVars : [
		'name',
		'body',
		'scope',
		'value'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetThunk class >> element: aValue [
	"Answer an element that a function of the library puts into an array."

	^ self named: self elementName value: aValue
]

{ #category : 'instance creation' }
JsonnetThunk class >> elementName [
	"Answer the name that the elements of an array have in a trace."

	^ 'array_element'
]

{ #category : 'instance creation' }
JsonnetThunk class >> named: aString body: aNode scope: aScope [

	^ self basicNew setName: aString body: aNode scope: aScope
]

{ #category : 'instance creation' }
JsonnetThunk class >> named: aString literal: aLiteralNode [
	"Answer the thunk of a literal, which has its value from the start."

	^ self basicNew setName: aString literal: aLiteralNode
]

{ #category : 'instance creation' }
JsonnetThunk class >> named: aString value: aValue [
	"Answer a thunk whose value is known."

	^ self basicNew setName: aString value: aValue
]

{ #category : 'tracing' }
JsonnetThunk >> freeNames [

	^ body ifNil: [ #(  ) ] ifNotNil: [ body freeNames ]
]

{ #category : 'testing' }
JsonnetThunk >> isEvaluated [

	^ scope isNil
]

{ #category : 'accessing' }
JsonnetThunk >> locationOr: aLocation [
	"Answer where my value is written, or aLocation when it comes from a function of the library."

	^ body ifNil: [ aLocation ] ifNotNil: [ body location ]
]

{ #category : 'accessing' }
JsonnetThunk >> name [

	^ name
]

{ #category : 'tracing' }
JsonnetThunk >> outerScope [

	^ scope
]

{ #category : 'initialization' }
JsonnetThunk >> setName: aString body: aNode scope: aScope [

	name := aString.
	body := aNode.
	scope := aScope
]

{ #category : 'initialization' }
JsonnetThunk >> setName: aString literal: aLiteralNode [

	name := aString.
	body := aLiteralNode.
	value := aLiteralNode value
]

{ #category : 'initialization' }
JsonnetThunk >> setName: aString value: aValue [

	name := aString.
	value := aValue
]

{ #category : 'tracing' }
JsonnetThunk >> traceNameIn: aFrame [
	"The argument of a function of the library has no name."

	^ name ifNil: [ '' ] ifNotNil: [ 'thunk <{1}>' format: { name } ]
]

{ #category : 'evaluating' }
JsonnetThunk >> value [
	"Answer my value, which must be known already."

	^ value
]

{ #category : 'evaluating' }
JsonnetThunk >> valueAt: aLocation in: aScope frame: aFrame [
	"Answer my value, which the code at aLocation needs."

	scope ifNil: [ ^ value ].
	^ self valueOn: (aFrame callAt: aLocation context: self from: aScope)
]

{ #category : 'evaluating' }
JsonnetThunk >> valueOn: aFrame [
	"Answer my value. aFrame was made for me."

	scope ifNil: [ ^ value ].
	value := body evaluateIn: scope frame: aFrame.
	scope := nil.
	^ value
]
