"
I read a YAML text for std.parseYaml, and answer the value as a program has it.

I know the part of YAML 1.2 that configuration files use: block and flow collections, plain and quoted scalars, literal and folded text, comments, and streams of documents. I refuse anchors, aliases, tags and keys that start with `?`, because leaving them out would change the meaning of a file.

A plain scalar is null, true, false, a number as JSON writes it, or else a string. So `yes`, `~`, `0x10` and `1_000` are strings, as in the reference implementation.

My location is that of the call, and the objects that I make keep it as their origin.

```smalltalk
JsonnetYAMLReader read: 'a: 1' at: JsonnetLocation unset ifError: [ :message | message ]
```
"
Class {
	#name : 'JsonnetYAMLReader',
	#superclass : 'Object',
	#instVars : [
		'lines',
		'line',
		'last',
		'column',
		'depth',
		'errorBlock',
		'location'
	],
	#category : 'Jsonnet-Library',
	#package : 'Jsonnet',
	#tag : 'Library'
}

{ #category : 'reading' }
JsonnetYAMLReader class >> maximumDepth [
	"Answer how many collections can be inside each other."

	^ 1000
]

{ #category : 'reading' }
JsonnetYAMLReader class >> read: aString at: aLocation ifError: aBlock [
	"Answer the value of aString, an array when it is a stream of documents, or evaluate aBlock with a description of what is wrong."

	^ (self new
		   setText: aString location: aLocation errorBlock: [ :message | ^ aBlock value: message ];
		   yourself) readStream
]

{ #category : 'scanning' }
JsonnetYAMLReader >> advance [

	column := column + 1
]

{ #category : 'scalars' }
JsonnetYAMLReader >> checkPlain [
	"Signal an error when the character here cannot start a scalar without quotes."

	| character |
	character := self peek.
	('&*!' includes: character) ifTrue: [ self fail: 'anchors, aliases and tags are not supported' ].
	(',[]{}#|>@`%"''' includes: character) ifTrue: [ self failParse ].
	(('?:-' includes: character) and: [ self isBlank: self peekNext ]) ifTrue: [ self failParse ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> colonAfterKey [
	"Answer the column of the colon when a key is here, or nil."

	| index |
	('[{|>' includes: self peek) ifTrue: [ ^ nil ].
	self isAtQuote
		ifTrue: [
				index := self columnAfterQuoted ifNil: [ ^ nil ].
				[ index <= self text size and: [ self isBlank: (self text at: index) ] ] whileTrue: [ index := index + 1 ].
				^ (self isColonAt: index) ifTrue: [ index ] ]
		ifFalse: [
				column to: self text size do: [ :each |
						(self isCommentAt: each) ifTrue: [ ^ nil ].
						(self isColonAt: each) ifTrue: [ ^ each ] ].
				^ nil ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> columnAfterQuoted [
	"Answer the column after the quote that ends the string here, or nil when it is not on this line."

	| index quote |
	quote := self peek.
	index := column + 1.
	[ index <= self text size ] whileTrue: [
			| character |
			character := self text at: index.
			character = quote ifTrue: [ ^ index + 1 ].
			index := index + ((character = $\ and: [ quote = $" ])
				          ifTrue: [ 2 ]
				          ifFalse: [ 1 ]) ].
	^ nil
]

{ #category : 'errors' }
JsonnetYAMLReader >> fail: aString [
	"Report an error here, with the line, as the reference implementation does."

	errorBlock value: (String streamContents: [ :stream |
				 stream << ('YAML error: {1}:{2}: ERROR: {3}' format: {
						  line.
						  column.
						  aString }).
				 stream lf.
				 self isAtEnd ifFalse: [ self writeContextOn: stream ] ])
]

{ #category : 'errors' }
JsonnetYAMLReader >> failParse [

	self fail: 'parse error'
]

{ #category : 'documents' }
JsonnetYAMLReader >> findDocumentsIn: ranges [
	"Add an interval of lines for each document. Answer whether they are a stream: a single document without `---` is none."

	| start isStream |
	isStream := false.
	1 to: lines size do: [ :index |
			| marker |
			marker := self markerAt: index.
			marker ifNil: [ (start isNil and: [ self isContentAt: index ]) ifTrue: [ start := index ] ] ifNotNil: [
					start ifNotNil: [ ranges add: (start to: index - 1) ].
					start := marker = '---' ifTrue: [ index ].
					isStream := isStream or: [ marker = '---' ].
					lines at: index put: '   ' , ((lines at: index) allButFirst: 3) ] ].
	start ifNotNil: [ ranges add: (start to: lines size) ].
	^ isStream or: [ ranges size > 1 ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> finishLine [

	self skipBlanks.
	self isAtLineEnd ifFalse: [ self failParse ].
	self nextLine
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> fold: content [
	"Join the lines with spaces. The ends of a line that starts with a blank stay."

	| previous emptyCount |
	emptyCount := 0.
	^ String streamContents: [ :stream |
			  content do: [ :each |
					  each ifEmpty: [ emptyCount := emptyCount + 1 ] ifNotEmpty: [
							  previous ifNil: [ stream next: emptyCount put: Character lf ] ifNotNil: [
									  ((self isBlank: previous first) or: [ self isBlank: each first ])
										  ifTrue: [ stream next: emptyCount + 1 put: Character lf ]
										  ifFalse: [ self writeBreaks: emptyCount on: stream ] ].
							  stream nextPutAll: each.
							  previous := each.
							  emptyCount := 0 ] ] ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> indent [
	"Answer how far the token here is from the left."

	| before |
	before := self text first: column - 1.
	((before includes: Character tab) and: [ before isAllSeparators ]) ifTrue: [ self fail: 'a tab cannot be used to indent' ].
	^ column - 1
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isAtDash [

	^ self peek = $- and: [ self isBlank: self peekNext ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isAtEnd [

	^ line > last
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> isAtFlowIndicator [
	"Answer whether the character here ends a scalar without quotes inside brackets."

	(',[]{}' includes: self peek) ifTrue: [ ^ true ].
	^ self peek = $: and: [ (self isBlank: self peekNext) or: [ ',[]{}' includes: self peekNext ] ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isAtLineEnd [
	"Answer whether nothing but a comment is left on the line."

	^ self peek isNil or: [ self isCommentAt: column ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isAtQuote [

	^ self peek = $" or: [ self peek = $' ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isBlank: aCharacter [

	^ aCharacter isNil or: [ aCharacter = Character space or: [ aCharacter = Character tab ] ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isColonAt: index [

	^ (self text at: index ifAbsent: [ nil ]) = $: and: [ self isBlank: (self text at: index + 1 ifAbsent: [ nil ]) ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> isCommentAt: index [

	^ (self text at: index) = $# and: [ index = 1 or: [ self isBlank: (self text at: index - 1) ] ]
]

{ #category : 'documents' }
JsonnetYAMLReader >> isContentAt: index [
	"Answer whether a document without a marker starts here. A line with `%` tells something about the document that a marker starts after it."

	| text |
	text := (lines at: index) trimLeft.
	text ifEmpty: [ ^ false ].
	text first = $# ifTrue: [ ^ false ].
	text first = $% ifFalse: [ ^ true ].
	^ (index + 1 to: lines size) noneSatisfy: [ :each | (self markerAt: each) = '---' ]
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> marginAbove: anIndent [
	"Answer how far from the left the text is: as far as its first line that is not empty."

	line to: last do: [ :index |
			| margin |
			margin := self marginOf: (lines at: index).
			margin < (lines at: index) size ifTrue: [ ^ margin max: anIndent + 1 ] ].
	^ anIndent + 1
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> marginOf: aString [
	"Answer how many spaces aString starts with."

	| index |
	index := aString findFirst: [ :each | each ~= Character space ].
	^ index = 0
		  ifTrue: [ aString size ]
		  ifFalse: [ index - 1 ]
]

{ #category : 'documents' }
JsonnetYAMLReader >> markerAt: index [

	| text |
	text := lines at: index.
	^ #( '---' '...' )
		  detect: [ :each | (text beginsWith: each) and: [ self isBlank: (text at: 4 ifAbsent: [ nil ]) ] ]
		  ifNone: [ nil ]
]

{ #category : 'blocks' }
JsonnetYAMLReader >> nest: aBlock [

	| result |
	depth := depth + 1.
	depth > self class maximumDepth ifTrue: [ self fail: 'too many collections are inside each other' ].
	result := aBlock value.
	depth := depth - 1.
	^ result
]

{ #category : 'scanning' }
JsonnetYAMLReader >> nextLine [

	line := line + 1.
	column := 1
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> nextLineOfQuoted [

	self nextLine.
	self isAtEnd ifTrue: [ self fail: 'reached end of file while looking for closing quote' ].
	self skipBlanks
]

{ #category : 'private' }
JsonnetYAMLReader >> objectWith: aDictionary [

	^ JsonnetObject withLayer: (JsonnetValueLayer values: aDictionary location: location)
]

{ #category : 'scanning' }
JsonnetYAMLReader >> peek [
	"Answer the character here, or nil at the end of the line."

	^ self text at: column ifAbsent: [ nil ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> peekNext [

	^ self text at: column + 1 ifAbsent: [ nil ]
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readBlanksOn: aStream [
	"The blanks at the end of a line are no part of the string."

	| start |
	start := column.
	self skipBlanks.
	self peek ifNotNil: [ aStream nextPutAll: (self text copyFrom: start to: column - 1) ]
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> readBlockScalarAbove: anIndent [

	| isFolded header digit margin content |
	isFolded := self peek = $>.
	self advance.
	header := self readPlainPart.
	(header size <= 2 and: [ header allSatisfy: [ :each | '+-123456789' includes: each ] ]) ifFalse: [ self failParse ].
	self nextLine.
	digit := header detect: [ :each | each isDigit ] ifNone: [ nil ].
	margin := digit ifNil: [ self marginAbove: anIndent ] ifNotNil: [ (anIndent max: 0) + digit digitValue ].
	content := self readLinesFrom: margin.
	^ self
		  textOf: content
		  isFolded: isFolded
		  isStripped: (header includes: $-)
		  isKept: (header includes: $+)
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readBreaksOn: aStream [

	| emptyCount |
	emptyCount := -1.
	[ self peek isNil ] whileTrue: [
			emptyCount := emptyCount + 1.
			self nextLineOfQuoted ].
	self writeBreaks: emptyCount on: aStream
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readCharacterOf: count [
	"Answer the character for count hexadecimal digits. Two halves of a pair make one character."

	| code low |
	code := self readHexadecimal: count.
	((code between: 16rD800 and: 16rDBFF) and: [ self peek = $\ and: [ self peekNext = $u ] ]) ifTrue: [
			column := column + 2.
			low := self readHexadecimal: 4.
			(low between: 16rDC00 and: 16rDFFF) ifFalse: [ self failParse ].
			code := (code - 16rD800 bitShift: 10) + (low - 16rDC00) + 16r10000 ].
	(code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ]) ifTrue: [ self failParse ].
	^ Character value: code
]

{ #category : 'documents' }
JsonnetYAMLReader >> readDocument: anInterval [

	| value |
	line := anInterval first.
	last := anInterval last.
	column := 1.
	self skipToToken.
	self isAtEnd ifTrue: [ ^ nil ].
	value := self readNodeAbove: -1.
	self skipToToken.
	self isAtEnd ifFalse: [ self failParse ].
	^ value
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readEscapeOn: aStream [

	| character index |
	self advance.
	character := self peek ifNil: [ ^ self nextLineOfQuoted ].
	self advance.
	index := '0abtnvfre "/\N_LP' indexOf: character.
	index > 0 ifTrue: [
		^ aStream nextPut: (Character value: (#( 0 7 8 9 10 11 12 13 27 32 34 47 92 16r85 16rA0 16r2028 16r2029 ) at: index)) ].
	index := 'xuU' indexOf: character.
	index = 0 ifTrue: [ self fail: ('unknown character ''{1}'' after ''\\''' format: { character }) ].
	aStream nextPut: (self readCharacterOf: (#( 2 4 8 ) at: index))
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowCollection [

	^ self nest: [
			  self peek = $[
				  ifTrue: [ self readFlowSequence ]
				  ifFalse: [ self readFlowMapping ] ]
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowItem [
	"Answer an item of a sequence. A pair without braces is an object."

	| isQuoted text |
	('[{' includes: self peek) ifTrue: [ ^ self readFlowCollection ].
	isQuoted := self isAtQuote.
	text := isQuoted
		        ifTrue: [ self readQuoted ]
		        ifFalse: [ self readFlowPlain ].
	(self skipToFlowTokenBefore: $]) = $: ifTrue: [ ^ self objectWith: (Dictionary with: text -> self readFlowPairValue) ].
	^ isQuoted
		  ifTrue: [ text ]
		  ifFalse: [ self valueOfPlain: text ]
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowItemsUntil: aCharacter do: aBlock [

	self advance.
	[ (self skipToFlowTokenBefore: aCharacter) = aCharacter ] whileFalse: [
			aBlock value.
			(self skipToFlowTokenBefore: aCharacter) = $,
				ifTrue: [ self advance ]
				ifFalse: [ self peek = aCharacter ifFalse: [ self failParse ] ] ].
	self advance
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowMapping [

	| values |
	values := Dictionary new.
	self readFlowItemsUntil: $} do: [
			| key |
			key := self isAtQuote
				       ifTrue: [ self readQuoted ]
				       ifFalse: [ self readFlowPlain ].
			values at: key put: self readFlowPairValue ].
	^ self objectWith: values
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowPairValue [
	"Answer the value after a key, or nil when there is none."

	(self skipToFlowTokenBefore: $}) = $: ifFalse: [ ^ nil ].
	self advance.
	(',]}' includes: (self skipToFlowTokenBefore: $})) ifTrue: [ ^ nil ].
	('[{' includes: self peek) ifTrue: [ ^ self readFlowCollection ].
	self isAtQuote ifTrue: [ ^ self readQuoted ].
	^ self valueOfPlain: self readFlowPlain
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowPlain [

	self checkPlain.
	^ String streamContents: [ :stream |
			  [
				  stream nextPutAll: self readFlowPlainPart.
				  self isAtLineEnd and: [
						  self skipToToken.
						  (self isAtEnd or: [ self isAtFlowIndicator ]) not ] ] whileTrue: [ stream space ] ]
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowPlainPart [

	| start |
	start := column.
	[ self isAtLineEnd or: [ self isAtFlowIndicator ] ] whileFalse: [ self advance ].
	^ (self text copyFrom: start to: column - 1) trimRight
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> readFlowSequence [

	| items |
	items := OrderedCollection new.
	self readFlowItemsUntil: $] do: [ items add: (JsonnetThunk element: self readFlowItem) ].
	^ items asArray
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readHexadecimal: count [

	| code |
	code := 0.
	count timesRepeat: [
			| digit |
			digit := '0123456789abcdef' indexOf: (self peek ifNil: [ self failParse ]) asLowercase.
			digit = 0 ifTrue: [ self failParse ].
			code := code * 16 + digit - 1.
			self advance ].
	^ code
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readKey [

	| colon key |
	colon := self colonAfterKey.
	key := self isAtQuote
		       ifTrue: [ self readQuoted ]
		       ifFalse: [
				       self checkPlain.
				       (self text copyFrom: column to: colon - 1) trimRight ].
	column := colon + 1.
	^ key
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> readLinesFrom: margin [

	| content |
	content := OrderedCollection new.
	[ self isAtEnd or: [ (self marginOf: self text) < (margin min: self text size) ] ] whileFalse: [
			content add: (self text allButFirst: (margin min: self text size)).
			self nextLine ].
	^ content
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readMappingAt: anIndent [

	| values |
	values := Dictionary new.
	[
		values at: self readKey put: (self readMappingValueAbove: anIndent).
		self skipToToken.
		self isAtEnd not and: [ self indent = anIndent and: [ self isAtDash not and: [ self colonAfterKey isNotNil ] ] ] ] whileTrue.
	(self isAtEnd or: [ self indent < anIndent ]) ifFalse: [ self failParse ].
	^ self objectWith: values
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readMappingValueAbove: anIndent [
	"A sequence can be as far from the left as its key."

	self skipBlanks.
	self isAtLineEnd ifTrue: [
			self nextLine.
			self skipToToken.
			self isAtEnd ifTrue: [ ^ nil ].
			self indent > anIndent ifTrue: [ ^ self readNodeAbove: anIndent ].
			^ (self indent = anIndent and: [ self isAtDash ]) ifTrue: [ self nest: [ self readSequenceAt: anIndent ] ] ].
	self isAtDash ifTrue: [ self fail: 'a sequence cannot start on the line of its key' ].
	self colonAfterKey ifNotNil: [ :colon |
			column := colon + 1.
			self fail: 'two colons on same line' ].
	^ self readScalarAbove: anIndent
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readNodeAbove: anIndent [
	"Answer the value that starts here. It belongs to something that is anIndent from the left."

	self isAtDash ifTrue: [ ^ self nest: [ self readSequenceAt: self indent ] ].
	self colonAfterKey ifNotNil: [ ^ self nest: [ self readMappingAt: self indent ] ].
	^ self readScalarAbove: anIndent
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readNodeBelow: anIndent [
	"The same, for a node that can start on a later line, or be left out. The cursor is after a dash or a colon."

	self nextLine.
	self skipToToken.
	(self isAtEnd or: [ self indent <= anIndent ]) ifTrue: [ ^ nil ].
	^ self readNodeAbove: anIndent
]

{ #category : 'scalars' }
JsonnetYAMLReader >> readPlainAbove: anIndent [
	"A plain scalar goes on in the lines that are further from the left."

	| stream blanks |
	self checkPlain.
	stream := WriteStream on: String new.
	stream nextPutAll: self readPlainPart.
	self isAtLineEnd ifFalse: [ ^ self failParse ].
	self peek ifNotNil: [
			self nextLine.
			^ self valueOfPlain: stream contents ].
	self nextLine.
	blanks := 0.
	[ self isAtEnd ] whileFalse: [
			self skipBlanks.
			self peek ifNil: [ blanks := blanks + 1 ] ifNotNil: [
					(self isAtLineEnd or: [ self indent <= anIndent ]) ifTrue: [
							column := 1.
							^ self valueOfPlain: stream contents ].
					self colonAfterKey ifNotNil: [ self failParse ].
					self writeBreaks: blanks on: stream.
					blanks := 0.
					stream nextPutAll: self readPlainPart ].
			self nextLine ].
	^ self valueOfPlain: stream contents
]

{ #category : 'scalars' }
JsonnetYAMLReader >> readPlainPart [
	"Answer the rest of the line without a comment."

	| start |
	start := column.
	[ self isAtLineEnd ] whileFalse: [ self advance ].
	^ (self text copyFrom: start to: column - 1) trimRight
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readQuoted [
	"Answer the string between quotes, which can go over several lines."

	| quote |
	quote := self peek.
	self advance.
	^ String streamContents: [ :stream |
			  [ self peek = quote and: [ quote = $" or: [ self peekNext ~= quote ] ] ] whileFalse: [ self readQuotedPart: quote on: stream ].
			  self advance ]
]

{ #category : 'quoted scalars' }
JsonnetYAMLReader >> readQuotedPart: quote on: aStream [

	| character |
	character := self peek ifNil: [ ^ self readBreaksOn: aStream ].
	(self isBlank: character) ifTrue: [ ^ self readBlanksOn: aStream ].
	(character = $\ and: [ quote = $" ]) ifTrue: [ ^ self readEscapeOn: aStream ].
	character = quote ifTrue: [ self advance ].
	aStream nextPut: character.
	self advance
]

{ #category : 'scalars' }
JsonnetYAMLReader >> readScalarAbove: anIndent [

	| value |
	('|>' includes: self peek) ifTrue: [ ^ self readBlockScalarAbove: anIndent ].
	value := self isAtQuote
		         ifTrue: [ self readQuoted ]
		         ifFalse: [
				         ('[{' includes: self peek) ifFalse: [ ^ self readPlainAbove: anIndent ].
				         self readFlowCollection ].
	self finishLine.
	^ value
]

{ #category : 'blocks' }
JsonnetYAMLReader >> readSequenceAt: anIndent [

	| items |
	items := OrderedCollection new.
	[
		self advance.
		self skipBlanks.
		items add: (JsonnetThunk element: (self isAtLineEnd
					  ifTrue: [ self readNodeBelow: anIndent ]
					  ifFalse: [ self readNodeAbove: anIndent ])).
		self skipToToken.
		self isAtEnd not and: [ self indent = anIndent and: [ self isAtDash ] ] ] whileTrue.
	(self isAtEnd or: [ self indent <= anIndent ]) ifFalse: [ self failParse ].
	^ items asArray
]

{ #category : 'reading' }
JsonnetYAMLReader >> readStream [
	"The markers of a document cannot be inside a scalar, so the documents are found first."

	| ranges values |
	ranges := OrderedCollection new.
	values := (self findDocumentsIn: ranges)
		          ifTrue: [ ranges collect: [ :each | JsonnetThunk element: (self readDocument: each) ] as: Array ]
		          ifFalse: [ ^ ranges ifEmpty: [ nil ] ifNotEmpty: [ self readDocument: ranges first ] ].
	^ values
]

{ #category : 'initialization' }
JsonnetYAMLReader >> setText: aString location: aLocation errorBlock: aBlock [

	location := aLocation.
	errorBlock := aBlock.
	depth := 0.
	lines := (aString copyReplaceAll: String crlf with: String lf) splitOn: Character lf.
	lines last ifEmpty: [ lines := lines allButLast ].
	line := 1.
	last := lines size.
	column := 1
]

{ #category : 'scanning' }
JsonnetYAMLReader >> skipBlanks [

	[ self peek isNotNil and: [ self isBlank: self peek ] ] whileTrue: [ self advance ]
]

{ #category : 'flow collections' }
JsonnetYAMLReader >> skipToFlowTokenBefore: aCharacter [
	"Answer the next character that means something."

	self skipToToken.
	self isAtEnd ifTrue: [ self fail: 'missing terminating ' , aCharacter asString ].
	^ self peek
]

{ #category : 'scanning' }
JsonnetYAMLReader >> skipToToken [
	"Go to the next character that means something, maybe on another line."

	[ self isAtEnd ] whileFalse: [
			self skipBlanks.
			self isAtLineEnd ifFalse: [ ^ self ].
			self nextLine ]
]

{ #category : 'scanning' }
JsonnetYAMLReader >> text [

	^ lines at: line
]

{ #category : 'block scalars' }
JsonnetYAMLReader >> textOf: content isFolded: isFolded isStripped: isStripped isKept: isKept [

	| emptyCount text |
	emptyCount := 0.
	[ content isNotEmpty and: [ content last isEmpty ] ] whileTrue: [
			content removeLast.
			emptyCount := emptyCount + 1 ].
	text := isFolded
		        ifTrue: [ self fold: content ]
		        ifFalse: [ String lf join: content ].
	isStripped ifTrue: [ ^ text ].
	content ifNotEmpty: [ text := text , String lf ].
	^ isKept
		  ifTrue: [ text , (String new: emptyCount withAll: Character lf) ]
		  ifFalse: [ text ]
]

{ #category : 'scalars' }
JsonnetYAMLReader >> valueOfPlain: aString [

	| number |
	aString = 'null' ifTrue: [ ^ nil ].
	aString = 'true' ifTrue: [ ^ true ].
	aString = 'false' ifTrue: [ ^ false ].
	(aString first isDigit or: [ '+-.' includes: aString first ]) ifFalse: [ ^ aString ].
	('[-+]?((0|[1-9][0-9]*)(\.[0-9]*)?|\.[0-9]+)([eE][-+]?[0-9]+)?' asRegex matches: aString) ifFalse: [ ^ aString ].
	number := JsonnetNumber fromDecimal: (aString trimLeft: [ :each | '+-' includes: each ]).
	number isInfinite ifTrue: [ self fail: 'the number is too large' ].
	^ (aString first = $- and: [ number ~= 0.0 ])
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'scalars' }
JsonnetYAMLReader >> writeBreaks: aNumber on: aStream [
	"A single end of a line is a space, and an empty line is an end of a line."

	aNumber = 0
		ifTrue: [ aStream space ]
		ifFalse: [ aStream next: aNumber put: Character lf ]
]

{ #category : 'errors' }
JsonnetYAMLReader >> writeContextOn: aStream [

	| prefix end |
	prefix := '{1}:{2}: ' format: {
			          line.
			          column }.
	end := column max: self text size + 1.
	aStream
		nextPutAll: prefix;
		nextPutAll: self text;
		nextPutAll: ('  (size={1})' format: { self text size });
		lf.
	aStream
		next: prefix size + column - 1 put: Character space;
		nextPut: $^;
		next: (end - column - 1 max: 0) put: $~;
		nextPutAll: ('  (cols {1}-{2})' format: {
						 column.
						 end });
		lf
]
