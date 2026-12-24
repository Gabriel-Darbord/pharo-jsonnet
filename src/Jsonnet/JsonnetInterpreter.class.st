"
I run Jsonnet programs. I hold what the caller decides: the inputs, where imports are found, and the limits. My answers are JsonnetResult instances.

```smalltalk
JsonnetInterpreter new evaluate: '{ a: 1, b: self.a + 1 }' ""an OrderedDictionary('a'->1 'b'->2)""
```

A run cannot reach anything that I was not given. It sees no environment variable, and it cannot import a file until I have a resolver.

```smalltalk
JsonnetInterpreter new
	externalVariable: 'stage' string: 'production';
	resolver: (JsonnetDirectoryResolver on: 'config' asFileReference);
	runFile: 'service.jsonnet'
```

Every run starts from nothing. I can run a program, change an input and run it again.
"
Class {
	#name : 'JsonnetInterpreter',
	#superclass : 'Object',
	#instVars : [
		'externalVariables',
		'topLevelArguments',
		'resolver',
		'limits',
		'traceBlock'
	],
	#category : 'Jsonnet-Running',
	#package : 'Jsonnet',
	#tag : 'Running'
}

{ #category : 'private' }
JsonnetInterpreter >> argumentsOfCall [
	"They are read before the program runs, and also when it is no function, so that a mistake in one is always reported."

	^ topLevelArguments keys sorted collect: [ :each |
			  JsonnetArgument new
				  name: each;
				  expression: ((topLevelArguments at: each) nodeForFile: 'tla:' , each);
				  yourself ]
]

{ #category : 'evaluating' }
JsonnetInterpreter >> evaluate: aString [
	"Answer the ordinary Pharo value of a program: numbers, strings, booleans, nil, arrays and dictionaries."

	^ (self run: aString) value
]

{ #category : 'evaluating' }
JsonnetInterpreter >> evaluateFile: aFileName [
	"The same, for a file that my resolver finds."

	^ (self runFile: aFileName) value
]

{ #category : 'inputs' }
JsonnetInterpreter >> externalVariable: aName code: aString [
	"Let std.extVar(aName) answer the value of the Jsonnet expression aString."

	externalVariables at: aName put: (JsonnetCodeInput on: aString)
]

{ #category : 'inputs' }
JsonnetInterpreter >> externalVariable: aName string: aString [
	"Let std.extVar(aName) answer aString."

	externalVariables at: aName put: (JsonnetStringInput on: aString)
]

{ #category : 'accessing' }
JsonnetInterpreter >> externalVariables [

	^ externalVariables
]

{ #category : 'initialization' }
JsonnetInterpreter >> initialize [

	super initialize.
	externalVariables := Dictionary new.
	topLevelArguments := Dictionary new.
	resolver := JsonnetDisabledResolver new.
	limits := JsonnetLimits new.
	traceBlock := [ :line |  ]
]

{ #category : 'accessing' }
JsonnetInterpreter >> limits [

	^ limits
]

{ #category : 'accessing' }
JsonnetInterpreter >> limits: aJsonnetLimits [

	limits := aJsonnetLimits
]

{ #category : 'private' }
JsonnetInterpreter >> newImporter [

	^ JsonnetImporter on: resolver limit: limits importedBytes
]

{ #category : 'accessing' }
JsonnetInterpreter >> resolver [

	^ resolver
]

{ #category : 'accessing' }
JsonnetInterpreter >> resolver: aResolver [
	"Let programs import the files that aResolver finds."

	resolver := aResolver
]

{ #category : 'running' }
JsonnetInterpreter >> run: aString [
	"Answer the JsonnetResult of a program, or signal a JsonnetError."

	^ self run: aString named: '<source>'
]

{ #category : 'running' }
JsonnetInterpreter >> run: aString named: aFileName [
	"The same. aFileName is the name of the program in messages, and its imports are relative to it."

	^ self runProgram: (JsonnetProgram fromSource: aString named: aFileName)
]

{ #category : 'running' }
JsonnetInterpreter >> runFile: aFileName [
	"The same, for a file that my resolver finds."

	| importer file |
	importer := self newImporter.
	file := importer fileNamed: aFileName.
	^ self runProgram: (JsonnetProgram fromBytes: (importer bytesOf: file) named: file name) with: importer
]

{ #category : 'running' }
JsonnetInterpreter >> runProgram: aProgram [
	"The same, for a program that was read before. A run does not change it."

	^ self runProgram: aProgram with: self newImporter
]

{ #category : 'private' }
JsonnetInterpreter >> runProgram: aProgram with: anImporter [

	| arguments machine |
	arguments := self argumentsOfCall.
	machine := JsonnetMachine new
		           limits: limits;
		           importer: anImporter;
		           externalVariables: externalVariables copy;
		           traceBlock: traceBlock;
		           yourself.
	^ JsonnetResult new
		  machine: machine;
		  root: (machine run: aProgram with: arguments);
		  yourself
]

{ #category : 'inputs' }
JsonnetInterpreter >> topLevelArgument: aName code: aString [
	"Give the value of the Jsonnet expression aString to the parameter aName of a program that is a function."

	topLevelArguments at: aName put: (JsonnetCodeInput on: aString)
]

{ #category : 'inputs' }
JsonnetInterpreter >> topLevelArgument: aName string: aString [
	"Give aString to the parameter aName of a program that is a function."

	topLevelArguments at: aName put: (JsonnetStringInput on: aString)
]

{ #category : 'accessing' }
JsonnetInterpreter >> topLevelArguments [

	^ topLevelArguments
]

{ #category : 'accessing' }
JsonnetInterpreter >> traceDo: aBlock [
	"Evaluate aBlock with each line that std.trace writes, when it writes it. The result of a run has all the lines too."

	traceBlock := aBlock
]
