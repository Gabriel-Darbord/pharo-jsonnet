"
I test how tokens become a tree, and what desugaring makes of it.
"
Class {
	#name : 'JsonnetParserTest',
	#superclass : 'TestCase',
	#category : 'Jsonnet-Tests-Reading',
	#package : 'Jsonnet-Tests',
	#tag : 'Reading'
}

{ #category : 'private' }
JsonnetParserTest >> parse: aString [

	^ JsonnetParser parse: aString file: 'a.jsonnet'
]

{ #category : 'private' }
JsonnetParserTest >> program: aString [
	"Answer the tree that is evaluated."

	^ (JsonnetProgram fromSource: aString named: 'a.jsonnet') root
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testAdditiveField [

	self assert: (self program: '{ a+: 1 }') fields first class equals: JsonnetAdditiveField
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testAssert [

	| node |
	node := self program: 'assert true : "m"; 1'.
	self assert: node class equals: JsonnetConditionalNode.
	self assert: node elseBranch expression value equals: 'm'
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testComprehension [

	| node |
	node := self parse: '[x + y for x in [1] if x > 0 for y in [2]]'.
	self assert: node variableNames equals: #( 'x' 'y' ).
	self assert: (node clauses collect: [ :each | each isFor ]) equals: #( true false true )
]

{ #category : 'tests - resolving' }
JsonnetParserTest >> testDepthAndIndexOfAVariable [

	| node |
	node := (self program: 'local a = 1, b = 2; function(c) b') body body.
	self assert: node depth equals: 1.
	self assert: node index equals: 2
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testDollarIsTheOutermostObject [
	"Only the outermost object binds $."

	| object |
	object := self program: '{ a: { b: $ } }'.
	self assert: object boundNames equals: #( '$' ).
	self assertEmpty: object fields first body boundNames.
	self assert: object fields first body fields first body depth equals: 1
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testEscapes [

	self assert: (self program: '"a\n\u0041\""') value equals: 'a\A"' withCRs withUnixLineEndings
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testIndexWithAStringThatIsAColon [
	"The colon between brackets makes a slice, the string ':' does not."

	self assert: (self parse: 'a[":"]') class equals: JsonnetIndexNode.
	self assert: (self parse: 'a[:]') class equals: JsonnetSliceNode
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testLocationOfCompoundExpression [

	| node |
	node := self parse: 'local a = 1;
  a +
 2' withUnixLineEndings.
	self assert: node location printString equals: 'a.jsonnet:(1:1)-(3:3)'.
	self assert: node body location printString equals: 'a.jsonnet:(2:3)-(3:3)'
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testMethodIsAFunction [

	| body |
	body := (self program: '{ f(x, y=1): x }') fields first body.
	self assert: body class equals: JsonnetFunctionNode.
	self assert: body parameterNames equals: #( 'x' 'y' )
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testObjectComprehension [

	| node |
	node := self program: '{ [k]: k + v for k in ["a"] for v in ["b"] }'.
	self assert: node class equals: JsonnetObjectComprehensionNode.
	self assert: node array body elements size equals: 3.
	self assert: node value boundNames equals: #( 'k' 'v' )
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testPrecedence [

	| node |
	node := self parse: '1 + 2 * 3 == 7 && true'.
	self assert: node class equals: JsonnetAndNode.
	self assert: node left class equals: JsonnetEqualityNode.
	self assert: node left left class equals: JsonnetAdditionNode.
	self assert: node left left right class equals: JsonnetMultiplicationNode
]

{ #category : 'tests - desugaring' }
JsonnetParserTest >> testRemainderIsACallOfTheStandardLibrary [
	"The program cannot replace the library that an operator needs."

	| node |
	node := (self program: 'local std = 1; 5 % 2') body.
	self assert: node class equals: JsonnetCallNode.
	self assert: node target target class equals: JsonnetStandardNode
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testSameOperatorsGroupToTheLeft [

	| node |
	node := self parse: '1 - 2 - 3'.
	self assert: node left class equals: JsonnetSubtractionNode.
	self assert: node right class equals: JsonnetLiteralNode
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testSlice [

	| node |
	node := self parse: 'a[1::3]'.
	self assert: node start value equals: 1.
	self assert: node end isNil.
	self assert: node step value equals: 3
]

{ #category : 'tests - resolving' }
JsonnetParserTest >> testTailPosition [
	"A call is in tail position when its answer is that of the function around it."

	| body |
	body := (self program: 'local f(x) = if x then f(1) else 1 + f(2); f') bindings first expression body.
	self assert: body thenBranch isTail.
	self deny: body elseBranch right isTail
]

{ #category : 'tests - parsing' }
JsonnetParserTest >> testVisibility [

	self
		assert: ((self parse: '{ a: 1, b:: 2, c::: 3, d+:: 4 }') members collect: [ :each | each visibility ])
		equals: #( #inherited #hidden #visible #hidden )
]
