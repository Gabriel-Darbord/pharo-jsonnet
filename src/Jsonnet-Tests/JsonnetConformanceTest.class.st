"
I run every program of the official suite and compare its whole output: values, messages and stack traces.

One program is compared in part. `error.recursive_object_non_term.jsonnet` fills the stack, and the 10 lines on top of its trace say where the stack ended. The reference implementation computes a field again each time that it is asked for, and this one keeps the value, so the stacks are not equal there. The message and the 10 lines below must be equal.
"
Class {
	#name : 'JsonnetConformanceTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Conformance',
	#package : 'Jsonnet-Tests',
	#tag : 'Conformance'
}

{ #category : 'asserting' }
JsonnetConformanceTest >> assertAll: programs [

	| differences |
	differences := programs collect: #difference thenSelect: #isNotNil.
	self assert: (String lf join: differences) equals: ''
]

{ #category : 'accessing' }
JsonnetConformanceTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'accessing' }
JsonnetConformanceTest >> partlyCompared [

	^ #( 'error.recursive_object_non_term.jsonnet' )
]

{ #category : 'accessing' }
JsonnetConformanceTest >> programs [

	^ JsonnetSuiteProgram all reject: [ :each | self partlyCompared includes: each name ]
]

{ #category : 'tests' }
JsonnetConformanceTest >> testFilesAreUnchanged [
	"Compare the checksums of the files, so that no test passes because a file was changed."

	| directory lines |
	directory := JsonnetRepository fileNamed: 'conformance/google-jsonnet'.
	lines := (directory / 'SHA256SUMS') contents lines.
	self assert: lines size equals: (directory / 'test_suite') allFiles size.
	lines do: [ :line |
			| file |
			file := directory resolveString: (line allButFirst: 66).
			self assert: file basename -> (SHA256 hashMessage: (file binaryReadStreamDo: #upToEnd)) hex equals: file basename -> (line first: 64) ]
]

{ #category : 'tests' }
JsonnetConformanceTest >> testNumberOfPrograms [
	"The suite has 133 expected outputs. Two of them belong to no program."

	| programs |
	programs := JsonnetSuiteProgram all.
	self assert: programs size equals: 173.
	self assert: (programs count: #mustFail) equals: 106.
	self assert: (programs count: [ :each | each golden exists ]) equals: 131.
	self assert: (JsonnetSuiteProgram directory files count: [ :each | each basename endsWith: '.jsonnet.golden' ]) equals: 133
]

{ #category : 'tests' }
JsonnetConformanceTest >> testPartlyCompared [
	"Compare the message and the 10 lines at the bottom of the stack."

	self partlyCompared do: [ :each |
			| program lines expected |
			program := JsonnetSuiteProgram named: each.
			lines := program output lines.
			expected := program expectedOutput lines.
			self assert: lines size equals: expected size.
			self assert: lines first equals: expected first.
			self assert: (lines last: 11) equals: (expected last: 11) ]
]

{ #category : 'tests' }
JsonnetConformanceTest >> testProgramsThatFail [

	self assertAll: (self programs select: #mustFail)
]

{ #category : 'tests' }
JsonnetConformanceTest >> testProgramsThatSucceed [

	self assertAll: (self programs reject: #mustFail)
]
