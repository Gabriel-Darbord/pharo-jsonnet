"
I run the command `jsonnet` with streams in the place of the standard output and error. Its files are in a temporary directory.
"
Class {
	#name : 'JsonnetCommandTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'context'
	],
	#category : 'Jsonnet-Tests-Commands',
	#package : 'Jsonnet-Tests',
	#tag : 'Commands'
}

{ #category : 'asserting' }
JsonnetCommandTest >> assertFailure: aString [
	"The run failed, wrote no result, and said why."

	self
		assert: self output equals: '';
		assert: (self errors includesSubstring: aString);
		assert: context exitStatus equals: 1
]

{ #category : 'asserting' }
JsonnetCommandTest >> assertOutput: lines [
	"The run was a success, and lines are the whole output."

	self
		assert: self errors equals: '';
		assert: self output equals: (String streamContents: [ :stream |
					 lines do: [ :each |
							 stream
								 << each;
								 lf ] ]);
		assert: context exitStatus equals: 0
]

{ #category : 'private' }
JsonnetCommandTest >> errors [

	^ context stdio stderr contents utf8Decoded
]

{ #category : 'private' }
JsonnetCommandTest >> execute: arguments [

	self execute: arguments input: ''
]

{ #category : 'private' }
JsonnetCommandTest >> execute: arguments input: aString [

	context := (JsonnetCommand commandSpecification activationWith: { 'jsonnet'. '--root'. directory fullName } , arguments) setStdio:
		           (ClapPluggableStdio onByteArraysWithInput: aString).
	context execute
]

{ #category : 'private' }
JsonnetCommandTest >> file: aName contents: aString [

	| file |
	file := directory resolveString: aName.
	file parent ensureCreateDirectory.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: aString utf8Encoded ]
]

{ #category : 'private' }
JsonnetCommandTest >> output [

	^ context stdio stdout contents utf8Decoded
]

{ #category : 'running' }
JsonnetCommandTest >> setUp [

	super setUp.
	directory := FileReference newTempFilePrefix: 'jsonnet-command-' suffix: ''.
	directory ensureCreateDirectory
]

{ #category : 'running' }
JsonnetCommandTest >> tearDown [

	directory ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
JsonnetCommandTest >> testArgumentsWithOtherCharacters [

	| text |
	text := String with: (Character value: 233) with: (Character value: 128512).
	self execute: { '--string'. '--ext-str'. 'x=' , text. '--exec'. 'std.extVar("x")' }.
	self assertOutput: { text }
]

{ #category : 'tests' }
JsonnetCommandTest >> testErrorInAPart [
	"The first field is ready before the second one fails, but the output stays empty."

	self execute: #( '--exec' '{ a: 1, b: error "no" }' ).
	self assertFailure: 'RUNTIME ERROR: no' , String lf , String tab , '<cmdline>:1:12-22'
]

{ #category : 'tests' }
JsonnetCommandTest >> testExec [

	self execute: #( '--exec' '1 + 1' ).
	self assertOutput: #( '2' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testFile [

	self file: 'service.jsonnet' contents: '(import "lib/base.libsonnet") { port: 81 }'.
	self file: 'lib/base.libsonnet' contents: '{ name: "web", port: 80 }'.
	self execute: #( 'service.jsonnet' ).
	self assertOutput: #( '{' '   "name": "web",' '   "port": 81' '}' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testHalfOfASurrogatePair [
	"It is no character, but the reference implementation writes its three bytes too."

	self execute: #( '--exec' 'std.char(55296)' ).
	self
		assert: context stdio stdout contents equals: #[ 34 237 160 128 34 10 ];
		assertEmpty: context stdio stderr contents;
		assert: context exitStatus equals: 0.
	self execute: #( '--string' '--exec' 'std.char(55296)' ).
	self assert: context stdio stdout contents equals: #[ 237 160 128 10 ].
	self execute: #( '--exec' 'error std.char(55296)' ).
	self
		assertEmpty: context stdio stdout contents;
		assert: (context stdio stderr contents first: 19) equals: 'RUNTIME ERROR: ' asByteArray , #[ 237 160 128 10 ];
		assert: context exitStatus equals: 1.
	self execute: #( '--exec' 'std.trace(std.char(55296), 1)' ).
	self assert: (context stdio stderr contents last: 4) equals: #[ 237 160 128 10 ]
]

{ #category : 'tests' }
JsonnetCommandTest >> testHelp [
	"The help names every option."

	self execute: #( '--help' ).
	self assert: context exitStatus equals: 0.
	JsonnetOptions flagNames , JsonnetOptions valueNames , JsonnetOptions shortNames keys do: [ :each |
		self assert: (self output includesSubstring: each) description: each ]
]

{ #category : 'tests' }
JsonnetCommandTest >> testImportOutsideOfTheRoot [

	self file: 'inside/main.jsonnet' contents: 'import "../secret.txt"'.
	self file: 'secret.txt' contents: '1'.
	self execute: { '--root'. (directory / 'inside') fullName. 'main.jsonnet' }.
	self assertFailure: 'the path is outside of the directories that imports may read'
]

{ #category : 'tests' }
JsonnetCommandTest >> testInput [

	self execute: #(  ) input: '"a" + 1'.
	self assertOutput: #( '"a1"' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testInputWithoutValue [
	"The reference implementation takes this one from the environment."

	self execute: #( '--ext-str' 'PATH' '--exec' 'std.extVar("PATH")' ).
	self assertFailure: 'The option --ext-str needs NAME=VALUE, not PATH.'
]

{ #category : 'tests' }
JsonnetCommandTest >> testInputs [

	self file: 'text.txt' contents: 'from a file'.
	self file: 'code.jsonnet' contents: '[std.length("abc")]'.
	self execute: #( '--ext-str' 'a=x=y' '--ext-str' 'b=' '--ext-code' 'c=1+1' '--ext-str-file' 'd=text.txt' '--ext-code-file' 'e=code.jsonnet'
	             '--exec' 'std.toString([std.extVar(x) for x in ["a", "b", "c", "d", "e"]])' '--string' ).
	self assertOutput: #( '["x=y", "", 2, "from a file", [3]]' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testLengthOfTheTrace [

	| program |
	program := 'local f(n) = if n == 0 then error "x" else 1 + f(n - 1); f(50)'.
	self execute: { '--max-trace'. '4'. '--exec'. program }.
	self assert: self errors lines size equals: 6.
	self execute: { '--max-trace'. '0'. '--exec'. program }.
	self assert: self errors lines size > 50
]

{ #category : 'tests' }
JsonnetCommandTest >> testLibraryDirectories [

	self file: 'main.jsonnet' contents: 'import "x.libsonnet"'.
	self file: 'one/x.libsonnet' contents: '1'.
	self file: 'two/x.libsonnet' contents: '2'.
	self execute: { '--jpath'. (directory / 'one') fullName. '--jpath'. (directory / 'two') fullName. 'main.jsonnet' }.
	self assertOutput: #( '2' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testLimits [

	self execute: #( '--max-stack' '10' '--exec' 'local f(n) = if n == 0 then 0 else 1 + f(n - 1); f(50)' ).
	self assertFailure: 'max stack frames exceeded.'.
	self execute: #( '--max-steps' '10' '--exec' '[x for x in std.range(1, 100)]' ).
	self assertFailure: 'max evaluation steps exceeded.'.
	self execute: #( '--max-steps' 'ten' '--exec' '1' ).
	self assertFailure: 'The option --max-steps needs a number, not ten.'
]

{ #category : 'tests' }
JsonnetCommandTest >> testMissingFile [

	self execute: #( 'missing.jsonnet' ).
	self assertFailure: 'missing.jsonnet'
]

{ #category : 'tests' }
JsonnetCommandTest >> testMulti [
	"The names of the files are data. Nothing is written to them."

	self execute: #( '--multi' '--string' '--exec' '{ "../a.txt": "x\ny", "b.txt": "z" }' ).
	self assertOutput: #( '{' '   "../a.txt": "x\ny",' '   "b.txt": "z"' '}' ).
	self assertEmpty: directory allChildren allButFirst
]

{ #category : 'tests' }
JsonnetCommandTest >> testShortNames [

	self execute: #( '-S' '-V' 'x=1' '-e' 'std.extVar("x")' ).
	self assertOutput: #( '1' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testStaticError [

	self execute: #( '--exec' '{ a: b }' ).
	self assertFailure: 'STATIC ERROR: <cmdline>:1:6: Unknown variable: b'
]

{ #category : 'tests' }
JsonnetCommandTest >> testStream [

	self execute: #( '--yaml-stream' '--exec' '[1, { a: 2 }]' ).
	self assertOutput: #( '---' '1' '---' '{' '   "a": 2' '}' '...' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testStreamOfAnotherValue [
	"The trace has the name of the element."

	self execute: #( '--yaml-stream' '--string' '--exec' '[1]' ).
	self assertFailure: (String lf join: {
				 'RUNTIME ERROR: expected string result, got: number'.
				 (String tab , '<cmdline>:1:2' , String tab , 'thunk <array_element>').
				 (String tab , 'During manifestation') })
]

{ #category : 'tests' }
JsonnetCommandTest >> testString [
	"The ends of lines and the other characters stay as they are."

	self execute: #( '--string' '--exec' '"a\r\nb\u20ac"' ).
	self
		assert: (context stdio stdout contents) equals: #[ 97 13 10 98 226 130 172 10 ];
		assert: context exitStatus equals: 0
]

{ #category : 'tests' }
JsonnetCommandTest >> testStringOfAnotherValue [

	self execute: #( '--string' '--exec' '1' ).
	self assertFailure: 'RUNTIME ERROR: expected string result, got: number'
]

{ #category : 'tests' }
JsonnetCommandTest >> testTopLevelArguments [

	self file: 'text.txt' contents: 'from a file'.
	self file: 'code.jsonnet' contents: '[std.length("abc")]'.
	self execute: #( '--tla-str' 'a=1' '--tla-code' 'b=1' '--tla-str-file' 'c=text.txt' '--tla-code-file' 'd=code.jsonnet' '--exec'
	             'function(a, b, c, d) std.toString([a, b, c, d])' '--string' ).
	self assertOutput: #( '["1", 1, "from a file", [3]]' )
]

{ #category : 'tests' }
JsonnetCommandTest >> testTraceGoesToTheErrors [

	self execute: #( '--exec' 'std.trace("here", 1)' ).
	self
		assert: self output equals: '1' , String lf;
		assert: self errors equals: 'TRACE: <cmdline>:1 here' , String lf;
		assert: context exitStatus equals: 0
]

{ #category : 'tests' }
JsonnetCommandTest >> testUnknownOption [

	self execute: #( '--write' 'x' ).
	self assertFailure: 'There is no option --write.'.
	self execute: #( '--ext-str' ).
	self assertFailure: 'The option --ext-str needs a value.'.
	self execute: #( 'a.jsonnet' 'b.jsonnet' ).
	self assertFailure: 'There can be one FILE, not 2.'
]
