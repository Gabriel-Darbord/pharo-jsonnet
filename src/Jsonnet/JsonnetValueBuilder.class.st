"
I make ordinary Pharo values: strings, booleans, nil, arrays, and an OrderedDictionary for an object, whose keys are sorted by code point.

A number without a fraction becomes an Integer when a double can hold every integer around it, and stays a Float otherwise.
"
Class {
	#name : 'JsonnetValueBuilder',
	#superclass : 'Object',
	#instVars : [
		'machine',
		'size'
	],
	#category : 'Jsonnet-Results',
	#package : 'Jsonnet',
	#tag : 'Results'
}

{ #category : 'instance creation' }
JsonnetValueBuilder class >> on: aMachine [
	"Answer a builder whose size counts against the limits of aMachine."

	^ self new
		  setMachine: aMachine;
		  yourself
]

{ #category : 'private' }
JsonnetValueBuilder >> arrayFor: anArray at: aLocation frame: aFrame [

	^ anArray collect: [ :each |
			  | frame |
			  frame := aFrame callAt: aLocation context: each from: nil.
			  self valueOf: (each valueOn: frame) at: (each locationOr: aLocation) frame: frame ]
]

{ #category : 'private' }
JsonnetValueBuilder >> dictionaryFor: anObject at: aLocation frame: aFrame [

	| dictionary |
	anObject checkAssertionsAt: aLocation in: nil frame: aFrame.
	dictionary := OrderedDictionary new.
	(anObject fieldNamesWithHidden: false) do: [ :name |
			self grow: name size at: aLocation frame: aFrame.
			anObject
				valueOf: name
				at: aLocation
				in: nil
				frame: aFrame
				do: [ :value :location :frame | dictionary at: name put: (self valueOf: value at: location frame: frame) ] ].
	^ dictionary
]

{ #category : 'private' }
JsonnetValueBuilder >> grow: aNumber at: aLocation frame: aFrame [

	size := size + aNumber.
	machine checkOutput: size at: aLocation in: aFrame
]

{ #category : 'private' }
JsonnetValueBuilder >> numberFor: aFloat [
	"Answer an Integer when nothing is lost. Zero with a minus sign, and numbers that are so large that a double skips integers, stay as they are."

	aFloat fractionPart = 0.0 ifFalse: [ ^ aFloat ].
	aFloat abs >= 9007199254740992.0 ifTrue: [ ^ aFloat ].
	(aFloat = 0.0 and: [ aFloat signBit = 1 ]) ifTrue: [ ^ aFloat ].
	^ aFloat truncated
]

{ #category : 'initialization' }
JsonnetValueBuilder >> setMachine: aMachine [

	machine := aMachine.
	size := 0
]

{ #category : 'building' }
JsonnetValueBuilder >> valueOf: aValue at: aLocation frame: aFrame [
	"Answer the ordinary value for aValue, which the code at aLocation needs."

	| type |
	type := aValue jsonnetType.
	self grow: 1 at: aLocation frame: aFrame.
	type == #number ifTrue: [ ^ self numberFor: aValue ].
	type == #object ifTrue: [ ^ self dictionaryFor: aValue at: aLocation frame: aFrame ].
	type == #array ifTrue: [ ^ self arrayFor: aValue at: aLocation frame: aFrame ].
	type == #function ifTrue: [ aFrame fail: 'couldn''t manifest function in JSON output.' at: aLocation ].
	type == #string ifTrue: [ self grow: aValue size at: aLocation frame: aFrame ].
	^ aValue
]
