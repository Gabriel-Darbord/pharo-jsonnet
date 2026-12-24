"
I read the escapes of a string literal: \"" \' \\ \/ \b \f \n \r \t and \u with four hexadecimal digits, where two surrogates make one character. I signal a JsonnetStaticError at the location of the literal for any other.

```smalltalk
String streamContents: [ :stream |
	(JsonnetEscapeReader on: 'a\tb' at: JsonnetLocation new) readOn: stream ] ""'a	b'""
```
"
Class {
	#name : 'JsonnetEscapeReader',
	#superclass : 'Object',
	#instVars : [
		'text',
		'location',
		'position'
	],
	#classInstVars : [
		'escapes'
	],
	#category : 'Jsonnet-Reading',
	#package : 'Jsonnet',
	#tag : 'Reading'
}

{ #category : 'accessing' }
JsonnetEscapeReader class >> escapes [
	"Answer the character of each escape of one letter."

	^ escapes ifNil: [
			  escapes := Dictionary new.
			  '"''\/' do: [ :each | escapes at: each put: each ].
			  escapes
				  at: $b put: Character backspace;
				  at: $f put: Character newPage;
				  at: $n put: Character lf;
				  at: $r put: Character cr;
				  at: $t put: Character tab;
				  yourself ]
]

{ #category : 'instance creation' }
JsonnetEscapeReader class >> on: aString at: aLocation [

	^ self new
		  setText: aString location: aLocation;
		  yourself
]

{ #category : 'private' }
JsonnetEscapeReader >> fail: aString [

	JsonnetStaticError signal: aString at: location
]

{ #category : 'private' }
JsonnetEscapeReader >> next [
	"Answer the next character, or nil at the end."

	| char |
	char := text at: position ifAbsent: [ ^ nil ].
	position := position + 1.
	^ char
]

{ #category : 'private' }
JsonnetEscapeReader >> readCodePoint [

	| high low |
	high := self readHexadecimal.
	(high between: 16rD800 and: 16rDFFF) ifFalse: [ ^ Character value: high ].
	(self next = $\ and: [ self next = $u ]) ifFalse: [ self fail: 'Invalid non-BMP Unicode escape in string literal' ].
	low := self readHexadecimal.
	(high < 16rDC00 and: [ low between: 16rDC00 and: 16rDFFF ]) ifFalse: [ self fail: 'Invalid UTF-16 bytes' ].
	^ Character value: 16r10000 + ((high bitAnd: 16r3FF) << 10) + (low bitAnd: 16r3FF)
]

{ #category : 'private' }
JsonnetEscapeReader >> readEscape [

	| char |
	char := self next ifNil: [ ^ self fail: 'Truncated escape sequence in string literal.' ].
	char = $u ifTrue: [ ^ self readCodePoint ].
	^ self class escapes at: char ifAbsent: [ self fail: ('Unknown escape sequence in string literal: ''{1}''' format: { char }) ]
]

{ #category : 'private' }
JsonnetEscapeReader >> readHexadecimal [

	| code |
	code := 0.
	4 timesRepeat: [
			| char digit |
			char := self next ifNil: [ self fail: 'Truncated unicode escape sequence in string literal.' ].
			digit := '0123456789abcdef' indexOf: char asLowercase.
			digit = 0 ifTrue: [ self fail: ('Malformed unicode escape character, should be hex: ''{1}''' format: { char }) ].
			code := code * 16 + digit - 1 ].
	^ code
]

{ #category : 'reading' }
JsonnetEscapeReader >> readOn: aStream [

	[ position <= text size ] whileTrue: [
			| char |
			char := self next.
			aStream nextPut: (char = $\
					 ifTrue: [ self readEscape ]
					 ifFalse: [ char ]) ]
]

{ #category : 'initialization' }
JsonnetEscapeReader >> setText: aString location: aLocation [

	text := aString.
	location := aLocation.
	position := 1
]
