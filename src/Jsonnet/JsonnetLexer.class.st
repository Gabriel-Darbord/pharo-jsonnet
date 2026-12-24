"
I cut a source into tokens. I read the UTF-8 bytes of the source, so that columns and errors are those of the reference implementation, and decode the text of the strings.

```smalltalk
JsonnetLexer tokensOf: '{ a: 1 }' file: 'a.jsonnet' ""an Array(""""{"""" (IDENTIFIER, """"a"""") """":"""" (NUMBER, """"1"""") """"}"""" end of file)""
```

Comments and white space are dropped. I signal a JsonnetStaticError at the first character that starts no token.
"
Class {
	#name : 'JsonnetLexer',
	#superclass : 'Object',
	#instVars : [
		'source',
		'fileName',
		'position',
		'lineNumber',
		'lineStart',
		'startLocation',
		'runEnd',
		'operatorEnd'
	],
	#category : 'Jsonnet-Reading',
	#package : 'Jsonnet',
	#tag : 'Reading'
}

{ #category : 'accessing' }
JsonnetLexer class >> keywords [

	^ #( 'assert' 'else' 'error' 'false' 'for' 'function' 'if' 'import' 'importstr' 'importbin' 'in' 'local' 'null' 'self' 'super'
	     'tailstrict' 'then' 'true' )
]

{ #category : 'reading' }
JsonnetLexer class >> tokensOf: aString file: aFileName [

	^ self tokensOfBytes: (JsonnetText encode: aString) file: aFileName
]

{ #category : 'reading' }
JsonnetLexer class >> tokensOfBytes: aByteArray file: aFileName [
	"Answer the tokens of a source in UTF-8. The last one marks the end of the file."

	^ self new
		  setSource: aByteArray file: aFileName;
		  tokens
]

{ #category : 'private' }
JsonnetLexer >> atEnd [

	^ position >= source size
]

{ #category : 'text blocks' }
JsonnetLexer >> blockToken [
	"The white space that starts the first line of a text block is taken from each of its lines."

	| chomps margin text |
	position := position + 3.
	chomps := self peekIs: $-.
	chomps ifTrue: [ position := position + 1 ].
	[ self isHorizontalBlank: self peek ] whileTrue: [ position := position + 1 ].
	(self peekIs: Character lf) ifFalse: [ self fail: 'text block syntax requires new line after |||.' ].
	self skipCharacter.
	text := String streamContents: [ :stream |
			        self skipEmptyLinesOn: stream.
			        margin := self marginAtPosition.
			        margin ifEmpty: [ self fail: 'text block''s first line must start with whitespace.' ].
			        [ self looksAt: margin ] whileTrue: [ self readLineAfter: margin on: stream ] ].
	self endBlockWithMargin: margin.
	chomps ifTrue: [ text := text allButLast ].
	^ self token: #STRING_BLOCK text: (JsonnetText decode: text)
]

{ #category : 'private' }
JsonnetLexer >> currentLocation [

	| column |
	column := position - lineStart + 1.
	^ JsonnetLocation
		  file: fileName
		  line: lineNumber
		  column: column
		  endLine: lineNumber
		  endColumn: column + 1
]

{ #category : 'strings' }
JsonnetLexer >> decodeFrom: start to: end [

	^ JsonnetText decode: (source copyFrom: start to: end)
]

{ #category : 'text blocks' }
JsonnetLexer >> describeMargin: aString [

	| spaces tabs |
	spaces := aString occurrencesOf: Character space.
	tabs := aString size - spaces.
	^ ' and ' join: ({
			   (spaces -> 'space').
			   (tabs -> 'tab') } select: [ :each | each key > 0 ] thenCollect: [ :each |
				   String streamContents: [ :stream |
						   stream << each key asString << ' ' << each value.
						   each key > 1 ifTrue: [ stream << 's' ] ] ])
]

{ #category : 'text blocks' }
JsonnetLexer >> endBlockWithMargin: aMargin [

	| found |
	found := self marginAtPosition.
	(source copyFrom: position + found size to: (position + found size + 2 min: source size)) = '|||' ifTrue: [
			position := position + found size + 3.
			^ self ].
	found ifEmpty: [ self fail: 'text block not terminated with |||' ].
	self fail: ('text block indentation mismatch: expected at least {1}, found {2}' format: {
				 (self describeMargin: aMargin).
				 (self describeMargin: found) })
]

{ #category : 'tokens' }
JsonnetLexer >> endToken [

	^ JsonnetToken kind: #'end of file' text: '' location: self currentLocation
]

{ #category : 'numbers' }
JsonnetLexer >> expectDigitAfter: aString [

	(self isDigit: self peek) ifFalse: [
			self fail: ('couldn''t lex number, junk after {1}: {2}' format: {
						 aString.
						 self peek }) ]
]

{ #category : 'private' }
JsonnetLexer >> fail: aString [
	"Signal an error at the start of the current token."

	JsonnetStaticError signal: aString at: startLocation
]

{ #category : 'tokens' }
JsonnetLexer >> failOn: aCharacter [

	self fail: ((aCharacter asInteger between: 32 and: 127)
			 ifTrue: [ 'Could not lex the character ''{1}''' format: { aCharacter } ]
			 ifFalse: [ 'Could not lex the character code {1}' format: { aCharacter asInteger } ])
]

{ #category : 'separators' }
JsonnetLexer >> isBlank: aCharacter [

	^ aCharacter = Character lf or: [ self isHorizontalBlank: aCharacter ]
]

{ #category : 'testing' }
JsonnetLexer >> isDigit: aCharacter [

	^ aCharacter between: $0 and: $9
]

{ #category : 'separators' }
JsonnetLexer >> isHorizontalBlank: aCharacter [

	^ aCharacter = Character space or: [ aCharacter = Character tab or: [ aCharacter = Character cr ] ]
]

{ #category : 'testing' }
JsonnetLexer >> isIdentifierStart: aCharacter [

	^ (aCharacter between: $a and: $z) or: [ (aCharacter between: $A and: $Z) or: [ aCharacter = $_ ] ]
]

{ #category : 'testing' }
JsonnetLexer >> isInOperator [
	"Answer whether the current character continues an operator: it does not when it starts a comment or a text block."

	(self isOperatorSymbol: self peek) ifFalse: [ ^ false ].
	^ (#( '//' '/*' '|||' ) anySatisfy: [ :each | self looksAt: each ]) not
]

{ #category : 'testing' }
JsonnetLexer >> isOperatorSymbol: aCharacter [

	^ '!$:~+-&|^=<>*/%' includes: aCharacter
]

{ #category : 'private' }
JsonnetLexer >> looksAt: aString [

	aString doWithIndex: [ :each :index | (self peekAt: index - 1) = each ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'text blocks' }
JsonnetLexer >> marginAtPosition [
	"Answer the spaces and tabs that start at the current position."

	| end |
	end := position.
	[ (source at: end) = Character space or: [ (source at: end) = Character tab ] ] whileTrue: [ end := end + 1 ].
	^ source copyFrom: position to: end - 1
]

{ #category : 'tokens' }
JsonnetLexer >> nextToken [

	| char |
	char := self peek.
	('{}[],.();' includes: char) ifTrue: [
			position := position + 1.
			^ self token: char asSymbol ].
	(self isDigit: char) ifTrue: [ ^ self token: #NUMBER text: self readNumber ].
	(self isIdentifierStart: char) ifTrue: [ ^ self wordToken ].
	char = $" ifTrue: [ ^ self stringToken: #STRING_DOUBLE ].
	char = $' ifTrue: [ ^ self stringToken: #STRING_SINGLE ].
	char = $@ ifTrue: [ ^ self verbatimToken ].
	(self looksAt: '|||') ifTrue: [ ^ self blockToken ].
	(self isOperatorSymbol: char) ifTrue: [ ^ self operatorToken ].
	^ self failOn: char
]

{ #category : 'tokens' }
JsonnetLexer >> operatorToken [
	"An operator takes all the symbols it can. One with several symbols cannot end with a symbol that is also a unary operator: these are left to the next token."

	| start |
	start := position.
	start < runEnd ifFalse: [ self readOperators ].
	position := start + 1 max: operatorEnd.
	^ (position = (start + 1) and: [ (source at: start) = $$ ])
		  ifTrue: [ self token: #'$' ]
		  ifFalse: [ self token: #OPERATOR text: (source copyFrom: start to: position - 1) ]
]

{ #category : 'private' }
JsonnetLexer >> peek [

	^ source at: position
]

{ #category : 'private' }
JsonnetLexer >> peekAt: anOffset [
	"Answer the character anOffset after the current one, or the final null character."

	^ source at: position + anOffset ifAbsent: [ Character null ]
]

{ #category : 'private' }
JsonnetLexer >> peekIs: aCharacter [

	^ (source at: position) = aCharacter
]

{ #category : 'numbers' }
JsonnetLexer >> readDigitsOn: aStream [
	"An underscore separates two digits and is dropped."

	[ self isDigit: self peek ] whileTrue: [
			aStream nextPut: self peek.
			position := position + 1.
			(self peekIs: $_) ifTrue: [
					position := position + 1.
					self expectDigitAfter: '_' ] ]
]

{ #category : 'numbers' }
JsonnetLexer >> readExponentOn: aStream [

	aStream nextPut: $e.
	position := position + 1.
	((self peekIs: $+) or: [ self peekIs: $- ])
		ifTrue: [
				aStream nextPut: self peek.
				position := position + 1.
				self expectDigitAfter: 'exponent sign' ]
		ifFalse: [ self expectDigitAfter: '''E''' ].
	self readDigitsOn: aStream
]

{ #category : 'text blocks' }
JsonnetLexer >> readLineAfter: aMargin on: aStream [

	position := position + aMargin size.
	[ self peekIs: Character lf ] whileFalse: [
			self atEnd ifTrue: [ self fail: 'unexpected EOF' ].
			aStream nextPut: self peek.
			position := position + 1 ].
	aStream nextPut: Character lf.
	self skipCharacter.
	self skipEmptyLinesOn: aStream
]

{ #category : 'numbers' }
JsonnetLexer >> readNumber [

	^ String streamContents: [ :stream |
			  (self peekIs: $0)
				  ifTrue: [
						  stream nextPut: $0.
						  position := position + 1.
						  (self peekIs: $_) ifTrue: [ self fail: 'couldn''t lex number, _ not allowed after leading 0' ] ]
				  ifFalse: [ self readDigitsOn: stream ].
			  (self peekIs: $.) ifTrue: [
					  stream nextPut: $..
					  position := position + 1.
					  self expectDigitAfter: 'decimal point'.
					  self readDigitsOn: stream ].
			  ((self peekIs: $e) or: [ self peekIs: $E ]) ifTrue: [ self readExponentOn: stream ] ]
]

{ #category : 'private' }
JsonnetLexer >> readOperators [
	"Find where the symbols end, and where the last operator of several symbols ends. The next tokens of the same symbols use both again, so a long line of them is read once."

	operatorEnd := position.
	[ self isInOperator ] whileTrue: [
			position := position + 1.
			('+-~!$' includes: (source at: position - 1)) ifFalse: [ operatorEnd := position ] ].
	runEnd := position
]

{ #category : 'initialization' }
JsonnetLexer >> setSource: bytes file: aFileName [
	"A null character ends my copy of the source, so that a look ahead stops there."

	source := bytes asString , Character null asString.
	fileName := aFileName.
	position := lineStart := lineNumber := 1.
	runEnd := operatorEnd := 0
]

{ #category : 'private' }
JsonnetLexer >> skipCharacter [
	"Pass the current character, and count the line that it ends."

	| char |
	char := self peek.
	position := position + 1.
	char = Character lf ifFalse: [ ^ self ].
	lineNumber := lineNumber + 1.
	lineStart := position
]

{ #category : 'separators' }
JsonnetLexer >> skipComment [
	"Answer whether there was a comment."

	((self peekIs: $#) or: [ self looksAt: '//' ]) ifTrue: [
			self skipLine.
			^ true ].
	(self looksAt: '/*') ifFalse: [ ^ false ].
	position := position + 2.
	[ self looksAt: '*/' ] whileFalse: [
			self atEnd ifTrue: [ self fail: 'multi-line comment has no terminating */.' ].
			self skipCharacter ].
	position := position + 2.
	^ true
]

{ #category : 'text blocks' }
JsonnetLexer >> skipEmptyLinesOn: aStream [

	[ self peekIs: Character lf ] whileTrue: [
			self skipCharacter.
			aStream nextPut: Character lf ]
]

{ #category : 'separators' }
JsonnetLexer >> skipLine [

	[ self atEnd or: [ self peekIs: Character lf ] ] whileFalse: [ position := position + 1 ]
]

{ #category : 'separators' }
JsonnetLexer >> skipSeparators [

	[
		self skipSpace.
		startLocation := self currentLocation.
		self skipComment ] whileTrue
]

{ #category : 'separators' }
JsonnetLexer >> skipSpace [

	[ self isBlank: self peek ] whileTrue: [ self skipCharacter ]
]

{ #category : 'strings' }
JsonnetLexer >> stringToken: aSymbol [
	"The escapes stay in the text of the token. They are read once the program has parsed."

	| quote start |
	quote := self peek.
	position := position + 1.
	start := position.
	[ self peekIs: quote ] whileFalse: [
			self atEnd ifTrue: [ self fail: 'unterminated string' ].
			((self peekIs: $\) and: [ position + 1 < source size ]) ifTrue: [ position := position + 1 ].
			self skipCharacter ].
	position := position + 1.
	^ self token: aSymbol text: (self decodeFrom: start to: position - 2)
]

{ #category : 'tokens' }
JsonnetLexer >> token: aSymbol [

	^ self token: aSymbol text: ''
]

{ #category : 'tokens' }
JsonnetLexer >> token: aSymbol text: aString [
	"Answer a token from the start location to the current position."

	^ JsonnetToken kind: aSymbol text: aString location: (JsonnetLocation
			   file: fileName
			   line: startLocation line
			   column: startLocation column
			   endLine: lineNumber
			   endColumn: position - lineStart + 1)
]

{ #category : 'reading' }
JsonnetLexer >> tokens [

	^ Array streamContents: [ :stream |
			  [
				  self skipSeparators.
				  self atEnd ] whileFalse: [ stream nextPut: self nextToken ].
			  stream nextPut: self endToken ]
]

{ #category : 'strings' }
JsonnetLexer >> verbatimToken [
	"Two quotes in a row stand for one. The reference implementation does not count the lines of a verbatim string, so neither do I."

	| quote text |
	position := position + 1.
	quote := self peek.
	(quote = $" or: [ quote = $' ]) ifFalse: [ self fail: 'couldn''t lex verbatim string, junk after ''@'': ' , quote asString ].
	position := position + 1.
	text := String streamContents: [ :stream |
			        [ (self peekIs: quote) and: [ (self peekAt: 1) ~= quote ] ] whileFalse: [
					        self atEnd ifTrue: [ self fail: 'unterminated verbatim string' ].
					        (self peekIs: quote) ifTrue: [ position := position + 1 ].
					        stream nextPut: self peek.
					        position := position + 1 ] ].
	position := position + 1.
	^ self
		  token: (quote = $"
				   ifTrue: [ #VERBATIM_STRING_DOUBLE ]
				   ifFalse: [ #VERBATIM_STRING_SINGLE ])
		  text: (JsonnetText decode: text)
]

{ #category : 'tokens' }
JsonnetLexer >> wordToken [

	| start word |
	start := position.
	[ (self isIdentifierStart: self peek) or: [ self isDigit: self peek ] ] whileTrue: [ position := position + 1 ].
	word := source copyFrom: start to: position - 1.
	^ (self class keywords includes: word)
		  ifTrue: [ self token: word asSymbol text: word ]
		  ifFalse: [ self token: #IDENTIFIER text: word ]
]
