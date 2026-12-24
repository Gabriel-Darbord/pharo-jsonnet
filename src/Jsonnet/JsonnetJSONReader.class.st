"
I read a JSON text for std.parseJson.

I accept the same texts as the reference implementation, which uses the library nlohmann::json 3.6.1, and describe an error in the words of that library, because a program shows them. A line and a column count the bytes that are read when the error is found.

My position is that of the last byte that is read. My start is where the text begins that an error shows as the last one read. My location is that of the call, and the objects that I make keep it as their origin.

```smalltalk
JsonnetJSONReader read: '[1, 2]' at: JsonnetLocation unset ifError: [ :message | message ] ""an Array(a JsonnetThunk a JsonnetThunk)""
```
"
Class {
	#name : 'JsonnetJSONReader',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'position',
		'start',
		'token',
		'value',
		'errorBlock',
		'depth',
		'location'
	],
	#category : 'Jsonnet-Library',
	#package : 'Jsonnet',
	#tag : 'Library'
}

{ #category : 'private' }
JsonnetJSONReader class >> controlNames [

	^ #( 'NUL' 'SOH' 'STX' 'ETX' 'EOT' 'ENQ' 'ACK' 'BEL' 'BS' 'HT' 'LF' 'VT' 'FF' 'CR' 'SO' 'SI' 'DLE' 'DC1' 'DC2' 'DC3' 'DC4' 'NAK'
	     'SYN' 'ETB' 'CAN' 'EM' 'SUB' 'ESC' 'FS' 'GS' 'RS' 'US' )
]

{ #category : 'accessing' }
JsonnetJSONReader class >> maximumDepth [
	"Answer how many arrays and objects can be inside each other."

	^ 1000
]

{ #category : 'reading' }
JsonnetJSONReader class >> read: aString at: aLocation ifError: aBlock [
	"Answer the value of aString as a program has it, or evaluate aBlock with a description of what is wrong."

	^ (self new
		   setText: aString location: aLocation errorBlock: [ :message | ^ aBlock value: message ];
		   yourself) read
]

{ #category : 'errors' }
JsonnetJSONReader >> column [

	^ position - ((bytes first: (position min: bytes size)) lastIndexOf: 10)
]

{ #category : 'errors' }
JsonnetJSONReader >> controlCharacterError: byte [

	| code short |
	code := byte printPaddedWith: $0 to: 4 base: 16.
	short := #[ 8 9 10 12 13 ] indexOf: byte.
	^ 'invalid string: control character U+{1} ({2}) must be escaped to \\u{1}{3}' format: {
			  code.
			  (self class controlNames at: byte + 1).
			  (short = 0
				   ifTrue: [ '' ]
				   ifFalse: [ ' or \' , ('btnfr' at: short) asString ]) }
]

{ #category : 'errors' }
JsonnetJSONReader >> failIn: aString expected: aTokenName [
	"Report my token, which is not what belongs there. aString says what I was reading."

	errorBlock value: (String streamContents: [ :stream |
				 stream nextPutAll:
					 ('[json.exception.parse_error.101] parse error at line {1}, column {2}: syntax error while parsing {3} - ' format: {
							  self line.
							  self column.
							  aString }).
				 token = '<parse error>'
					 ifTrue: [
							 stream
								 nextPutAll: value;
								 nextPutAll: ('; last read: ''{1}''' format: { self lastRead }) ]
					 ifFalse: [
							 stream
								 nextPutAll: 'unexpected ';
								 nextPutAll: token ].
				 aTokenName ifNotNil: [
						 stream
							 nextPutAll: '; expected ';
							 nextPutAll: aTokenName ] ])
]

{ #category : 'errors' }
JsonnetJSONReader >> hexadecimalError [

	^ 'invalid string: ''\u'' must be followed by 4 hex digits'
]

{ #category : 'strings' }
JsonnetJSONReader >> isAfterLeadOfSurrogate [
	"Answer whether the byte before this one starts half of a surrogate pair, if this one is 16rA0 or more. The bytes come from a string, which can have no other wrong sequence."

	^ (bytes at: position - 1) = 16rED
]

{ #category : 'errors' }
JsonnetJSONReader >> lastRead [

	^ String streamContents: [ :stream |
			  (JsonnetText decode: (bytes copyFrom: start to: (position min: bytes size))) do: [ :each |
					  each asInteger < 32
						  ifFalse: [ stream nextPut: each ]
						  ifTrue: [ stream nextPutAll: ('<U+{1}>' format: { (each asInteger printPaddedWith: $0 to: 4 base: 16) }) ] ] ]
]

{ #category : 'errors' }
JsonnetJSONReader >> line [

	^ 1 + ((bytes first: (position min: bytes size)) occurrencesOf: 10)
]

{ #category : 'reading' }
JsonnetJSONReader >> nest: aBlock [

	| result |
	depth := depth + 1.
	depth > self class maximumDepth ifTrue: [ errorBlock value: 'too many arrays and objects are inside each other' ].
	result := aBlock value.
	depth := depth - 1.
	^ result
]

{ #category : 'tokens' }
JsonnetJSONReader >> nextByte [
	"Read a byte and answer it, or nil after the last one."

	position := position + 1.
	^ bytes at: position ifAbsent: [ nil ]
]

{ #category : 'tokens' }
JsonnetJSONReader >> nextCharacter [

	^ self nextByte ifNil: [ Character null ] ifNotNil: [ :byte | Character value: byte ]
]

{ #category : 'tokens' }
JsonnetJSONReader >> nextToken [
	"Answer the name of the next token, as an error message gives it."

	^ token := self scanToken
]

{ #category : 'private' }
JsonnetJSONReader >> numberIsInteger: aBoolean [
	"An integer has no negative zero, and one with a fraction or an exponent has."

	| text number |
	text := (bytes copyFrom: start to: position) asString.
	number := JsonnetNumber fromDecimal: (text trimLeft: [ :each | each = $- ]).
	number isInfinite ifTrue: [
		errorBlock value: ('[json.exception.out_of_range.406] number overflow parsing ''{1}''' format: { text }) ].
	(text first = $- and: [ (aBoolean and: [ number = 0.0 ]) not ]) ifTrue: [ number := number negated ].
	value := number.
	^ 'number literal'
]

{ #category : 'reading' }
JsonnetJSONReader >> read [
	"Answer the value of the whole text."

	| result |
	self nextToken.
	result := self readValue.
	self nextToken = 'end of input' ifFalse: [ self failIn: 'value' expected: 'end of input' ].
	^ result
]

{ #category : 'reading' }
JsonnetJSONReader >> readArray [

	self nextToken = ''']''' ifTrue: [ ^ #(  ) ].
	^ Array streamContents: [ :stream |
			  stream nextPut: (JsonnetThunk element: self readValue).
			  [ self nextToken = ''',''' ] whileTrue: [
					  self nextToken.
					  stream nextPut: (JsonnetThunk element: self readValue) ].
			  token = ''']''' ifFalse: [ self failIn: 'array' expected: ''']''' ] ]
]

{ #category : 'reading' }
JsonnetJSONReader >> readFieldInto: aDictionary [
	"The last one of the fields with the same name counts."

	| name |
	token = 'string literal' ifFalse: [ self failIn: 'object key' expected: 'string literal' ].
	name := value.
	self nextToken = ''':''' ifFalse: [ self failIn: 'object separator' expected: ''':''' ].
	self nextToken.
	aDictionary at: name put: self readValue
]

{ #category : 'reading' }
JsonnetJSONReader >> readObject [

	| values |
	values := Dictionary new.
	self nextToken = '''}''' ifFalse: [
			self readFieldInto: values.
			[ self nextToken = ''',''' ] whileTrue: [
					self nextToken.
					self readFieldInto: values ].
			token = '''}''' ifFalse: [ self failIn: 'object' expected: '''}''' ] ].
	^ JsonnetObject withLayer: (JsonnetValueLayer values: values location: location)
]

{ #category : 'reading' }
JsonnetJSONReader >> readValue [
	"Answer the value that begins with my token, which is the last one that I read."

	token = '''[''' ifTrue: [ ^ self nest: [ self readArray ] ].
	token = '''{''' ifTrue: [ ^ self nest: [ self readObject ] ].
	(token endsWith: ' literal') ifTrue: [ ^ value ].
	token = '<parse error>' ifTrue: [ self failIn: 'value' expected: nil ].
	self failIn: 'value' expected: '''['', ''{'', or a literal'
]

{ #category : 'tokens' }
JsonnetJSONReader >> scan: aString value: anObject [

	aString allButFirstDo: [ :each | self nextCharacter = each ifFalse: [ ^ self scanError: 'invalid literal' ] ].
	value := anObject.
	^ aString , ' literal'
]

{ #category : 'tokens' }
JsonnetJSONReader >> scanError: aString [

	value := aString.
	^ '<parse error>'
]

{ #category : 'strings' }
JsonnetJSONReader >> scanEscapeOn: aStream [
	"Read what follows a backslash. Answer nil, or what is wrong."

	| character index code |
	character := self nextCharacter.
	index := '"\/bfnrt' indexOf: character.
	index > 0 ifTrue: [
			aStream nextPut: (#[ 34 92 47 8 12 10 13 9 ] at: index).
			^ nil ].
	character = $u ifFalse: [ ^ 'invalid string: forbidden character after backslash' ].
	code := self scanHexadecimal ifNil: [ ^ self hexadecimalError ].
	(code between: 16rDC00 and: 16rDFFF) ifTrue: [ ^ 'invalid string: surrogate U+DC00..U+DFFF must follow U+D800..U+DBFF' ].
	(code between: 16rD800 and: 16rDBFF) ifTrue: [ ^ self scanLowSurrogateAfter: code on: aStream ].
	JsonnetText encode: code on: aStream.
	^ nil
]

{ #category : 'strings' }
JsonnetJSONReader >> scanHexadecimal [
	"Answer the number of the 4 digits that follow, or nil."

	| code |
	code := 0.
	4 timesRepeat: [
			| digit |
			digit := '0123456789abcdef' indexOf: self nextCharacter asLowercase.
			digit = 0 ifTrue: [ ^ nil ].
			code := code * 16 + digit - 1 ].
	^ code
]

{ #category : 'strings' }
JsonnetJSONReader >> scanLowSurrogateAfter: high on: aStream [

	| low |
	(self nextCharacter = $\ and: [ self nextCharacter = $u ]) ifFalse: [ ^ self surrogateError ].
	low := self scanHexadecimal ifNil: [ ^ self hexadecimalError ].
	(low between: 16rDC00 and: 16rDFFF) ifFalse: [ ^ self surrogateError ].
	JsonnetText encode: (high - 16rD800 bitShift: 10) + (low - 16rDC00) + 16r10000 on: aStream.
	^ nil
]

{ #category : 'numbers' }
JsonnetJSONReader >> scanNumberFrom: aCharacter [

	| character isInteger |
	start := position.
	isInteger := true.
	character := aCharacter.
	character = $- ifTrue: [
			character := self nextCharacter.
			character isDigit ifFalse: [ ^ self scanError: 'invalid number; expected digit after ''-''' ] ].
	character := character = $0
		             ifTrue: [ self nextCharacter ]
		             ifFalse: [ self skipDigits ].
	character = $. ifTrue: [
			isInteger := false.
			self nextCharacter isDigit ifFalse: [ ^ self scanError: 'invalid number; expected digit after ''.''' ].
			character := self skipDigits ].
	character asLowercase = $e ifTrue: [
			isInteger := false.
			self skipExponent ifNotNil: [ :message | ^ self scanError: message ] ].
	position := position - 1.
	^ self numberIsInteger: isInteger
]

{ #category : 'strings' }
JsonnetJSONReader >> scanString [

	| result byte |
	start := position.
	result := WriteStream on: ByteArray new.
	[ (byte := self nextByte) = 34 ] whileFalse: [
			byte ifNil: [ ^ self scanError: 'invalid string: missing closing quote' ].
			byte < 32 ifTrue: [ ^ self scanError: (self controlCharacterError: byte) ].
			(byte >= 16rA0 and: [ self isAfterLeadOfSurrogate ]) ifTrue: [ ^ self scanError: 'invalid string: ill-formed UTF-8 byte' ].
			byte = 92
				ifTrue: [ (self scanEscapeOn: result) ifNotNil: [ :message | ^ self scanError: message ] ]
				ifFalse: [ result nextPut: byte ] ].
	value := JsonnetText decode: result contents.
	^ 'string literal'
]

{ #category : 'tokens' }
JsonnetJSONReader >> scanToken [

	| character |
	[
		character := self nextCharacter.
		#[ 32 9 10 13 ] includes: character asInteger ] whileTrue.
	character = Character null ifTrue: [ ^ 'end of input' ].
	('[]{},:' includes: character) ifTrue: [ ^ '''{1}''' format: { character } ].
	character = $t ifTrue: [ ^ self scan: 'true' value: true ].
	character = $f ifTrue: [ ^ self scan: 'false' value: false ].
	character = $n ifTrue: [ ^ self scan: 'null' value: nil ].
	character = $" ifTrue: [ ^ self scanString ].
	(character = $- or: [ character isDigit ]) ifTrue: [ ^ self scanNumberFrom: character ].
	^ self scanError: 'invalid literal'
]

{ #category : 'initialization' }
JsonnetJSONReader >> setText: aString location: aLocation errorBlock: aBlock [

	bytes := JsonnetText encode: aString.
	location := aLocation.
	errorBlock := aBlock.
	position := (bytes beginsWith: #[ 16rEF 16rBB 16rBF ])
		            ifTrue: [ 3 ]
		            ifFalse: [ 0 ].
	start := 1.
	depth := 0
]

{ #category : 'numbers' }
JsonnetJSONReader >> skipDigits [
	"Answer the first character after the digits that follow."

	| character |
	[ (character := self nextCharacter) isDigit ] whileTrue.
	^ character
]

{ #category : 'numbers' }
JsonnetJSONReader >> skipExponent [
	"Read what follows the letter e. Answer nil, or what is wrong."

	| character |
	character := self nextCharacter.
	character isDigit ifFalse: [
			('+-' includes: character) ifFalse: [ ^ 'invalid number; expected ''+'', ''-'', or digit after exponent' ].
			self nextCharacter isDigit ifFalse: [ ^ 'invalid number; expected digit after exponent sign' ] ].
	self skipDigits.
	^ nil
]

{ #category : 'errors' }
JsonnetJSONReader >> surrogateError [

	^ 'invalid string: surrogate U+DC00..U+DFFF must be followed by U+DC00..U+DFFF'
]
