"
I am a program that a `JsonnetProgramGenerator` wrote, with the file that it imports. My answer is what the interpreter writes for me.

```smalltalk
(JsonnetGeneratedProgram seed: 1 number: 7) answer
```
"
Class {
	#name : 'JsonnetGeneratedProgram',
	#superclass : 'Object',
	#instVars : [
		'name',
		'source',
		'library'
	],
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
JsonnetGeneratedProgram class >> name: aName source: aSource library: aLibrary [

	^ self new setName: aName source: aSource library: aLibrary
]

{ #category : 'instance creation' }
JsonnetGeneratedProgram class >> seed: aSeed number: aNumber [

	| paddedNumber generator |
	paddedNumber := aNumber printPaddedWith: $0 to: 5.
	generator := JsonnetProgramGenerator seed: aSeed number: aNumber.
	generator libraryName: paddedNumber , '.libsonnet'.
	^ self name: paddedNumber source: generator source library: generator library
]

{ #category : 'evaluating' }
JsonnetGeneratedProgram >> answer [

	^ [ JsonnetAnswer output: self result json errors: '' ]
		  on: JsonnetError
		  do: [ :error | JsonnetAnswer output: '' errors: (error reportWithLines: 20) ]
]

{ #category : 'testing' }
JsonnetGeneratedProgram >> calls: aString [

	^ {
		  source.
		  library } anySatisfy: [ :each | each includesSubstring: aString , '(' ]
]

{ #category : 'testing' }
JsonnetGeneratedProgram >> hasValueOf: anAnswer [
	"Compare the values themselves, and not their text. `answer` compares the order of the fields."

	^ (self withoutOrder: self result value) = anAnswer value
]

{ #category : 'evaluating' }
JsonnetGeneratedProgram >> interpreter [
	"The variables are those of `tools/run_reference.sh`."

	| resolver |
	resolver := JsonnetMemoryResolver new.
	resolver at: name , '.libsonnet' put: library.
	^ JsonnetInterpreter new
		  resolver: resolver;
		  externalVariable: 'stage' string: 'production';
		  externalVariable: 'size' code: '3';
		  yourself
]

{ #category : 'accessing' }
JsonnetGeneratedProgram >> library [

	^ library
]

{ #category : 'accessing' }
JsonnetGeneratedProgram >> name [

	^ name
]

{ #category : 'evaluating' }
JsonnetGeneratedProgram >> result [

	^ self interpreter run: source named: name , '.jsonnet'
]

{ #category : 'initialization' }
JsonnetGeneratedProgram >> setName: aName source: aSource library: aLibrary [

	name := aName.
	source := aSource.
	library := aLibrary
]

{ #category : 'accessing' }
JsonnetGeneratedProgram >> source [

	^ source
]

{ #category : 'testing' }
JsonnetGeneratedProgram >> withoutOrder: aValue [

	aValue isDictionary ifTrue: [
		^ Dictionary newFrom: (aValue associations collect: [ :each | each key -> (self withoutOrder: each value) ]) ].
	aValue isArray ifTrue: [ ^ aValue collect: [ :each | self withoutOrder: each ] ].
	^ aValue
]

{ #category : 'writing' }
JsonnetGeneratedProgram >> writeIn: aDirectory [

	{
		(name , '.jsonnet' -> source).
		(name , '.libsonnet' -> library) } do: [ :each |
			(aDirectory / each key)
				ensureDelete;
				binaryWriteStreamDo: [ :stream | stream nextPutAll: each value utf8Encoded ] ]
]
