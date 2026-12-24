"
I am a token of a Jsonnet source. My kind is a symbol: the punctuation or the keyword itself, or one of IDENTIFIER, NUMBER, OPERATOR, STRING_DOUBLE, STRING_SINGLE, STRING_BLOCK, VERBATIM_STRING_DOUBLE, VERBATIM_STRING_SINGLE and #'end of file'. My text is what the source says, before escapes are read.

```smalltalk
(JsonnetLexer tokensOf: 'a + 1' file: 'a.jsonnet') first kind ""#IDENTIFIER""
```
"
Class {
	#name : 'JsonnetToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'text',
		'location'
	],
	#category : 'Jsonnet-Reading',
	#package : 'Jsonnet',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
JsonnetToken class >> kind: aSymbol text: aString location: aLocation [

	^ self new
		  setKind: aSymbol text: aString location: aLocation;
		  yourself
]

{ #category : 'accessing' }
JsonnetToken class >> nameOfKind: aSymbol [

	^ (aSymbol size = 1 and: [ aSymbol first isLetter not ])
		  ifTrue: [ aSymbol surroundedBy: '"' ]
		  ifFalse: [ aSymbol ]
]

{ #category : 'testing' }
JsonnetToken >> is: aSymbol [

	^ kind == aSymbol
]

{ #category : 'testing' }
JsonnetToken >> isOperator: aString [

	^ kind == #OPERATOR and: [ text = aString ]
]

{ #category : 'testing' }
JsonnetToken >> isString [

	^ #( STRING_DOUBLE STRING_SINGLE STRING_BLOCK VERBATIM_STRING_DOUBLE VERBATIM_STRING_SINGLE ) includes: kind
]

{ #category : 'accessing' }
JsonnetToken >> kind [

	^ kind
]

{ #category : 'accessing' }
JsonnetToken >> location [

	^ location
]

{ #category : 'printing' }
JsonnetToken >> printOn: aStream [
	"As error messages of the reference implementation show me."

	text ifEmpty: [ ^ aStream nextPutAll: (self class nameOfKind: kind) ].
	kind == #OPERATOR ifTrue: [ ^ aStream << '"' << text << '"' ].
	aStream << '(' << (self class nameOfKind: kind) << ', "' << text << '")'
]

{ #category : 'initialization' }
JsonnetToken >> setKind: aSymbol text: aString location: aLocation [

	kind := aSymbol.
	text := aString.
	location := aLocation
]

{ #category : 'accessing' }
JsonnetToken >> text [

	^ text
]
