"
I am the row of an element of an array.
"
Class {
	#name : 'JsonnetInspectedElement',
	#superclass : 'JsonnetInspectedPart',
	#instVars : [
		'thunk',
		'index'
	],
	#category : 'Jsonnet-Inspector-Inspector',
	#package : 'Jsonnet-Inspector',
	#tag : 'Inspector'
}

{ #category : 'evaluating' }
JsonnetInspectedElement >> computeOn: aFrame [

	thunk valueAt: self location in: nil frame: aFrame
]

{ #category : 'accessing' }
JsonnetInspectedElement >> knownValueIfUnknown: aBlock [

	^ thunk isEvaluated
		  ifTrue: [ thunk value ]
		  ifFalse: [ aBlock value ]
]

{ #category : 'accessing' }
JsonnetInspectedElement >> name [

	^ '[{1}]' format: { index }
]

{ #category : 'accessing' }
JsonnetInspectedElement >> originText [

	^ (thunk locationOr: JsonnetLocation unset) printString
]

{ #category : 'initialization' }
JsonnetInspectedElement >> setThunk: aThunk index: aNumber result: aResult [

	self setResult: aResult.
	thunk := aThunk.
	index := aNumber
]
