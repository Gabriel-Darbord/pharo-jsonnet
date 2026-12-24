"
I have what the tests that run programs share.
"
Class {
	#name : 'JsonnetTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'interpreter'
	],
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'testing' }
JsonnetTestCase class >> isAbstract [

	^ self == JsonnetTestCase
]

{ #category : 'asserting' }
JsonnetTestCase >> assert: aProgram evaluatesTo: aValue [

	self assert: (interpreter evaluate: aProgram) equals: aValue
]

{ #category : 'asserting' }
JsonnetTestCase >> assert: aProgram failsWith: aString [
	"Compare the message of the error, without its trace."

	self assert: (self errorOf: aProgram) messageText equals: aString
]

{ #category : 'asserting' }
JsonnetTestCase >> assert: aProgram isReportedAs: lines [
	"Compare the message and the trace, one string for each line. A location and a name have a space between them."

	| report |
	report := (self errorOf: aProgram) report withUnixLineEndings lines.
	self assert: (report collect: [ :each | (each copyReplaceAll: String tab with: ' ') trimBoth ]) equals: lines
]

{ #category : 'asserting' }
JsonnetTestCase >> assert: aProgram printsAs: aString [
	"Compare the JSON on one line."

	self assert: (interpreter run: 'std.toString(' , aProgram , ')') string equals: aString
]

{ #category : 'asserting' }
JsonnetTestCase >> errorOf: aProgram [
	"Answer the error of a program. Its file is called `p`."

	[ (interpreter run: aProgram named: 'p') json ]
		on: JsonnetError
		do: [ :error | ^ error ].
	self fail: 'The program has no error: ' , aProgram
]

{ #category : 'running' }
JsonnetTestCase >> setUp [

	super setUp.
	interpreter := JsonnetInterpreter new
]
