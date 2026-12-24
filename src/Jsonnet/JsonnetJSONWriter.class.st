"
I write a value as JSON, as the reference implementation does, and evaluate what is not evaluated yet. This is what forces a whole result.

The fields of an object are sorted by code point. Hidden fields are left out, and a function has no JSON.
"
Class {
	#name : 'JsonnetJSONWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'isMultiline',
		'outerFrame',
		'outerScope'
	],
	#category : 'Jsonnet-Results',
	#package : 'Jsonnet',
	#tag : 'Results'
}

{ #category : 'writing' }
JsonnetJSONWriter class >> escape: aString [
	"Answer aString with the escapes of JSON, without quotes around it."

	(aString anySatisfy: [ :each | self isEscaped: each ]) ifFalse: [ ^ aString ].
	^ String streamContents: [ :stream | self writeEscaped: aString on: stream ]
]

{ #category : 'private' }
JsonnetJSONWriter class >> isEscaped: aCharacter [

	| code |
	code := aCharacter asInteger.
	code < 32 ifTrue: [ ^ true ].
	code < 127 ifTrue: [ ^ code = 34 or: [ code = 92 ] ].
	^ code <= 16r9F
]

{ #category : 'instance creation' }
JsonnetJSONWriter class >> on: aStream isMultiline: aBoolean [

	^ self new
		  setStream: aStream isMultiline: aBoolean;
		  yourself
]

{ #category : 'writing' }
JsonnetJSONWriter class >> stringOf: aValue at: aLocation frame: aFrame [
	"Answer the JSON of aValue on one line, as a value has it inside a string."

	^ self
		  stringOf: aValue
		  isMultiline: false
		  at: aLocation
		  frame: aFrame
]

{ #category : 'writing' }
JsonnetJSONWriter class >> stringOf: aValue at: aLocation in: aScope frame: aFrame [
	"Answer the JSON of aValue on one line, as a value has it inside a string. The code that needs it sees the variables of aScope."

	^ String streamContents: [ :stream |
			  (self on: stream isMultiline: false)
				  startIn: aScope frame: aFrame;
				  write: aValue
				  at: aLocation
				  frame: aFrame
				  indent: '' ]
]

{ #category : 'writing' }
JsonnetJSONWriter class >> stringOf: aValue isMultiline: aBoolean at: aLocation frame: aFrame [

	^ String streamContents: [ :stream |
			  (self on: stream isMultiline: aBoolean)
				  write: aValue
				  at: aLocation
				  frame: aFrame
				  indent: '' ]
]

{ #category : 'writing' }
JsonnetJSONWriter class >> write: aString on: aStream [
	"Write aString between quotes."

	aStream
		nextPut: $";
		nextPutAll: (self escape: aString);
		nextPut: $"
]

{ #category : 'private' }
JsonnetJSONWriter class >> writeEscape: code on: aStream [

	| index |
	aStream nextPut: $\.
	index := #[ 34 92 8 12 10 13 9 ] indexOf: code.
	index > 0 ifTrue: [ ^ aStream nextPut: ('"\bfnrt' at: index) ].
	aStream
		nextPut: $u;
		nextPutAll: (code printPaddedWith: $0 to: 4 base: 16) asLowercase
]

{ #category : 'private' }
JsonnetJSONWriter class >> writeEscaped: aString on: aStream [

	aString do: [ :each |
			(self isEscaped: each)
				ifTrue: [ self writeEscape: each asInteger on: aStream ]
				ifFalse: [ aStream nextPut: each ] ]
]

{ #category : 'private' }
JsonnetJSONWriter >> indentAfter: aString [

	^ isMultiline
		  ifTrue: [ aString , '   ' ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
JsonnetJSONWriter >> scopeOf: aFrame [
	"Answer the variables that the code of aFrame sees. A value inside another one is asked for by no code."

	^ aFrame == outerFrame ifTrue: [ outerScope ]
]

{ #category : 'private' }
JsonnetJSONWriter >> separate [

	stream nextPut: $,.
	stream nextPut: (isMultiline
			 ifTrue: [ Character lf ]
			 ifFalse: [ Character space ])
]

{ #category : 'initialization' }
JsonnetJSONWriter >> setStream: aStream isMultiline: aBoolean [

	stream := aStream.
	isMultiline := aBoolean
]

{ #category : 'initialization' }
JsonnetJSONWriter >> startIn: aScope frame: aFrame [
	"The code that aFrame runs, and that needs the text, sees the variables of aScope. They give an object its name in a trace."

	outerScope := aScope.
	outerFrame := aFrame
]

{ #category : 'private' }
JsonnetJSONWriter >> startLine: aString [

	isMultiline ifTrue: [
			stream
				lf;
				nextPutAll: aString ]
]

{ #category : 'writing' }
JsonnetJSONWriter >> write: aValue at: aLocation frame: aFrame indent: aString [
	"Write aValue, which the code at aLocation needs. The lines after the first one start with aString."

	| type |
	type := aValue jsonnetType.
	aFrame machine checkOutput: stream position at: aLocation in: aFrame.
	type == #number ifTrue: [ ^ stream nextPutAll: (JsonnetNumber print: aValue) ].
	type == #string ifTrue: [ ^ self class write: aValue on: stream ].
	type == #object ifTrue: [
			^ self
				  writeObject: aValue
				  at: aLocation
				  frame: aFrame
				  indent: aString ].
	type == #array ifTrue: [
			^ self
				  writeArray: aValue
				  at: aLocation
				  frame: aFrame
				  indent: aString ].
	type == #function ifTrue: [ aFrame fail: 'couldn''t manifest function in JSON output.' at: aLocation ].
	^ stream nextPutAll: (aValue ifNil: [ 'null' ] ifNotNil: [ aValue printString ])
]

{ #category : 'writing' }
JsonnetJSONWriter >> writeArray: anArray at: aLocation frame: aFrame indent: aString [

	| inner |
	anArray ifEmpty: [ ^ stream nextPutAll: '[ ]' ].
	inner := self indentAfter: aString.
	stream nextPut: $[.
	self startLine: ''.
	anArray
		do: [ :each |
				| frame |
				frame := aFrame callAt: aLocation context: each from: (self scopeOf: aFrame).
				stream nextPutAll: inner.
				self
					write: (each valueOn: frame)
					at: (each locationOr: aLocation)
					frame: frame
					indent: inner ]
		separatedBy: [ self separate ].
	self startLine: aString.
	stream nextPut: $]
]

{ #category : 'writing' }
JsonnetJSONWriter >> writeObject: anObject at: aLocation frame: aFrame indent: aString [

	| names inner |
	anObject checkAssertionsAt: aLocation in: (self scopeOf: aFrame) frame: aFrame.
	names := anObject fieldNamesWithHidden: false.
	names ifEmpty: [ ^ stream nextPutAll: '{ }' ].
	inner := self indentAfter: aString.
	stream nextPut: ${.
	self startLine: ''.
	names
		do: [ :each |
				stream nextPutAll: inner.
				self class write: each on: stream.
				stream nextPutAll: ': '.
				anObject
					valueOf: each
					at: aLocation
					in: (self scopeOf: aFrame)
					frame: aFrame
					do: [ :value :location :frame |
							self
								write: value
								at: location
								frame: frame
								indent: inner ] ]
		separatedBy: [ self separate ].
	self startLine: aString.
	stream nextPut: $}
]
