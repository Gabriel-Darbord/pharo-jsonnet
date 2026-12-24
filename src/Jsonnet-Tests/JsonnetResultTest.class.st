"
I test what a run answers: ordinary values, JSON, files and documents. I also test that two runs of the same program share nothing.
"
Class {
	#name : 'JsonnetResultTest',
	#superclass : 'JsonnetTestCase',
	#category : 'Jsonnet-Tests-Evaluation',
	#package : 'Jsonnet-Tests',
	#tag : 'Evaluation'
}

{ #category : 'private' }
JsonnetResultTest >> jsonOf: aProgram [
	"With spaces for the ends of lines."

	^ (interpreter run: aProgram) json withUnixLineEndings copyReplaceAll: String lf with: ' '
]

{ #category : 'tests' }
JsonnetResultTest >> testDocuments [

	self assert: ((interpreter run: '[1, "a", {}]') documents) equals: #( '1' '"a"' '{ }' ).
	self assert: (interpreter run: '["a", "b"]') stringDocuments equals: #( 'a' 'b' ).
	self should: [ (interpreter run: '{}') documents ] raise: JsonnetRuntimeError whoseDescriptionIncludes: 'stream mode: top-level object was a object' description: 'Documents need an array'
]

{ #category : 'tests' }
JsonnetResultTest >> testFieldsAreSorted [

	| program |
	program := '{ b: 1, "\u00e9": 2, a: 3, Z: 4, "\ud83d\ude00": 5, "\uffee": 6 }'.
	self assert: (interpreter evaluate: program) keys asArray equals: {
			'Z'.
			'a'.
			'b'.
			(String with: (Character value: 233)).
			(String with: (Character value: 65518)).
			(String with: (Character value: 128512)) }.
	self assert: (interpreter run: program) json equals: (JsonnetInterpreter new run: program) json
]

{ #category : 'tests' }
JsonnetResultTest >> testFiles [

	| result |
	result := interpreter run: '{ "b.json": [1], "a.json": {}, "hidden.json":: 1 }'.
	self assert: result files keys asArray equals: #( 'a.json' 'b.json' ).
	self assert: ((result files at: 'b.json') reject: #isSeparator) equals: '[1]'.
	self assert: ((interpreter run: '{ x: "text" }') stringFiles at: 'x') equals: 'text'.
	self should: [ (interpreter run: '[]') files ] raise: JsonnetRuntimeError whoseDescriptionIncludes: 'multi mode: top-level object was a array' description: 'Files need an object'
]

{ #category : 'tests' }
JsonnetResultTest >> testFunctionIsNoResult [

	self assert: '{ f(x): x }' failsWith: 'couldn''t manifest function in JSON output.'
]

{ #category : 'tests' }
JsonnetResultTest >> testOrigins [

	| origins |
	origins := (interpreter run: '{ a+: 1, ["b"]:: 2 } + { a+:: 3 }' named: 'p') root originsOf: 'a'.
	self assert: (origins collect: #printString as: Array) equals: #( 'a+:: at p:1:26-32' 'a+: at p:1:3-8' ).
	self assert: (origins collect: #layer as: Array) equals: #( 1 2 )
]

{ #category : 'tests' }
JsonnetResultTest >> testOriginsOfParsedText [

	| origins |
	origins := (interpreter run: 'std.parseJson("{\"a\": 1}") + { a+: 2 }' named: 'p') root originsOf: 'a'.
	self assertCollection: (origins collect: [ :each | each printString ]) equals: #( 'a+: at p:1:33-38' 'a: at p:1:1-28' ).
	origins := (interpreter run: 'std.parseYaml("a: 1")' named: 'p') root originsOf: 'a'.
	self assertCollection: (origins collect: [ :each | each printString ]) equals: #( 'a: at p:1:1-22' )
]

{ #category : 'tests' }
JsonnetResultTest >> testResultIsLazy [

	| result |
	result := interpreter run: '{ a: 1, b: error "later" }'.
	self assert: result root jsonnetType equals: #object.
	self should: [ result value ] raise: JsonnetRuntimeError
]

{ #category : 'tests' }
JsonnetResultTest >> testRunsOfOneProgramAreIndependent [
	"The same compiled program, with other inputs. Nothing of a run is kept in the program."

	| program first second |
	program := JsonnetProgram fromSource: 'local stage = std.extVar("stage"); { stage: stage, size: std.length(stage), all: std.trace(stage, [self.size]) }' named: 'p'.
	interpreter externalVariable: 'stage' string: 'test'.
	first := interpreter runProgram: program.
	interpreter externalVariable: 'stage' string: 'production'.
	second := interpreter runProgram: program.
	self assert: (second value at: 'size') equals: 10.
	self assert: (first value at: 'size') equals: 4.
	self assert: first traceLines equals: #( 'TRACE: p:1 test' ).
	self assert: second traceLines equals: #( 'TRACE: p:1 production' )
]

{ #category : 'tests' }
JsonnetResultTest >> testRunsReadTheFilesAgain [

	| resolver |
	resolver := JsonnetMemoryResolver new
		            at: 'a' put: '1';
		            yourself.
	interpreter resolver: resolver.
	self assert: (interpreter evaluate: 'import "a"') equals: 1.
	resolver at: 'a' put: '2'.
	self assert: (interpreter evaluate: 'import "a"') equals: 2
]

{ #category : 'tests' }
JsonnetResultTest >> testString [

	self assert: (interpreter run: '"a" + 1') string equals: 'a1'.
	self should: [ (interpreter run: '[1]') string ] raise: JsonnetRuntimeError whoseDescriptionIncludes: 'expected string result, got: array' description: 'Only a string is one'
]

{ #category : 'tests' }
JsonnetResultTest >> testValues [

	self assert: '[null, true, 1, 1.5, "a", []]' evaluatesTo: { nil. true. 1. 1.5. 'a'. #(  ) }.
	self assert: (interpreter evaluate: '1 + 1') isInteger.
	self assert: ((interpreter evaluate: '{ b: 1, a: { c: 2 }, h:: 3 }') collect: [ :each | each ]) equals: (OrderedDictionary new
			 at: 'a' put: (OrderedDictionary with: 'c' -> 2);
			 at: 'b' put: 1;
			 yourself)
]
