"
I test the tabs that the inspector shows for a result, and that opening them evaluates nothing.
"
Class {
	#name : 'JsonnetInspectorTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Inspector',
	#package : 'Jsonnet-Tests',
	#tag : 'Inspector'
}

{ #category : 'private' }
JsonnetInspectorTest >> result [

	^ JsonnetInterpreter new
		  run: 'local base = { name: "web", port: 80, broken:: error "no", limits: { cpu: 1 }, sizes: [self.port, 1 + 1] };
base { port: 81, limits+: { memory: 2 } }'
		  named: 'service.jsonnet'
]

{ #category : 'private' }
JsonnetInspectorTest >> rowNamed: aString in: rows [

	^ rows detect: [ :each | each name = aString ]
]

{ #category : 'tests' }
JsonnetInspectorTest >> testElements [

	| tree sizes rows |
	tree := self treeOf: self result.
	sizes := self rowNamed: 'sizes' in: tree roots.
	sizes evaluate.
	self assert: sizes valueText equals: 'array with 2 elements'.
	rows := tree children value: sizes.
	self assert: (self textsOf: rows first in: tree) equals: #( '[0]' 'not evaluated' '' 'service.jsonnet:1:88-97' '' ).
	rows last evaluate.
	self assert: rows last valueText equals: '2'.
	self assert: rows first valueText equals: 'not evaluated'
]

{ #category : 'tests' }
JsonnetInspectorTest >> testErrorOfAField [

	| tree broken |
	tree := self treeOf: self result.
	broken := self rowNamed: 'broken' in: tree roots.
	broken evaluate.
	self assert: broken valueText equals: 'error: no'
]

{ #category : 'tests' }
JsonnetInspectorTest >> testEvaluateOneField [

	| tree limits port |
	tree := self treeOf: self result.
	limits := self rowNamed: 'limits' in: tree roots.
	port := self rowNamed: 'port' in: tree roots.
	limits evaluate.
	self assert: limits valueText equals: 'object with 2 fields'.
	self assert: port valueText equals: 'not evaluated'.
	self assertCollection: ((tree children value: limits) collect: #name as: Array) equals: #( 'cpu' 'memory' ).
	port evaluate.
	self assert: port valueText equals: '81'
]

{ #category : 'tests' }
JsonnetInspectorTest >> testFieldsOfParsedText [
	"No program has these fields, so their place is that of the call."

	| tree |
	tree := self treeOf:
		        (JsonnetInterpreter new
			         run: '{ port: 80, name: "web" } + std.parseJson("{\"port\": 81}") + std.parseYaml("size: 2")'
			         named: 'p').
	self
		assert: (tree roots collect: [ :each | self textsOf: each in: tree ])
		equals: #( #( 'name' 'not evaluated' ':' 'p:1:13-24' '' ) #( 'port' 'not evaluated' ':' 'p:1:29-60' 'p:1:3-11' )
			   #( 'size' 'not evaluated' ':' 'p:1:63-87' '' ) ).
	tree roots second evaluate.
	self assert: tree roots second valueText equals: '81'
]

{ #category : 'tests' }
JsonnetInspectorTest >> testFieldsWithoutEvaluation [

	| result tree steps |
	result := self result.
	steps := result steps.
	tree := self treeOf: result.
	self assert: (tree roots collect: [ :each | self textsOf: each in: tree ]) equals: #( 
		#( 'broken' 'not evaluated' '::' 'service.jsonnet:1:39-58' '' )
		#( 'limits' 'not evaluated' '+:' 'service.jsonnet:2:18-40' 'service.jsonnet:1:60-78' )
		#( 'name' 'not evaluated' ':' 'service.jsonnet:1:16-27' '' )
		#( 'port' 'not evaluated' ':' 'service.jsonnet:2:8-16' 'service.jsonnet:1:29-37' )
		#( 'sizes' 'not evaluated' ':' 'service.jsonnet:1:80-105' '' ) ).
	self assertEmpty: (tree children value: tree roots first).
	self assert: result steps equals: steps
]

{ #category : 'tests' }
JsonnetInspectorTest >> testJSON [

	self assert: ((JsonnetInterpreter new run: '[1]') inspectionJSON: SpPresenter new) text withUnixLineEndings equals: '[
   1
]' withUnixLineEndings.
	self assert: (((JsonnetInterpreter new run: '[error "x"]') inspectionJSON: SpPresenter new) text beginsWith: 'RUNTIME ERROR: x')
]

{ #category : 'private' }
JsonnetInspectorTest >> textsOf: aRow in: aTree [

	^ aTree columns collect: [ :each | each evaluation value: aRow ]
]

{ #category : 'private' }
JsonnetInspectorTest >> treeOf: aResult [

	^ aResult inspectionParts: SpPresenter new
]
