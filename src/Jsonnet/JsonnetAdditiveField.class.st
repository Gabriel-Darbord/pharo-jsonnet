"
I am a field written with `+:`.

My value is that of the same field below, with the operator `+` and my body, or my body alone when no object below has the field. My location is that of the object, where the reference implementation reports the errors of this addition.
"
Class {
	#name : 'JsonnetAdditiveField',
	#superclass : 'JsonnetField',
	#instVars : [
		'location'
	],
	#category : 'Jsonnet-Nodes',
	#package : 'Jsonnet',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
JsonnetAdditiveField >> evaluateIn: aScope named: aString frame: aFrame [

	| object below |
	object := aScope object.
	(object indexOfLayerWith: aString from: aScope layer + 1) = 0 ifTrue: [ ^ super evaluateIn: aScope named: aString frame: aFrame ].
	below := object
		         fieldNamed: aString
		         from: aScope layer + 1
		         for: self
		         in: aScope
		         frame: aFrame.
	^ (JsonnetAdditionNode at: location)
		  left: self;
		  right: body;
		  valueOf: below
		  with: (body evaluateIn: aScope frame: aFrame)
		  in: aScope
		  frame: aFrame
]

{ #category : 'evaluating' }
JsonnetAdditiveField >> frameFor: aContext in: aScope on: aFrame [
	"Answer the frame that evaluates the field below."

	^ aFrame callAt: location context: aContext from: aScope
]

{ #category : 'testing' }
JsonnetAdditiveField >> isAdditive [

	^ true
]

{ #category : 'accessing' }
JsonnetAdditiveField >> location [

	^ location
]

{ #category : 'accessing' }
JsonnetAdditiveField >> location: aLocation [

	location := aLocation
]

{ #category : 'accessing' }
JsonnetAdditiveField >> valueLocation [

	^ location
]
