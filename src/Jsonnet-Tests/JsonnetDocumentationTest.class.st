"
I run the examples in the comments of the classes and on the pages of the documentation. An example is a block of code marked `smalltalk`. A comment after an expression is the text of its value, or the class and the message of the error that it signals. The blocks of a page follow each other, as if they were one. The working directory of an example is `examples/service`.

I also run each block marked `jsonnet`. Only a block that says so may fail.

```smalltalk
3 + 4. ""7""
1 / 0 ""ZeroDivide: ""
```
"
Class {
	#name : 'JsonnetDocumentationTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Documentation',
	#package : 'Jsonnet-Tests',
	#tag : 'Documentation'
}

{ #category : 'private' }
JsonnetDocumentationTest >> blocksOf: aLanguage in: aString [

	| fence |
	fence := '```'.
	^ (aString withUnixLineEndings splitOn: fence , aLanguage , String lf) allButFirst collect: [ :each |
		  (each splitOn: fence) first ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> commentIn: aStream [
	"Answer the rest of a comment. A quote in it is written twice."

	| text |
	text := aStream upTo: $".
	^ (aStream peekFor: $")
		  ifTrue: [ text , '"' , (self commentIn: aStream) ]
		  ifFalse: [ text ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> commentedClasses [

	^ #( 'Jsonnet' 'Jsonnet-CommandLine' 'Jsonnet-Inspector' 'Jsonnet-Tests' ) flatCollect: [ :name |
		  (PackageOrganizer default packageNamed: name) definedClasses ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> declarationsFor: aString [
	"The variables of an example are not declared in it, as in a playground."

	| names |
	(aString trimLeft beginsWith: '|') ifTrue: [ ^ '' ].
	names := (aString substrings: ' ' , String lf , String tab) overlappingPairsCollect: [ :first :second |
		         second = ':=' ifTrue: [ first ] ].
	^ '| {1} |' format: { (' ' join: (names copyWithout: nil) asSet) }
]

{ #category : 'private' }
JsonnetDocumentationTest >> examplesIn: aString [
	"Answer associations between some code and the text of its value. The code for a result is all that was written before its comment, without the statements that signal an error."

	| source code results |
	source := aString readStream.
	results := OrderedCollection new.
	code := ''.
	[ source atEnd ] whileFalse: [
			| mark |
			mark := nil.
			code := code , (source upToAnyOf: '"''' do: [ :found | mark := found ]).
			mark = $' ifTrue: [ code := code , '''' , (source upTo: $') , '''' ].
			mark = $" ifTrue: [
					| text |
					text := self commentIn: source.
					results add: code -> text.
					(self isTextOfAnError: text) ifTrue: [ code := self withoutLastStatement: code ] ] ].
	^ results
]

{ #category : 'private' }
JsonnetDocumentationTest >> failuresIn: aString of: aName [
	"Answer what is wrong with the examples of a text. An example without a result must at least send messages that exist."

	| failures |
	failures := OrderedCollection new.
	(self examplesIn: aString) do: [ :each |
			| result |
			result := self resultOf: each key.
			result = each value ifFalse: [
					failures add: {
							aName.
							each value.
							result } ] ].
	(self unknownMessagesIn: aString) do: [ :each |
			failures add: {
					aName.
					each } ].
	^ failures
]

{ #category : 'private' }
JsonnetDocumentationTest >> isTextOfAnError: aString [

	^ Error allSubclasses anySatisfy: [ :class | aString beginsWith: class name , ':' ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> pages [

	| directory |
	directory := JsonnetRepository directory.
	^ { (directory / 'README.md') } , ((directory / 'docs') files select: [ :each | each extension = 'md' ])
]

{ #category : 'private' }
JsonnetDocumentationTest >> resultOf: aString [

	^ [ (OpalCompiler new evaluate: (self declarationsFor: aString) , aString) printString ]
		  on: Error
		  do: [ :error | error class name , ': ' , (error messageText ifNil: [ '' ]) ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> resultOfProgram: aString [

	^ [ (JsonnetInterpreter new run: 'std.toString(' , aString , ')') string ]
		  on: JsonnetError
		  do: [ :error | 'error: ' , error messageText ]
]

{ #category : 'tests' }
JsonnetDocumentationTest >> testExamplesOfClasses [

	self assertEmpty: (self commentedClasses flatCollect: [ :class |
			 (self blocksOf: 'smalltalk' in: class comment) flatCollect: [ :each | self failuresIn: each of: class name ] ])
]

{ #category : 'tests' }
JsonnetDocumentationTest >> testExamplesOfPages [

	| pages |
	pages := self pages.
	self assert: pages size > 5.
	self assertEmpty: (pages flatCollect: [ :page |
			 self failuresIn: ('.' , String lf join: (self blocksOf: 'smalltalk' in: page contents)) of: page basename ])
]

{ #category : 'tests' }
JsonnetDocumentationTest >> testMistakesAreFound [

	self assertEmpty: (self failuresIn: 'x := ''a"b''. x size. "3" 1 / 0. "ZeroDivide: "' of: 'a page').
	self assertCollection: (self failuresIn: '3 + 4. "8"' of: 'a page') first equals: #( 'a page' '8' '7' ).
	self assertCollection: (self failuresIn: '3 aMessageOfNoClass' of: 'a page') first equals: #( 'a page' #aMessageOfNoClass )
]

{ #category : 'tests' }
JsonnetDocumentationTest >> testProgramsOfPages [
	"A comment `// error: ` in a program says how it fails, and the last comment `// ` of any other program is its value on one line."

	self pages do: [ :page |
			(self blocksOf: 'jsonnet' in: page contents) do: [ :each |
					| expected |
					expected := each trimRight lines last.
					self assert: (expected beginsWith: '// ') description: [ 'This program shows no result: ' , each ].
					self assert: each -> (self resultOfProgram: each) equals: each -> (expected allButFirst: 3) ] ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> unknownMessagesIn: aString [
	"Answer the selectors that no class has."

	| tree |
	aString trim ifEmpty: [ ^ #(  ) ].
	tree := OCParser parseMethod: 'example ' , (self declarationsFor: aString) , aString.
	^ (tree allChildren select: [ :each | each isMessage ] thenCollect: [ :each | each selector ]) asSet select: [ :each |
		  (SystemNavigation new allImplementorsOf: each) isEmpty ]
]

{ #category : 'private' }
JsonnetDocumentationTest >> withoutLastStatement: aString [
	"In an example, a statement that fails begins on a new line."

	| lines start |
	lines := aString trimRight lines.
	start := lines size.
	[ start > 1 and: [ ((lines at: start - 1) trimRight endsWith: '.') not ] ] whileTrue: [ start := start - 1 ].
	^ String lf join: ((lines first: start - 1) copyWith: '')
]
