"
I test external variables, top-level arguments and the independence of runs.
"
Class {
	#name : 'JsonnetInputTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'tests' }
JsonnetInputTest >> testArgumentsAreNoVariables [

	interpreter topLevelArgument: 'a' string: '1'.
	self assert: 'std.extVar("a")' failsWith: 'undefined external variable: a'.
	self should: [ interpreter evaluate: 'a' ] raise: JsonnetStaticError
]

{ #category : 'tests' }
JsonnetInputTest >> testArgumentsOfAProgramThatIsNoFunction [

	interpreter topLevelArgument: 'a' string: '1'.
	self assert: '{ b: 2 }.b' evaluatesTo: 2
]

{ #category : 'tests' }
JsonnetInputTest >> testCodeThatNeedsItself [

	interpreter externalVariable: 'x' code: 'std.extVar("x")'.
	self assert: 'std.extVar("x")' failsWith: 'max stack frames exceeded.'
]

{ #category : 'tests' }
JsonnetInputTest >> testEnvironmentIsNotSeen [

	self assert: 'std.extVar("PATH")' failsWith: 'undefined external variable: PATH'
]

{ #category : 'tests' }
JsonnetInputTest >> testErrorInCode [

	interpreter
		externalVariable: 'bad' code: 'error "in code"';
		topLevelArgument: 'worse' code: '1 +'.
	self should: [ interpreter run: '1' ] raise: JsonnetStaticError.
	interpreter topLevelArgument: 'worse' code: '1'.
	self
		assert: '[std.extVar("bad")]'
		isReportedAs: #( 'RUNTIME ERROR: in code' '<extvar:bad>:1:1-16 thunk <array_element>'
		   'During manifestation' )
]

{ #category : 'tests' }
JsonnetInputTest >> testMissingArgument [

	self assert: 'function(a) a' isReportedAs: #( 'RUNTIME ERROR: function parameter a not bound in call.'
	   'Top-level function' )
]

{ #category : 'tests' }
JsonnetInputTest >> testRunsOfAProgramAreIndependent [

	| program first second |
	program := JsonnetProgram fromSource: 'local x = std.extVar("x"); { a: std.trace("a", x), assert self.a != "bad" }' named: 'p'.
	interpreter externalVariable: 'x' string: 'one'.
	first := interpreter runProgram: program.
	interpreter externalVariable: 'x' string: 'bad'.
	self should: [ (interpreter runProgram: program) value ] raise: JsonnetRuntimeError.
	interpreter externalVariable: 'x' string: 'two'.
	second := interpreter runProgram: program.
	self assert: (second value at: 'a') equals: 'two'.
	self assert: (first value at: 'a') equals: 'one'.
	self assert: first traceLines equals: #( 'TRACE: p:1 a' )
]

{ #category : 'tests' }
JsonnetInputTest >> testStringAndCodeAreDifferent [

	interpreter
		externalVariable: 'text' string: '1 + 1';
		externalVariable: 'code' code: '1 + 1'.
	self assert: '[std.extVar("text"), std.extVar("code")]' evaluatesTo: #( '1 + 1' 2 )
]

{ #category : 'tests' }
JsonnetInputTest >> testTopLevelArguments [

	interpreter
		topLevelArgument: 'a' string: '1';
		topLevelArgument: 'b' code: '[1]'.
	self assert: 'function(a, b, c=3) [a, b, c]' evaluatesTo: #( '1' #( 1 ) 3 )
]

{ #category : 'tests' }
JsonnetInputTest >> testTraceIsSeenWhenItIsWritten [

	| lines |
	lines := OrderedCollection new.
	interpreter traceDo: [ :line | lines add: line ].
	interpreter run: 'std.trace("now", 1)'.
	self assert: lines asArray equals: #( 'TRACE: <source>:1 now' )
]
