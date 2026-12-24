"
I get a field of an object, an element of an array or a character of a string: a.b, a[""b""] or a[0].
"
Class {
	#name : 'JsonnetIndexNode',
	#superclass : 'JsonnetEnteringNode',
	#instVars : [
		'target',
		'index'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetIndexNode >> characterOf: aString in: aScope frame: aFrame [

	| position whole |
	position := index evaluateIn: aScope frame: aFrame.
	position isFloat ifFalse: [
		aFrame fail: ('string index must be a number, got {1}.' format: { position jsonnetType }) at: location ].
	whole := JsonnetNumber toLong: position.
	(whole >= 0 and: [ whole < aString size ]) ifFalse: [
			aFrame
				fail: ('string bounds error: {1} not within [0, {2})' format: {
							 whole.
							 aString size })
				at: location ].
	^ (aString at: whole + 1) asString
]

{ #category : 'evaluating' }
JsonnetIndexNode >> elementOf: anArray in: aScope frame: aFrame [

	| position whole thunk |
	position := index evaluateIn: aScope frame: aFrame.
	position jsonnetType == #string ifTrue: [
		aFrame fail: ('attempted index an array with string "{1}".' format: { (JsonnetJSONWriter escape: position) }) at: location ].
	position isFloat ifFalse: [ aFrame fail: ('array index must be number, got {1}.' format: { position jsonnetType }) at: location ].
	whole := position floor.
	(whole >= 0 and: [ whole < anArray size ]) ifFalse: [
			aFrame
				fail: ('array bounds error: {1} not within [0, {2})' format: {
							 (JsonnetNumber printShort: whole asFloat).
							 anArray size })
				at: location ].
	whole = position ifFalse: [ aFrame fail: 'array index was not integer: ' , (JsonnetNumber printShort: position) at: location ].
	thunk := anArray at: whole + 1.
	thunk isEvaluated ifTrue: [ ^ thunk value ].
	^ thunk valueOn: (self frameFor: thunk in: aScope on: aFrame)
]

{ #category : 'evaluating' }
JsonnetIndexNode >> evaluateIn: aScope frame: aFrame [

	| container type |
	container := target evaluateIn: aScope frame: aFrame.
	type := container jsonnetType.
	type == #object ifTrue: [ ^ self fieldOf: container in: aScope frame: aFrame ].
	type == #array ifTrue: [ ^ self elementOf: container in: aScope frame: aFrame ].
	type == #string ifTrue: [ ^ self characterOf: container in: aScope frame: aFrame ].
	aFrame fail: ('can only index objects, strings, and arrays, got {1}.' format: { type }) at: location
]

{ #category : 'evaluating' }
JsonnetIndexNode >> fieldOf: anObject in: aScope frame: aFrame [

	| name |
	anObject checkAssertionsAt: location in: aScope frame: aFrame.
	name := index evaluateIn: aScope frame: aFrame.
	name jsonnetType == #string ifFalse: [
		aFrame fail: ('object index must be string, got {1}.' format: { name jsonnetType }) at: location ].
	^ anObject
		  fieldNamed: name
		  from: 1
		  for: self
		  in: aScope
		  frame: aFrame
]

{ #category : 'accessing' }
JsonnetIndexNode >> index [

	^ index
]

{ #category : 'accessing' }
JsonnetIndexNode >> index: aNode [

	index := aNode
]

{ #category : 'enumerating' }
JsonnetIndexNode >> replaceNodes: aBlock [

	target := aBlock value: target.
	index := aBlock value: index
]

{ #category : 'accessing' }
JsonnetIndexNode >> target [

	^ target
]

{ #category : 'accessing' }
JsonnetIndexNode >> target: aNode [

	target := aNode
]
