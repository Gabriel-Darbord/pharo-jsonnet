"
I am a function that a program defines, with the scope of the place where it was written. My scope also says what self is in me.
"
Class {
	#name : 'JsonnetClosure',
	#superclass : 'JsonnetFunction',
	#instVars : [
		'node',
		'scope'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'calling' }
JsonnetClosure >> applyTo: thunks on: aFrame [

	^ self run: (self scopeWith: thunks) on: aFrame
]

{ #category : 'binding' }
JsonnetClosure >> bindDefaultsIn: callScope at: aLocation frame: aFrame [
	"A default value sees all the parameters."

	node parameters withIndexDo: [ :each :index |
			(callScope at: index) ifNil: [
					each defaultValue ifNil: [ self failUnbound: each name at: aLocation frame: aFrame ].
					callScope at: index put: (each defaultValue thunkNamed: each name in: callScope) ] ]
]

{ #category : 'calling' }
JsonnetClosure >> call: aCallNode in: aScope frame: aFrame [
	"A call that ends a function which was called with tailstrict waits until that function is gone."

	| callScope frame |
	callScope := JsonnetScope parent: scope names: self parameterNames.
	self
		bindArgumentsOf: aCallNode
		in: aScope
		into: callScope
		frame: aFrame.
	self bindDefaultsIn: callScope at: aCallNode location frame: aFrame.
	frame := aCallNode frameFor: self in: aScope on: aFrame.
	aCallNode isTailStrict ifTrue: [
			self evaluateArgumentsOf: aCallNode in: callScope frame: frame.
			frame beTailCall ].
	(aCallNode isTail and: [ aFrame isTailCall ]) ifFalse: [ ^ self run: callScope on: frame ].
	aFrame machine pendingCall: (JsonnetTailCall new
			 closure: self;
			 scope: callScope;
			 frame: frame;
			 yourself).
	^ nil
]

{ #category : 'tracing' }
JsonnetClosure >> freeNames [

	^ node freeNames
]

{ #category : 'accessing' }
JsonnetClosure >> node [

	^ node
]

{ #category : 'accessing' }
JsonnetClosure >> node: aNode [

	node := aNode
]

{ #category : 'tracing' }
JsonnetClosure >> outerScope [

	^ scope
]

{ #category : 'accessing' }
JsonnetClosure >> parameterNames [

	^ node parameterNames
]

{ #category : 'calling' }
JsonnetClosure >> run: callScope on: aFrame [
	"Evaluate my body, and then the calls that it left waiting, one after the other."

	| value call |
	value := node body evaluateIn: callScope frame: aFrame.
	aFrame isTailCall ifFalse: [ ^ value ].
	[ (call := aFrame machine takePendingCall) isNil ] whileFalse: [ value := call evaluate ].
	^ value
]

{ #category : 'accessing' }
JsonnetClosure >> scope [

	^ scope
]

{ #category : 'accessing' }
JsonnetClosure >> scope: aScope [

	scope := aScope
]

{ #category : 'binding' }
JsonnetClosure >> scopeWith: thunks [
	"Answer the scope of a call with a thunk for each parameter."

	| callScope |
	callScope := JsonnetScope parent: scope names: self parameterNames.
	thunks withIndexDo: [ :each :index | callScope at: index put: each ].
	^ callScope
]

{ #category : 'calling' }
JsonnetClosure >> thunkNamed: aString applyingTo: thunks [

	^ node body thunkNamed: aString in: (self scopeWith: thunks)
]

{ #category : 'tracing' }
JsonnetClosure >> traceNameIn: aFrame [

	^ 'function <{1}>' format: { (aFrame nameOf: self) }
]
