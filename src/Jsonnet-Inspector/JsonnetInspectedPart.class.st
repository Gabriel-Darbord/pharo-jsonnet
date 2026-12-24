"
I am a row of the inspector of a result: a field of an object or an element of an array.

I show what the run knows already. I evaluate my value only when I am asked to, with #evaluate, and then the parts of the program that it does not need stay as they are.
"
Class {
	#name : 'JsonnetInspectedPart',
	#superclass : 'Object',
	#instVars : [
		'result',
		'failure',
		'parts'
	],
	#category : 'Jsonnet-Inspector-Inspector',
	#package : 'Jsonnet-Inspector',
	#tag : 'Inspector'
}

{ #category : 'instance creation' }
JsonnetInspectedPart class >> partsOf: aValue in: aResult [
	"Answer the rows for what aValue is made of. Nothing is evaluated."

	aValue jsonnetType == #object ifTrue: [
		^ (aValue fieldNamesWithHidden: true) collect: [ :each | JsonnetInspectedField new setObject: aValue name: each result: aResult ] ].
	aValue jsonnetType == #array ifTrue: [
		^ aValue withIndexCollect: [ :each :index | JsonnetInspectedElement new setThunk: each index: index - 1 result: aResult ] ].
	^ #(  )
]

{ #category : 'evaluating' }
JsonnetInspectedPart >> computeOn: aFrame [
	"Evaluate my value, as the program does when it asks for it."

	self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetInspectedPart >> evaluate [
	"Evaluate my value. If this fails, I show the error."

	failure := nil.
	[ self computeOn: result machine rootFrame ]
		on: JsonnetError
		do: [ :error | failure := error ]
]

{ #category : 'accessing' }
JsonnetInspectedPart >> knownValueIfUnknown: aBlock [
	"Answer my value if it was evaluated already, or the value of aBlock."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JsonnetInspectedPart >> location [
	"Answer the place that a trace shows for what the inspector asked."

	^ JsonnetLocation named: 'Inspector'
]

{ #category : 'accessing' }
JsonnetInspectedPart >> name [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetInspectedPart >> originText [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JsonnetInspectedPart >> overriddenText [

	^ ''
]

{ #category : 'accessing' }
JsonnetInspectedPart >> parts [
	"Answer the rows below me. There are none until my value is known. I keep them, since they know their errors."

	^ parts ifNil: [ parts := JsonnetInspectedPart partsOf: (self knownValueIfUnknown: [ ^ #(  ) ]) in: result ]
]

{ #category : 'initialization' }
JsonnetInspectedPart >> setResult: aResult [

	result := aResult
]

{ #category : 'accessing' }
JsonnetInspectedPart >> textOf: aValue [
	"Answer a short text. An object and an array say only their size, since a text of them would evaluate them."

	| type |
	type := aValue jsonnetType.
	type == #object ifTrue: [ ^ 'object with {1} fields' format: { (aValue fieldNamesWithHidden: true) size } ].
	type == #array ifTrue: [ ^ 'array with {1} elements' format: { aValue size } ].
	type == #function ifTrue: [ ^ 'function' ].
	^ JsonnetJSONWriter stringOf: aValue at: self location frame: result machine rootFrame
]

{ #category : 'accessing' }
JsonnetInspectedPart >> valueText [

	failure ifNotNil: [ ^ 'error: ' , failure messageText ].
	^ self textOf: (self knownValueIfUnknown: [ ^ 'not evaluated' ])
]

{ #category : 'accessing' }
JsonnetInspectedPart >> visibilityText [

	^ ''
]
