"
I am a program of the official suite. I run it as `run_tests.sh` does: with the command, in the directory of the suite, and with its two inputs. For a program whose name starts with `tla.` they are top-level arguments, for the others they are external variables.

My output is what the command writes to the standard error and then to the standard output. It must be the text of the `.golden` file, or `true` when there is none. As in the script, the lines of the standard library have no position.

```smalltalk
(JsonnetSuiteProgram named: 'array.jsonnet') difference
```
"
Class {
	#name : 'JsonnetSuiteProgram',
	#superclass : 'Object',
	#instVars : [
		'file',
		'output',
		'exitStatus'
	],
	#category : 'Jsonnet-Tests-Conformance',
	#package : 'Jsonnet-Tests',
	#tag : 'Conformance'
}

{ #category : 'instance creation' }
JsonnetSuiteProgram class >> all [
	"Answer all the programs, sorted by name."

	^ (self directory files select: [ :each | each extension = 'jsonnet' ] thenCollect: [ :each | self on: each ]) sorted: #name ascending
]

{ #category : 'accessing' }
JsonnetSuiteProgram class >> directory [

	^ JsonnetRepository fileNamed: 'conformance/google-jsonnet/test_suite'
]

{ #category : 'instance creation' }
JsonnetSuiteProgram class >> named: aString [

	^ self on: self directory / aString
]

{ #category : 'instance creation' }
JsonnetSuiteProgram class >> on: aFileReference [

	^ self new
		  file: aFileReference;
		  yourself
]

{ #category : 'running' }
JsonnetSuiteProgram >> difference [
	"Answer nil when the program does what the suite expects, or a text that says what is wrong."

	self run.
	exitStatus = self expectedStatus ifFalse: [ ^ '{1}: the exit status is {2}' format: { self name. exitStatus } ].
	output = self expectedOutput ifTrue: [ ^ nil ].
	^ '{1}: {2}
instead of
{3}' format: { self name. output. self expectedOutput }
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> expectedOutput [

	^ self golden exists
		  ifTrue: [ self golden binaryReadStreamDo: [ :stream | stream upToEnd utf8Decoded ] ]
		  ifFalse: [ 'true' , String lf ]
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> expectedStatus [

	^ self mustFail
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
JsonnetSuiteProgram >> file: aFileReference [

	file := aFileReference
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> golden [

	^ file parent / (self name , '.golden')
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> inputs [

	| prefix |
	prefix := (self name beginsWith: 'tla.')
		          ifTrue: [ '--tla' ]
		          ifFalse: [ '--ext' ].
	^ {
		  (prefix , '-str').
		  'var1=test'.
		  (prefix , '-code').
		  'var2={x:1,y:2}' }
]

{ #category : 'testing' }
JsonnetSuiteProgram >> mustFail [

	^ self name beginsWith: 'error.'
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> name [

	^ file basename
]

{ #category : 'accessing' }
JsonnetSuiteProgram >> output [

	output ifNil: [ self run ].
	^ output
]

{ #category : 'running' }
JsonnetSuiteProgram >> redact: aString [
	"The script does this with sed, since a position in the library says nothing about a program."

	| position |
	position := (String with: Character tab) , 'std\.jsonnet\:[0-9]+\:[0-9]+(-[0-9]+)?'.
	^ aString copyWithRegex: position matchesReplacedWith: (String with: Character tab) , 'std.jsonnet:<stdlib_position_redacted>'
]

{ #category : 'running' }
JsonnetSuiteProgram >> run [
	"An error of Pharo is no error of the program: it stops the test."

	| context |
	context := (JsonnetCommand commandSpecification activationWith: { 'jsonnet'. '--root'. file parent fullName } , self inputs , { self name }) setStdio:
		           ClapPluggableStdio onByteArrays.
	context execute.
	exitStatus := context exitStatus.
	output := self redact: (context stdio stderr contents , context stdio stdout contents) utf8Decoded
]
