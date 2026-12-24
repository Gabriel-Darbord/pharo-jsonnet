"
I compare the generated programs of `conformance/generated/sample.json` with the answers of go-jsonnet and of the C++ interpreter in that file.

I also check that the comparison is worth something. I put a mistake into the interpreter for a moment, and the comparison must see it: a local variable that is evaluated too early, and a `super` that starts to search at the wrong layer.
"
Class {
	#name : 'JsonnetComparisonTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Comparison',
	#package : 'Jsonnet-Tests',
	#tag : 'Comparison'
}

{ #category : 'accessing' }
JsonnetComparisonTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'private' }
JsonnetComparisonTest >> differencesWith: aSource in: aClass [

	| comparison old differences |
	old := aClass >> (aClass compiler parse: aSource) selector.
	comparison := JsonnetComparison sample.
	differences := self withMethod: aSource in: aClass do: [ comparison differences ].
	self assert: aClass >> old selector identicalTo: old.
	self assert: comparison differences equals: ''.
	^ differences
]

{ #category : 'tests' }
JsonnetComparisonTest >> testEarlyEvaluationIsDetected [
	"The local variables are evaluated before the expression that may use them."

	self denyEmpty: (self
			 differencesWith: 'evaluateIn: aScope frame: aFrame

	| scope |
	scope := JsonnetScope parent: aScope names: boundNames.
	scope bind: bindings.
	boundNames do: [ :each | (scope cellNamed: each) valueAt: location in: scope frame: aFrame ].
	^ body evaluateIn: scope frame: aFrame'
			 in: JsonnetLocalNode)
]

{ #category : 'tests' }
JsonnetComparisonTest >> testGeneratorIsTheSameEverywhere [
	"The programs of the sample are those of this version of Pharo."

	JsonnetComparison sample programs do: [ :each |
			| program |
			program := JsonnetGeneratedProgram seed: 1 number: each name asNumber.
			self assert: program source equals: each source.
			self assert: program library equals: each library ]
]

{ #category : 'tests' }
JsonnetComparisonTest >> testSample [

	self assert: JsonnetComparison sample differences equals: ''
]

{ #category : 'tests' }
JsonnetComparisonTest >> testWrongSuperLookupIsDetected [
	"super takes the field from the lowest layer, and not from the next one that has it."

	self denyEmpty: (self
			 differencesWith: 'evaluateIn: aScope frame: aFrame

	| name object |
	name := index evaluateIn: aScope frame: aFrame.
	object := aScope object.
	^ object
		  fieldNamed: name
		  from: object layers size
		  for: self
		  in: aScope
		  frame: aFrame'
			 in: JsonnetSuperIndexNode)
]

{ #category : 'private' }
JsonnetComparisonTest >> withMethod: aSource in: aClass do: aBlock [
	"Evaluate aBlock while another method of the same name takes the place of a method of aClass."

	| method old |
	method := aClass compiler
		          source: aSource;
		          compile.
	old := aClass >> method selector.
	^ [
		  aClass addSelectorSilently: method selector withMethod: method.
		  aBlock value ] ensure: [ aClass addSelectorSilently: method selector withMethod: old ]
]
