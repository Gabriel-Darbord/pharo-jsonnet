"
I test imports with files in memory.
"
Class {
	#name : 'JsonnetImportTest',
	#superclass : 'JsonnetTestCase',
	#instVars : [
		'resolver'
	],
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'running' }
JsonnetImportTest >> setUp [

	super setUp.
	resolver := JsonnetMemoryResolver files: {
			            ('main.jsonnet' -> 'local b = import "lib/base.libsonnet"; b { port: 443 }').
			            ('lib/base.libsonnet'
			             -> '{ port: 80, note: importstr "note.txt", file: std.thisFile, tools: import "../tools.libsonnet" }').
			            ('lib/note.txt' -> 'a note').
			            ('tools.libsonnet' -> '{ double(x):: x * 2 }') }.
	interpreter resolver: resolver
]

{ #category : 'tests' }
JsonnetImportTest >> testBytes [

	resolver at: 'data' put: #[ 0 255 10 ].
	self assert: 'importbin "data"' evaluatesTo: #( 0 255 10 ).
	resolver at: 'bad' put: #[ 97 255 98 ].
	self assert: 'std.map(std.codepoint, std.stringChars(importstr "bad"))' evaluatesTo: #( 97 65533 98 )
]

{ #category : 'tests' }
JsonnetImportTest >> testCycles [

	resolver
		at: 'a' put: '{ name: "a", other: import "b" }';
		at: 'b' put: '{ name: "b", other: import "a" }';
		at: 'self' put: 'import "self"'.
	self assert: '(import "a").other.other.name' evaluatesTo: 'a'.
	self assert: 'import "self"' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetImportTest >> testEachRunReadsAgain [

	self assert: 'import "lib/../tools.libsonnet"' printsAs: '{ }'.
	resolver at: 'tools.libsonnet' put: '{ changed: true }'.
	self assert: 'import "tools.libsonnet"' printsAs: '{"changed": true}'
]

{ #category : 'tests' }
JsonnetImportTest >> testFileIsReadAndEvaluatedOnce [

	| result |
	resolver at: 'traced.libsonnet' put: 'std.trace("evaluated", { a: 1 })'.
	result := interpreter run:
		          '[(import "traced.libsonnet").a, (import "traced.libsonnet").a, std.length(importstr "traced.libsonnet")]'.
	self assert: result value equals: #( 1 1 32 ).
	self assert: result traceLines size equals: 1.
	self assert: result importCount equals: 1
]

{ #category : 'tests' }
JsonnetImportTest >> testImportsAreOffAtFirst [

	interpreter := JsonnetInterpreter new.
	self assert: 'import "main.jsonnet"' failsWith: 'couldn''t open import "main.jsonnet": imports are not enabled.'.
	self should: [ interpreter runFile: 'main.jsonnet' ] raise: JsonnetImportError
]

{ #category : 'tests' }
JsonnetImportTest >> testLibraryPaths [
	"The directory of the file comes first, and then the path that was added last."

	resolver
		at: 'one/x' put: '1';
		at: 'two/x' put: '2';
		at: 'one/y' put: '3';
		at: 'x.jsonnet' put: '4';
		at: 'one/x.jsonnet' put: '5';
		addLibraryPath: 'one';
		addLibraryPath: 'two/'.
	self assert: '[import "x", import "y", import "x.jsonnet"]' evaluatesTo: #( 2 3 4 )
]

{ #category : 'tests' }
JsonnetImportTest >> testLimitOfBytes [

	resolver at: 'large' put: (String new: 100 withAll: $1).
	interpreter limits: (JsonnetLimits new
			 importedBytes: 60;
			 yourself).
	self assert: 'import "large"' failsWith: 'couldn''t open import "large": the files of a run have more than 60 bytes'.
	self assert: '[importstr "tools.libsonnet", importstr "lib/note.txt"]' evaluatesTo: #( '{ double(x):: x * 2 }'
	   'a note' ).
	self
		assert: '[importstr "tools.libsonnet", importstr "lib/base.libsonnet"]'
		failsWith: 'couldn''t open import "lib/base.libsonnet": the files of a run have more than 60 bytes'
]

{ #category : 'tests' }
JsonnetImportTest >> testMissingFile [

	self
		assert: '[import "lib/none.libsonnet"]'
		isReportedAs: #( 'RUNTIME ERROR: couldn''t open import "lib/none.libsonnet": no match locally or in the Jsonnet library paths.'
			   'p:1:2-29 thunk <array_element>' 'During manifestation' ).
	self should: [ interpreter runFile: 'none' ] raise: JsonnetImportError
]

{ #category : 'tests' }
JsonnetImportTest >> testPathsAreRelativeToTheFile [

	| result |
	result := interpreter runFile: 'main.jsonnet'.
	self assert: result value associations asArray equals: {
			('file' -> 'lib/base.libsonnet').
			('note' -> 'a note').
			('port' -> 443).
			('tools' -> OrderedDictionary new) }.
	self assert: result importCount equals: 4
]

{ #category : 'tests' }
JsonnetImportTest >> testStaticErrorInAnImport [

	resolver at: 'bad' put: '{ a: x }'.
	self assert: '(import "bad")' isReportedAs: #( 'STATIC ERROR: bad:1:6: Unknown variable: x' )
]

{ #category : 'tests' }
JsonnetImportTest >> testTwoNamesOfAFile [
	"The bytes are read once, and each name has its own std.thisFile."

	| result |
	result := interpreter run: '[(import "lib/base.libsonnet").file, (import "./lib/../lib/base.libsonnet").file]'.
	self assert: result value equals: #( 'lib/base.libsonnet' './lib/../lib/base.libsonnet' ).
	self assert: result importCount equals: 1
]

{ #category : 'tests' }
JsonnetImportTest >> testUnusedImportIsNotRead [

	| result |
	result := interpreter run: '{ a: import "none", b: 1 }.b'.
	self assert: result value equals: 1.
	self assert: result importCount equals: 0
]

{ #category : 'tests' }
JsonnetImportTest >> testWrongPaths [

	self assert: 'import ""' failsWith: 'couldn''t open import "": the empty string is not a valid filename'.
	self assert: 'import "lib/"' failsWith: 'couldn''t open import "lib/": attempted to import a directory'
]
