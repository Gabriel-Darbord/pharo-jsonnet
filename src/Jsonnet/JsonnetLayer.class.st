"
I am what one object expression adds to a JsonnetObject.
"
Class {
	#name : 'JsonnetLayer',
	#superclass : 'Object',
	#category : 'Jsonnet-Values',
	#package : 'Jsonnet',
	#tag : 'Values'
}

{ #category : 'assertions' }
JsonnetLayer >> assertionThunksIn: anObject at: index do: aBlock [
	"Evaluate aBlock with a thunk for each of my assertions."

	
]

{ #category : 'tracing' }
JsonnetLayer >> freeNames [

	^ #(  )
]

{ #category : 'assertions' }
JsonnetLayer >> hasAssertions [

	^ false
]

{ #category : 'fields' }
JsonnetLayer >> hasField: aString [

	^ self subclassResponsibility
]

{ #category : 'tracing' }
JsonnetLayer >> isValue: aValue [
	"Answer whether a variable with aValue gives me my name in a trace."

	^ aValue jsonnetType == #object and: [ aValue isMadeOnlyOf: self ]
]

{ #category : 'accessing' }
JsonnetLayer >> locationOf: aString or: aLocation [
	"Answer where the value of my field aString is written, or aLocation when it comes from no program."

	^ aLocation
]

{ #category : 'fields' }
JsonnetLayer >> originOf: aString [
	"Answer a JsonnetOrigin for my field aString."

	^ self subclassResponsibility
]

{ #category : 'tracing' }
JsonnetLayer >> outerScope [

	^ nil
]

{ #category : 'accessing' }
JsonnetLayer >> size [
	"Answer how many layers my fields stand for, me included."

	^ 1
]

{ #category : 'accessing' }
JsonnetLayer >> stepFor: aString [
	"Answer how far below me the search for the field aString goes on."

	^ 1
]

{ #category : 'tracing' }
JsonnetLayer >> traceNameIn: aFrame [

	^ 'object <{1}>' format: { (aFrame nameOf: self) }
]

{ #category : 'fields' }
JsonnetLayer >> valueOf: aString in: anObject at: index frame: aFrame [
	"Answer the value of my field aString, where self is anObject and I am its layer at index."

	^ self subclassResponsibility
]

{ #category : 'fields' }
JsonnetLayer >> visibilitiesDo: aBlock [
	"Evaluate aBlock with the name and the visibility of each of my fields."

	self subclassResponsibility
]
