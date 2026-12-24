"
I compare what this interpreter answers for generated programs with the answers of the two other implementations. `tools/run_reference.sh` runs these.

The repository has a sample of the programs with their answers, so this comparison needs nothing else:

```smalltalk
JsonnetComparison sample differences
```

A comparison of other programs takes three steps. First I write the programs:

```smalltalk
(JsonnetComparison seed: 1 numbers: (1 to: 10000)) writeProgramsIn: 'programs' asFileReference
```

Then the script runs each implementation, and at the end I read their answers:

```smalltalk
(JsonnetComparison seed: 1 numbers: (1 to: 10000))
	readGoAnswersIn: 'go' asFileReference;
	readCppAnswersIn: 'cpp' asFileReference;
	differences
```
"
Class {
	#name : 'JsonnetComparison',
	#superclass : 'Object',
	#instVars : [
		'programs',
		'goAnswers',
		'cppAnswers'
	],
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
JsonnetComparison class >> sample [
	"Answer the comparison that the repository has."

	^ self new
		  readSampleFrom: self sampleFile;
		  yourself
]

{ #category : 'instance creation' }
JsonnetComparison class >> sampleFile [

	^ JsonnetRepository fileNamed: 'conformance/generated/sample.json'
]

{ #category : 'instance creation' }
JsonnetComparison class >> seed: aSeed numbers: anInterval [

	^ self new
		  programs: (anInterval collect: [ :each | JsonnetGeneratedProgram seed: aSeed number: each ]);
		  yourself
]

{ #category : 'files' }
JsonnetComparison >> answersIn: aDirectory [

	^ programs collect: [ :each | JsonnetAnswer readFrom: aDirectory named: each name ]
]

{ #category : 'comparing' }
JsonnetComparison >> casesDo: aBlock [
	"Evaluate aBlock with each program, the answer of Go and the answer of C++."

	programs withIndexDo: [ :program :index | aBlock value: program value: (goAnswers at: index) value: (cppAnswers at: index) ]
]

{ #category : 'comparing' }
JsonnetComparison >> differences [
	"Answer a text for each program whose answer is not the expected one. Where the two references do not agree, C++ decides, and Go must have one of the known reasons to differ. An error of Pharo is no answer: it stops the comparison."

	^ String streamContents: [ :stream |
			  self casesDo: [ :program :go :cpp |
					  | answer |
					  answer := program answer.
					  answer = cpp ifFalse: [
							  self
								  write: answer
								  insteadOf: cpp
								  for: program name , ' in C++'
								  on: stream ].
					  ((answer agreesWith: go) or: [ (self reasonsOfGoToDifferFor: program from: answer to: go) isNotEmpty ]) ifFalse: [
							  self
								  write: answer
								  insteadOf: go
								  for: program name , ' in Go'
								  on: stream ].
					  (answer isError or: [ program hasValueOf: answer ]) ifFalse: [
							  (stream << program name)
								  << ': the value is not that of its JSON';
								  lf ] ] ]
]

{ #category : 'comparing' }
JsonnetComparison >> disagreementsOfGo [
	"Answer the reasons to differ of each program that go-jsonnet and C++ do not agree on, by the name of the program."

	| found |
	found := OrderedDictionary new.
	self casesDo: [ :program :go :cpp |
		(cpp agreesWith: go) ifFalse: [ found at: program name put: (self reasonsOfGoToDifferFor: program from: cpp to: go) ] ].
	^ found
]

{ #category : 'accessing' }
JsonnetComparison >> programs [

	^ programs
]

{ #category : 'accessing' }
JsonnetComparison >> programs: aCollection [

	programs := aCollection
]

{ #category : 'files' }
JsonnetComparison >> readCppAnswersIn: aDirectory [

	cppAnswers := self answersIn: aDirectory
]

{ #category : 'files' }
JsonnetComparison >> readGoAnswersIn: aDirectory [

	goAnswers := self answersIn: aDirectory
]

{ #category : 'sample' }
JsonnetComparison >> readSampleFrom: aFileReference [

	| records |
	records := STONJSON fromString: (JsonnetAnswer contentsOf: aFileReference).
	programs := records collect: [ :each |
		            JsonnetGeneratedProgram name: (each at: 'name') source: (each at: 'source') library: (each at: 'library') ].
	goAnswers := records collect: [ :each | JsonnetAnswer fromRecord: (each at: 'go') ].
	cppAnswers := records collect: [ :each | JsonnetAnswer fromRecord: (each at: 'cpp') ]
]

{ #category : 'comparing' }
JsonnetComparison >> reasonsOfGoToDifferFor: aProgram from: anAnswer to: goAnswer [
	"`docs/conformance.md` has a small example of each reason. With two errors in a program, the two implementations may meet another one first."

	| reasons |
	reasons := OrderedCollection new.
	(anAnswer isError and: [ goAnswer isError ]) ifTrue: [ reasons add: 'order of errors' ].
	#( 'std.base64' 'std.member' 'std.set' 'std.sort' ) do: [ :each | (aProgram calls: each) ifTrue: [ reasons add: each ] ].
	^ reasons
]

{ #category : 'comparing' }
JsonnetComparison >> write: anAnswer insteadOf: anotherAnswer for: aString on: aStream [

	(aStream << aString)
		<< ':';
		lf;
		print: anAnswer;
		lf;
		<< 'instead of';
		lf;
		print: anotherAnswer;
		lf
]

{ #category : 'files' }
JsonnetComparison >> writeProgramsIn: aDirectory [

	aDirectory ensureCreateDirectory.
	programs do: [ :each | each writeIn: aDirectory ]
]

{ #category : 'sample' }
JsonnetComparison >> writeSampleTo: aFileReference [
	"Write the programs with their answers into one file, which `readSampleFrom:` reads."

	| records |
	records := OrderedCollection new.
	self casesDo: [ :program :go :cpp |
			records add: (OrderedDictionary new
					 at: 'name' put: program name;
					 at: 'source' put: program source;
					 at: 'library' put: program library;
					 at: 'go' put: go asRecord;
					 at: 'cpp' put: cpp asRecord;
					 yourself) ].
	aFileReference ensureDelete.
	aFileReference binaryWriteStreamDo: [ :stream |
		stream nextPutAll: ((STONJSON toStringPretty: records asArray) copyReplaceAll: String cr with: String lf) utf8Encoded ]
]
