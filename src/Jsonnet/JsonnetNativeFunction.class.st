"
I am a function of the standard library that is written in Pharo. All my arguments are evaluated before I run.
"
Class {
	#name : 'JsonnetNativeFunction',
	#superclass : 'JsonnetFunction',
	#instVars : [
		'name',
		'parameterNames',
		'selector',
		'parameterTypes'
	],
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'calling' }
JsonnetNativeFunction >> applyTo: thunks on: aFrame [

	| callScope |
	callScope := JsonnetScope parent: nil names: parameterNames.
	thunks withIndexDo: [ :each :index |
			callScope at: index put: each.
			each valueAt: aFrame location in: callScope frame: aFrame ].
	^ self runIn: callScope at: aFrame location frame: aFrame
]

{ #category : 'binding' }
JsonnetNativeFunction >> argumentNameAt: index [

	^ nil
]

{ #category : 'calling' }
JsonnetNativeFunction >> call: aCallNode in: aScope frame: aFrame [
	"I have no frame of my own: my errors are those of the call."

	| callScope |
	callScope := JsonnetScope parent: aScope names: parameterNames.
	self
		bindArgumentsOf: aCallNode
		in: aScope
		into: callScope
		frame: aFrame.
	1 to: self arity do: [ :index |
	(callScope at: index) ifNil: [ self failUnbound: (parameterNames at: index) at: aCallNode location frame: aFrame ] ].
	self evaluateArgumentsOf: aCallNode in: callScope frame: aFrame.
	^ self runIn: callScope at: aCallNode location frame: aFrame
]

{ #category : 'calling' }
JsonnetNativeFunction >> checkTypesOf: arguments at: aLocation frame: aFrame [
	"Without types, the function checks its arguments itself."

	| types |
	parameterTypes ifEmpty: [ ^ self ].
	types := arguments collect: [ :each | each jsonnetType ].
	types = parameterTypes ifTrue: [ ^ self ].
	aFrame
		fail: ('Builtin function {1} expected ({2}) but got ({3})' format: {
					 name.
					 (', ' join: parameterTypes).
					 (', ' join: types) })
		at: aLocation
]

{ #category : 'tracing' }
JsonnetNativeFunction >> freeNames [

	^ #(  )
]

{ #category : 'accessing' }
JsonnetNativeFunction >> name [

	^ name
]

{ #category : 'accessing' }
JsonnetNativeFunction >> name: aString [

	name := aString
]

{ #category : 'tracing' }
JsonnetNativeFunction >> outerScope [

	^ nil
]

{ #category : 'accessing' }
JsonnetNativeFunction >> parameterNames [

	^ parameterNames
]

{ #category : 'accessing' }
JsonnetNativeFunction >> parameterNames: aCollection [

	parameterNames := aCollection
]

{ #category : 'accessing' }
JsonnetNativeFunction >> parameterTypes [

	^ parameterTypes
]

{ #category : 'accessing' }
JsonnetNativeFunction >> parameterTypes: aCollection [

	parameterTypes := aCollection
]

{ #category : 'calling' }
JsonnetNativeFunction >> runIn: callScope at: aLocation frame: aFrame [
	"All the cells of callScope are evaluated."

	| arguments |
	arguments := (1 to: self arity) collect: [ :index | (callScope at: index) value ].
	self checkTypesOf: arguments at: aLocation frame: aFrame.
	^ (JsonnetNativeCall new
		   name: name;
		   location: aLocation;
		   frame: aFrame;
		   scope: callScope;
		   yourself) perform: selector withArguments: arguments
]

{ #category : 'accessing' }
JsonnetNativeFunction >> selector [

	^ selector
]

{ #category : 'accessing' }
JsonnetNativeFunction >> selector: aSymbol [

	selector := aSymbol
]

{ #category : 'calling' }
JsonnetNativeFunction >> thunkNamed: aString applyingTo: thunks [

	^ JsonnetApplicationThunk named: aString function: self arguments: thunks
]

{ #category : 'tracing' }
JsonnetNativeFunction >> traceNameIn: aFrame [

	^ 'builtin function <std:{1}>' format: { name }
]
