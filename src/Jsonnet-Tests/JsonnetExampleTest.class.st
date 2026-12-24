"
I run the project in `examples/service`: one service with its defaults, and the variants `local` and `production`. The two `.json` files there are what go-jsonnet and the C++ interpreter write.
"
Class {
	#name : 'JsonnetExampleTest',
	#superclass : 'TestCase',
	#instVars : [
		'resolver',
		'interpreter'
	],
	#category : 'Jsonnet-Tests-Documentation',
	#package : 'Jsonnet-Tests',
	#tag : 'Documentation'
}

{ #category : 'accessing' }
JsonnetExampleTest >> outputNamed: aString [

	^ (JsonnetRepository fileNamed: 'examples/service/' , aString , '.json') contents withUnixLineEndings trimRight
]

{ #category : 'running' }
JsonnetExampleTest >> setUp [

	super setUp.
	resolver := JsonnetRecordingResolver on: (JsonnetRepository fileNamed: 'examples/service').
	interpreter := JsonnetInterpreter new.
	interpreter resolver: resolver
]

{ #category : 'tests' }
JsonnetExampleTest >> testAssertion [

	self
		should: [ interpreter evaluate: '(import "shop.libsonnet") { replicas: 0 }' ]
		raise: JsonnetRuntimeError
		whoseDescriptionIncludes: 'A service needs a replica.'
		description: 'The assertion of the service holds for its variants too.'
]

{ #category : 'tests' }
JsonnetExampleTest >> testFilesAreReadOnce [
	"The variant, the shop and the service each need another file, and the labels are imported twice. The count has the program too."

	| result |
	interpreter externalVariable: 'host' string: 'shop.example'.
	result := interpreter runFile: 'production.jsonnet'.
	result value.
	self
		assertCollection: resolver openedFiles asArray
		equals: #( 'production.jsonnet' 'shop.libsonnet' 'service.libsonnet' 'labels.libsonnet' ).
	self assert: result importCount equals: 4
]

{ #category : 'tests' }
JsonnetExampleTest >> testLocal [
	"This variant needs no input."

	self assert: (interpreter runFile: 'local.jsonnet') json trimRight equals: (self outputNamed: 'local')
]

{ #category : 'tests' }
JsonnetExampleTest >> testProduction [

	interpreter externalVariable: 'host' string: 'shop.example'.
	self assert: (interpreter runFile: 'production.jsonnet') json trimRight equals: (self outputNamed: 'production')
]

{ #category : 'tests' }
JsonnetExampleTest >> testRunsAreIndependent [
	"The same program with another input has another result, and the result of the first run stays as it is."

	| program first second |
	program := JsonnetProgram fromSource: '(import "production.jsonnet").url' named: 'url.jsonnet'.
	interpreter externalVariable: 'host' string: 'one.example'.
	first := interpreter runProgram: program.
	interpreter externalVariable: 'host' string: 'two.example'.
	second := interpreter runProgram: program.
	self assert: second value equals: 'http://two.example:8080/'.
	self assert: first value equals: 'http://one.example:8080/'
]
