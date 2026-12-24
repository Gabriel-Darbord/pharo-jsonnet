"
I am a function as a value. My subclasses are the functions a program defines and those of the standard library that are written in Pharo.
"
Class {
	#name : 'JsonnetFunction',
	#superclass : 'Object',
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'calling' }
JsonnetFunction >> applyTo: thunks on: aFrame [
	"Answer my answer for exactly as many thunks as I have parameters. aFrame was made for this."

	^ self subclassResponsibility
]

{ #category : 'binding' }
JsonnetFunction >> argumentNameAt: index [
	"Answer the name that an argument has in a trace."

	^ self parameterNames at: index
]

{ #category : 'accessing' }
JsonnetFunction >> arity [
	"Answer how many parameters I have, those with a default value included."

	^ self parameterNames size
]

{ #category : 'binding' }
JsonnetFunction >> bindArgumentsOf: aCallNode in: aScope into: callScope frame: aFrame [
	"Put a thunk for each argument into the cell of its parameter."

	aCallNode arguments withIndexDo: [ :each :index |
			| position |
			position := self positionOf: each at: index.
			position > self arity ifTrue: [
				aFrame fail: ('too many args, function has {1} parameter(s)' format: { self arity }) at: aCallNode location ].
			position = 0 ifTrue: [ aFrame fail: 'function has no parameter ' , each name at: aCallNode location ].
			(callScope at: position) ifNotNil: [
				aFrame fail: 'binding parameter a second time: ' , (self parameterNames at: position) at: aCallNode location ].
			callScope at: position put: (each expression thunkNamed: (self argumentNameAt: position) in: aScope) ]
]

{ #category : 'calling' }
JsonnetFunction >> call: aCallNode in: aScope frame: aFrame [
	"Answer my answer for the arguments of aCallNode, which are evaluated in aScope."

	^ self subclassResponsibility
]

{ #category : 'binding' }
JsonnetFunction >> evaluateArgumentsOf: aCallNode in: callScope frame: aFrame [
	"Evaluate the arguments in the order of the call, and then the default values."

	aCallNode arguments withIndexDo: [ :each :index |
		(callScope at: (self positionOf: each at: index)) valueAt: aCallNode location in: callScope frame: aFrame ].
	1 to: self arity do: [ :index | (callScope at: index) valueAt: aCallNode location in: callScope frame: aFrame ]
]

{ #category : 'binding' }
JsonnetFunction >> failUnbound: aString at: aLocation frame: aFrame [

	aFrame fail: ('function parameter {1} not bound in call.' format: { aString }) at: aLocation
]

{ #category : 'tracing' }
JsonnetFunction >> freeNames [
	"Answer the names that my code uses from my outer scope."

	^ self subclassResponsibility
]

{ #category : 'tracing' }
JsonnetFunction >> isValue: aValue [
	"Answer whether a variable with aValue gives me my name in a trace."

	^ aValue == self
]

{ #category : 'accessing' }
JsonnetFunction >> jsonnetType [

	^ #function
]

{ #category : 'tracing' }
JsonnetFunction >> outerScope [
	"Answer the scope in which I was written, or nil."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetFunction >> parameterNames [

	^ self subclassResponsibility
]

{ #category : 'binding' }
JsonnetFunction >> positionOf: anArgument at: index [

	^ anArgument name ifNil: [ index ] ifNotNil: [ :name | self parameterNames indexOf: name ]
]

{ #category : 'calling' }
JsonnetFunction >> thunkNamed: aString applyingTo: thunks [
	"Answer a thunk for my answer. Nothing is evaluated yet."

	^ self subclassResponsibility
]

{ #category : 'tracing' }
JsonnetFunction >> traceNameIn: aFrame [
	"Answer how a stack trace names me."

	^ self subclassResponsibility
]
