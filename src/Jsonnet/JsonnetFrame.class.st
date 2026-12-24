"
I am an entry of the evaluation stack: some code that started because of what stands at my location.

My context is what the code belongs to: a thunk, a function or a layer of an object. It gives me my name in a stack trace. The names it can have are looked up only when an error happens, in the scopes that I keep for this:

- outerScope is the one that my context sees;
- callerScope is the one where the evaluation of my parent was when it started me.

My depth counts the frames below me and is limited, so an endless recursion is reported and does not fill the memory.
"
Class {
	#name : 'JsonnetFrame',
	#superclass : 'Object',
	#instVars : [
		'machine',
		'parent',
		'depth',
		'location',
		'context',
		'outerScope',
		'callerScope',
		'isTailCall'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'instance creation' }
JsonnetFrame class >> on: aMachine [
	"Answer the bottom of the stack of a run."

	^ self basicNew
		  setMachine: aMachine;
		  yourself
]

{ #category : 'testing' }
JsonnetFrame >> beTailCall [

	isTailCall := true
]

{ #category : 'checking' }
JsonnetFrame >> booleanFrom: aValue at: aLocation [
	"Answer the value of a condition, which must be a boolean."

	(aValue == true or: [ aValue == false ]) ifFalse: [
		self fail: ('condition must be boolean, got {1}.' format: { aValue jsonnetType }) at: aLocation ].
	^ aValue
]

{ #category : 'evaluating' }
JsonnetFrame >> callAt: aLocation context: aContext from: aScope [
	"Answer a frame on top of me for aContext, which the code at aLocation needs. The variables that this code sees are those of aScope."

	machine enterAt: aLocation in: self.
	^ self class basicNew
		  setParent: self
		  location: aLocation
		  context: aContext
		  callerScope: aScope
]

{ #category : 'accessing' }
JsonnetFrame >> callerScope [

	^ callerScope
]

{ #category : 'tracing' }
JsonnetFrame >> contextName [

	^ context traceNameIn: self
]

{ #category : 'accessing' }
JsonnetFrame >> depth [

	^ depth
]

{ #category : 'errors' }
JsonnetFrame >> fail: aString at: aLocation [
	"Stop the run."

	JsonnetRuntimeError signal: aString trace: (self traceFrom: aLocation)
]

{ #category : 'accessing' }
JsonnetFrame >> freeNames [
	"Answer the names that what I evaluate uses from its outer scope."

	^ context freeNames
]

{ #category : 'tracing' }
JsonnetFrame >> is: aThunk nameOf: anObject [
	"The standard library has no cell, and a scope that is being made has empty ones."

	^ aThunk isNotNil and: [ aThunk isEvaluated and: [ anObject isValue: aThunk value ] ]
]

{ #category : 'testing' }
JsonnetFrame >> isTailCall [
	"Answer whether I run a function that was called with tailstrict. A call that ends this function takes my place."

	^ isTailCall
]

{ #category : 'accessing' }
JsonnetFrame >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetFrame >> machine [

	^ machine
]

{ #category : 'tracing' }
JsonnetFrame >> nameOf: anObject [
	"Answer the name of a variable that the code that started me sees, and whose value is anObject. The outermost one wins, as in the reference implementation."

	^ (parent nameOf: anObject seenFrom: callerScope) ifNil: [ 'anonymous' ]
]

{ #category : 'tracing' }
JsonnetFrame >> nameOf: anObject seenFrom: aScope [

	| name scope |
	scope := aScope.
	[ scope isNil or: [ scope == outerScope ] ] whileFalse: [
			scope namesAndCellsDo: [ :each :cell | (self is: cell nameOf: anObject) ifTrue: [ name := each ] ].
			scope := scope parent ].
	outerScope ifNil: [ ^ name ].
	context freeNames do: [ :each | (self is: (outerScope cellNamed: each) nameOf: anObject) ifTrue: [ name := each ] ].
	^ name
]

{ #category : 'checking' }
JsonnetFrame >> number: aFloat at: aLocation [
	"Answer aFloat, the result of an operation, which must be a finite number."

	aFloat - aFloat = 0.0 ifTrue: [ ^ aFloat ].
	self
		fail: (aFloat isNaN
				 ifTrue: [ 'not a number' ]
				 ifFalse: [ 'overflow' ])
		at: aLocation
]

{ #category : 'accessing' }
JsonnetFrame >> outerScope [
	"Answer the scope in which what I evaluate was written."

	^ outerScope
]

{ #category : 'accessing' }
JsonnetFrame >> parent [

	^ parent
]

{ #category : 'initialization' }
JsonnetFrame >> setMachine: aMachine [

	machine := aMachine.
	depth := 0.
	location := JsonnetLocation unset.
	isTailCall := false
]

{ #category : 'initialization' }
JsonnetFrame >> setParent: aFrame location: aLocation context: aContext callerScope: aScope [

	parent := aFrame.
	machine := aFrame machine.
	depth := aFrame depth + 1.
	location := aLocation.
	context := aContext.
	outerScope := aContext outerScope.
	callerScope := aScope.
	isTailCall := false
]

{ #category : 'checking' }
JsonnetFrame >> stringOf: aValue at: aLocation in: aScope [
	"Answer the text that aValue has as a part of a string. aLocation is where an error in it is reported."

	^ aValue jsonnetType == #string
		  ifTrue: [ aValue ]
		  ifFalse: [
				  JsonnetJSONWriter
					  stringOf: aValue
					  at: aLocation
					  in: aScope
					  frame: self ]
]

{ #category : 'evaluating' }
JsonnetFrame >> tailCallAt: aLocation context: aContext from: aScope [
	"The same, for code that ends the function I run."

	^ isTailCall
		  ifTrue: [ parent callAt: aLocation context: aContext from: callerScope ]
		  ifFalse: [ self callAt: aLocation context: aContext from: aScope ]
]

{ #category : 'tracing' }
JsonnetFrame >> traceFrom: aLocation [
	"Answer the lines of the stack trace of an error at aLocation. The name of what a frame evaluates goes on the line above that of its own location. A frame without a location has no line."

	| trace frame |
	trace := OrderedCollection with: (JsonnetTraceLine new
			          location: aLocation;
			          yourself).
	frame := self.
	[ frame parent isNil ] whileFalse: [
			trace last name: frame contextName.
			frame location isShown ifTrue: [
					trace add: (JsonnetTraceLine new
							 location: frame location;
							 yourself) ].
			frame := frame parent ].
	^ trace asArray
]
