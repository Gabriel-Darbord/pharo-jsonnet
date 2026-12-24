"
I am an expression whose value is computed in another frame: the use of a variable, the index of an object, a call or an import.

When I am in tail position, my answer is that of the function around me. The frame I enter can then take the place of the one of a function that was called with tailstrict, so that a loop written as such calls does not grow the stack.
"
Class {
	#name : 'JsonnetEnteringNode',
	#superclass : 'JsonnetNode',
	#instVars : [
		'isTail'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'resolving' }
JsonnetEnteringNode >> beTail [

	isTail := true
]

{ #category : 'evaluating' }
JsonnetEnteringNode >> frameFor: aContext in: aScope on: aFrame [
	"Answer the frame that evaluates what I need."

	^ isTail
		  ifTrue: [ aFrame tailCallAt: location context: aContext from: aScope ]
		  ifFalse: [ aFrame callAt: location context: aContext from: aScope ]
]

{ #category : 'initialization' }
JsonnetEnteringNode >> initialize [

	super initialize.
	isTail := false
]

{ #category : 'testing' }
JsonnetEnteringNode >> isTail [
	"Answer whether my answer is that of the function around me."

	^ isTail
]
