"
I test how a source becomes tokens: strings in all their forms, text blocks, numbers, comments and the locations of all of them.
"
Class {
	#name : 'JsonnetLexerTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Reading',
	#package : 'Jsonnet-Tests',
	#tag : 'Reading'
}

{ #category : 'asserting' }
JsonnetLexerTest >> assert: aString hasText: expected [
	"The only token of aString has this text, as it is written: the parser reads the escapes later."

	self assert: (self tokensOf: aString) first text equals: expected
]

{ #category : 'private' }
JsonnetLexerTest >> kindsOf: aString [

	^ (self tokensOf: aString) collect: [ :each | each kind ] as: Array
]

{ #category : 'private' }
JsonnetLexerTest >> lines: strings [

	^ String streamContents: [ :stream |
			  strings do: [ :each |
					  stream
						  nextPutAll: each;
						  lf ] ]
]

{ #category : 'tests' }
JsonnetLexerTest >> testComments [

	self
		assert: (self kindsOf: (self lines: #( '1 # one' '2 // two' '/* three' '*/ 4' )))
		equals: #( #NUMBER #NUMBER #NUMBER #'end of file' )
]

{ #category : 'tests' }
JsonnetLexerTest >> testKeywordsAndIdentifiers [

	self assert: (self kindsOf: 'local locals _self self') equals: #( #local #IDENTIFIER #IDENTIFIER #self #'end of file' )
]

{ #category : 'tests' }
JsonnetLexerTest >> testLocationCountsBytes [
	"An e with an acute accent takes two bytes in UTF-8, so what follows it is one column further."

	| tokens |
	tokens := self tokensOf: ('"{1}" x' format: { (Character value: 233) }).
	self assert: tokens first location printString equals: 'a.jsonnet:1:1-5'.
	self assert: tokens second location printString equals: 'a.jsonnet:1:6'
]

{ #category : 'tests' }
JsonnetLexerTest >> testLocationOverLines [

	| tokens |
	tokens := self tokensOf: (self lines: #( 'x' '  |||' '    a' '  |||' )).
	self assert: tokens first location printString equals: 'a.jsonnet:1:1'.
	self assert: tokens second location printString equals: 'a.jsonnet:(2:3)-(4:6)'
]

{ #category : 'tests' }
JsonnetLexerTest >> testNumbers [

	self assert: '1.5e+3' hasText: '1.5e+3'.
	self assert: (self kindsOf: '1.5.x') size equals: 4.
	self should: [ self tokensOf: '1.' ] raise: JsonnetStaticError.
	self should: [ self tokensOf: '1e' ] raise: JsonnetStaticError
]

{ #category : 'tests' }
JsonnetLexerTest >> testOperators [
	"The longest operator wins, except that a sign or a negation at the end starts the next token."

	self
		assert: ((self tokensOf: 'a<<-1 && !b') collect: [ :each | each text ] as: Array)
		equals: #( 'a' '<<' '-' '1' '&&' '!' 'b' '' )
]

{ #category : 'tests' }
JsonnetLexerTest >> testTextBlock [
	"The white space of the first line goes from each line. A deeper line keeps the rest of its own, and an empty line may have none."

	self assert: (self lines: #( '|||' '  a' '    b' '' '  c' '|||' )) hasText: (self lines: #( 'a' '  b' '' 'c' ))
]

{ #category : 'tests' }
JsonnetLexerTest >> testTextBlockWithoutLastLineEnd [

	self assert: (self lines: #( '|||-' '  a' '  b' '|||' )) hasText: 'a\b' withCRs withUnixLineEndings
]

{ #category : 'tests' }
JsonnetLexerTest >> testVerbatimStrings [

	self assert: '@"a\n""b"' hasText: 'a\n"b'.
	self assert: '@''a\n''''b''' hasText: 'a\n''b'
]

{ #category : 'private' }
JsonnetLexerTest >> tokensOf: aString [

	^ JsonnetLexer tokensOf: aString file: 'a.jsonnet'
]
